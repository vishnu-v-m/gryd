/*
 * Gryd Web Export Worker
 *
 * Offloads full-resolution image decoding, EXIF orientation, rotation, crop,
 * paper resize, BT.709 grayscale, vector grid/sub-grid/label rendering, and
 * lossless PNG / high-quality JPEG encoding off the Flutter UI thread.
 *
 * Falls back gracefully to the Dart pipeline if OffscreenCanvas or
 * createImageBitmap is unavailable or fails for a given image/browser.
 */

'use strict';

// Mirrors ExportStage enum indices in lib/features/export/domain/export_config.dart
const STAGE = {
  DECODING: 1,
  TRANSFORMING: 2,
  RESIZING: 3,
  GRAYSCALE: 4,
  DRAWING_GRID: 5,
  ENCODING: 6,
  SAVING: 7,
  COMPLETED: 8,
  CANCELLED: 9,
  FAILED: 10,
};

function emit(stage, fraction, extra) {
  self.postMessage(Object.assign({ type: 'progress', stage, fraction }, extra || {}));
}

function emitFallback(reason) {
  self.postMessage({ type: 'fallback', reason: String(reason || 'Unsupported') });
}

function rowIndexToLabel(index) {
  if (index < 0) return '';
  let n = index;
  let result = '';
  while (n >= 0) {
    result = String.fromCharCode(65 + (n % 26)) + result;
    n = Math.floor(n / 26) - 1;
  }
  return result;
}

function argbToRgbaCss(argb, opacity) {
  const r = (argb >>> 16) & 0xff;
  const g = (argb >>> 8) & 0xff;
  const b = argb & 0xff;
  const a = Math.max(0, Math.min(1, opacity));
  return `rgba(${r}, ${g}, ${b}, ${a})`;
}

function rotatedBoundingSize(width, height, degrees) {
  const rad = (degrees * Math.PI) / 180;
  const cosA = Math.abs(Math.cos(rad));
  const sinA = Math.abs(Math.sin(rad));
  return {
    width: Math.max(1, Math.round(width * cosA + height * sinA)),
    height: Math.max(1, Math.round(width * sinA + height * cosA)),
  };
}

function applyBt709Grayscale(ctx, width, height) {
  const imageData = ctx.getImageData(0, 0, width, height);
  const data = imageData.data;
  const len = data.length;
  for (let i = 0; i < len; i += 4) {
    // Matches ExifHelper.applyBt709GrayscaleInPlace fixed-point math.
    const luma = (54 * data[i] + 183 * data[i + 1] + 19 * data[i + 2]) >> 8;
    data[i] = luma;
    data[i + 1] = luma;
    data[i + 2] = luma;
  }
  ctx.putImageData(imageData, 0, 0);
}

function drawGridOverlay(ctx, w, h, cfg) {
  const cols = Math.max(1, Math.min(100, cfg.cols));
  const rows = Math.max(1, Math.min(100, cfg.rows));
  const cellW = w / cols;
  const cellH = h / rows;

  const scaleFactor = cfg.strokeModeIsImageSpace
    ? Math.max(1.0, Math.max(w, h) / 1200.0)
    : Math.max(1.0, Math.min(w, h) / Math.max(200.0, cfg.referenceViewportSize));

  const majorThickness = Math.max(1.0, cfg.majorThickness * scaleFactor);
  const subThickness = Math.max(0.75, cfg.subThickness * scaleFactor);

  const majorColor = argbToRgbaCss(cfg.majorColorValue, cfg.majorOpacity);
  const subColor = argbToRgbaCss(cfg.subColorValue, cfg.subOpacity);

  ctx.save();
  ctx.lineCap = 'butt';

  // 1. Sub-grid lines beneath major grid.
  if (cfg.subGridEnabled) {
    const divs = cfg.subGridDivisions === 10 ? 10 : 5;
    const totalSubX = cols * divs;
    const totalSubY = rows * divs;

    ctx.strokeStyle = subColor;
    ctx.lineWidth = subThickness;
    ctx.beginPath();
    for (let i = 1; i < totalSubX; i++) {
      if (i % divs === 0) continue;
      const x = (i * w) / totalSubX;
      ctx.moveTo(x, 0);
      ctx.lineTo(x, h);
    }
    for (let j = 1; j < totalSubY; j++) {
      if (j % divs === 0) continue;
      const y = (j * h) / totalSubY;
      ctx.moveTo(0, y);
      ctx.lineTo(w, y);
    }
    ctx.stroke();
  }

  // 2. Optional diagonals per major cell.
  if (cfg.showDiagonals) {
    ctx.strokeStyle = subColor;
    ctx.lineWidth = subThickness;
    ctx.beginPath();
    for (let c = 0; c < cols; c++) {
      for (let r = 0; r < rows; r++) {
        const x0 = c * cellW;
        const y0 = r * cellH;
        const x1 = (c + 1) * cellW;
        const y1 = (r + 1) * cellH;
        ctx.moveTo(x0, y0);
        ctx.lineTo(x1, y1);
        ctx.moveTo(x1, y0);
        ctx.lineTo(x0, y1);
      }
    }
    ctx.stroke();
  }

  // 3. Major grid lines + outer border (inset edge lines by half stroke so they stay visible).
  const halfMajor = majorThickness * 0.5;
  ctx.strokeStyle = majorColor;
  ctx.lineWidth = majorThickness;
  ctx.beginPath();
  for (let i = 0; i <= cols; i++) {
    let x = (i * w) / cols;
    if (i === 0) x = halfMajor;
    else if (i === cols) x = w - halfMajor;
    ctx.moveTo(x, 0);
    ctx.lineTo(x, h);
  }
  for (let j = 0; j <= rows; j++) {
    let y = (j * h) / rows;
    if (j === 0) y = halfMajor;
    else if (j === rows) y = h - halfMajor;
    ctx.moveTo(0, y);
    ctx.lineTo(w, y);
  }
  ctx.stroke();

  // 4. Optional coordinate labels (1, 2, 3... and A, B, C...).
  if (cfg.includeLabels) {
    const minDim = Math.min(w, h);
    const fontSize = minDim >= 2400 ? 48 : minDim >= 1200 ? 24 : 14;
    const lineHeight = Math.round(fontSize * 1.15);
    const pad = Math.max(4, Math.round(Math.min(cellW, cellH) * 0.06));
    const pillPadX = Math.max(5, Math.round(fontSize * 0.25));
    const pillPadY = Math.max(2, Math.round(fontSize * 0.1));
    const pillRadius = Math.max(3, Math.round(fontSize * 0.2));

    ctx.font = `600 ${fontSize}px system-ui, -apple-system, sans-serif`;
    ctx.textBaseline = 'top';
    ctx.textAlign = 'left';

    const drawPill = (label, lx, ly) => {
      const metrics = ctx.measureText(label);
      const boxW = Math.ceil(metrics.width) + pillPadX * 2;
      const boxH = lineHeight + pillPadY * 2;
      ctx.fillStyle = 'rgba(0, 0, 0, 0.61)';
      if (typeof ctx.roundRect === 'function') {
        ctx.beginPath();
        ctx.roundRect(lx, ly, boxW, boxH, pillRadius);
        ctx.fill();
      } else {
        ctx.fillRect(lx, ly, boxW, boxH);
      }
      ctx.fillStyle = '#ffffff';
      ctx.fillText(label, lx + pillPadX, ly + pillPadY + Math.round((lineHeight - fontSize) * 0.5));
      return boxH;
    };

    let firstColBoxH = lineHeight + pillPadY * 2;
    for (let c = 0; c < cols; c++) {
      const label = String(c + 1);
      const lx = Math.max(0, Math.min(w - 1, Math.round(c * cellW + pad)));
      const ly = Math.max(0, Math.min(h - 1, pad));
      const boxH = drawPill(label, lx, ly);
      if (c === 0) firstColBoxH = boxH;
    }

    for (let r = 0; r < rows; r++) {
      const label = rowIndexToLabel(r);
      const lx = Math.max(0, Math.min(w - 1, pad));
      let ly = Math.max(0, Math.min(h - 1, Math.round(r * cellH + pad)));
      if (r === 0) {
        // Offset slightly below column "1" label so they don't overlap.
        ly = Math.max(0, Math.min(h - 1, ly + firstColBoxH + 4));
      }
      drawPill(label, lx, ly);
    }
  }

  ctx.restore();
}

self.onmessage = async function (event) {
  const msg = event.data;
  if (typeof OffscreenCanvas === 'undefined' || typeof createImageBitmap === 'undefined') {
    emitFallback('OffscreenCanvas or createImageBitmap unavailable');
    return;
  }

  let bitmap = null;
  try {
    // 1. Decode original image bytes natively off the main thread.
    emit(STAGE.DECODING, 0.08, { message: msg.outputPath });
    const sourceBlob = new Blob([msg.sourceBytes]);
    bitmap = await createImageBitmap(sourceBlob, { imageOrientation: 'from-image' });

    const srcW = bitmap.width;
    const srcH = bitmap.height;

    // 2. Rotation + crop onto an OffscreenCanvas.
    emit(STAGE.TRANSFORMING, 0.28);
    const angle = ((msg.rotationDegrees % 360) + 360) % 360;
    const hasRotation = angle > 0.01 && angle < 359.99;

    let rotatedCanvas;
    let rotW = srcW;
    let rotH = srcH;

    if (hasRotation) {
      const bounds = rotatedBoundingSize(srcW, srcH, angle);
      rotW = bounds.width;
      rotH = bounds.height;
      rotatedCanvas = new OffscreenCanvas(rotW, rotH);
      const rCtx = rotatedCanvas.getContext('2d');
      rCtx.imageSmoothingEnabled = true;
      rCtx.imageSmoothingQuality = 'high';
      if (msg.outputMimeType === 'image/jpeg') {
        rCtx.fillStyle = '#ffffff';
        rCtx.fillRect(0, 0, rotW, rotH);
      }
      rCtx.translate(rotW / 2, rotH / 2);
      rCtx.rotate((angle * Math.PI) / 180);
      rCtx.drawImage(bitmap, -srcW / 2, -srcH / 2, srcW, srcH);
      bitmap.close();
      bitmap = null;
    } else {
      rotatedCanvas = null;
    }

    const cropLeft = Math.max(0, Math.min(1, msg.cropLeft));
    const cropTop = Math.max(0, Math.min(1, msg.cropTop));
    const cropRight = Math.max(0, Math.min(1, msg.cropRight));
    const cropBottom = Math.max(0, Math.min(1, msg.cropBottom));
    const isFullCrop =
      cropLeft <= 0.0001 && cropTop <= 0.0001 && cropRight >= 0.9999 && cropBottom >= 0.9999;

    const cropX = isFullCrop ? 0 : Math.max(0, Math.min(rotW - 1, Math.round(cropLeft * rotW)));
    const cropY = isFullCrop ? 0 : Math.max(0, Math.min(rotH - 1, Math.round(cropTop * rotH)));
    const cropW = isFullCrop
      ? rotW
      : Math.max(1, Math.min(rotW - cropX, Math.round((cropRight - cropLeft) * rotW)));
    const cropH = isFullCrop
      ? rotH
      : Math.max(1, Math.min(rotH - cropY, Math.round((cropBottom - cropTop) * rotH)));

    // 3. Resize to target paper preset / custom dimensions (or keep cropped size).
    const useOriginalSize = msg.isOriginalPaper || (msg.targetWidth === cropW && msg.targetHeight === cropH);
    const outW = useOriginalSize ? cropW : Math.max(1, Math.round(msg.targetWidth));
    const outH = useOriginalSize ? cropH : Math.max(1, Math.round(msg.targetHeight));

    const outCanvas = new OffscreenCanvas(outW, outH);
    const outCtx = outCanvas.getContext('2d');
    if (!outCtx) {
      throw new Error('Could not initialize 2D OffscreenCanvas context');
    }
    outCtx.imageSmoothingEnabled = true;
    outCtx.imageSmoothingQuality = 'high';

    const sourceDrawable = rotatedCanvas || bitmap;

    if (!useOriginalSize) {
      emit(STAGE.RESIZING, 0.48, { message: `${outW} × ${outH} px` });
      const fitMode = msg.fitMode; // 'contain' | 'cover' | 'stretch'
      if (fitMode === 'stretch') {
        outCtx.drawImage(sourceDrawable, cropX, cropY, cropW, cropH, 0, 0, outW, outH);
      } else if (fitMode === 'cover') {
        const srcRatio = cropW / cropH;
        const dstRatio = outW / outH;
        let sx = cropX;
        let sy = cropY;
        let sw = cropW;
        let sh = cropH;
        if (srcRatio > dstRatio) {
          sw = Math.max(1, Math.min(cropW, Math.round(cropH * dstRatio)));
          sx = cropX + Math.round((cropW - sw) / 2);
        } else {
          sh = Math.max(1, Math.min(cropH, Math.round(cropW / dstRatio)));
          sy = cropY + Math.round((cropH - sh) / 2);
        }
        outCtx.drawImage(sourceDrawable, sx, sy, sw, sh, 0, 0, outW, outH);
      } else {
        // Contain: center on crisp white paper background.
        outCtx.fillStyle = '#ffffff';
        outCtx.fillRect(0, 0, outW, outH);
        const srcRatio = cropW / cropH;
        const dstRatio = outW / outH;
        let dw = outW;
        let dh = outH;
        if (srcRatio > dstRatio) {
          dh = outW / srcRatio;
        } else {
          dw = outH * srcRatio;
        }
        const dx = (outW - dw) / 2;
        const dy = (outH - dh) / 2;
        outCtx.drawImage(sourceDrawable, cropX, cropY, cropW, cropH, dx, dy, dw, dh);
      }
    } else {
      if (msg.outputMimeType === 'image/jpeg') {
        outCtx.fillStyle = '#ffffff';
        outCtx.fillRect(0, 0, outW, outH);
      }
      outCtx.drawImage(sourceDrawable, cropX, cropY, cropW, cropH, 0, 0, outW, outH);
    }

    if (bitmap) {
      bitmap.close();
      bitmap = null;
    }
    rotatedCanvas = null;

    // 4. Optional BT.709 grayscale.
    if (msg.isBlackAndWhite) {
      emit(STAGE.GRAYSCALE, 0.62);
      applyBt709Grayscale(outCtx, outW, outH);
    }

    // 5. Optional precision vector grid, sub-grid, diagonals, and labels.
    if (msg.drawGrid) {
      emit(STAGE.DRAWING_GRID, 0.74);
      drawGridOverlay(outCtx, outW, outH, msg);
    }

    // 6. Encode using native browser PNG / JPEG encoder.
    emit(STAGE.ENCODING, 0.86, { message: msg.formatLabel });
    const blobOptions =
      msg.outputMimeType === 'image/jpeg'
        ? { type: 'image/jpeg', quality: Math.max(0.5, Math.min(1.0, msg.jpegQuality / 100.0)) }
        : { type: msg.outputMimeType };

    const outBlob = await outCanvas.convertToBlob(blobOptions);
    if (!outBlob) {
      emitFallback('convertToBlob returned null');
      return;
    }

    emit(STAGE.SAVING, 0.95);
    const outBuffer = await outBlob.arrayBuffer();
    self.postMessage(
      {
        type: 'completed',
        bytes: outBuffer,
        width: outW,
        height: outH,
        byteLength: outBuffer.byteLength,
        mimeType: outBlob.type || msg.outputMimeType,
      },
      [outBuffer]
    );
  } catch (err) {
    if (bitmap) {
      try {
        bitmap.close();
      } catch (_) {}
    }
    // Emit fallback so Dart can recover on browsers with canvas size/codec quirks.
    emitFallback(err && err.message ? err.message : err);
  }
};
