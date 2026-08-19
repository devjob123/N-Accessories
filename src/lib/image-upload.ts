export const MAX_IMAGE_BYTES = 20 * 1024 * 1024;
export const ACCEPTED_IMAGE_TYPES = "image/jpeg,image/jpg,image/png,image/webp,image/gif,image/svg+xml,image/*";

const RASTER_MAX_EDGE = 1600;
const PASSTHROUGH = ["image/svg+xml", "image/gif"];

function readAsDataUrl(file: File): Promise<string> {
  return new Promise((resolve, reject) => {
    const reader = new FileReader();
    reader.onload = () => resolve(String(reader.result));
    reader.onerror = () => reject(new Error("This image could not be read."));
    reader.readAsDataURL(file);
  });
}

function loadImage(src: string): Promise<HTMLImageElement> {
  return new Promise((resolve, reject) => {
    const image = new Image();
    image.onload = () => resolve(image);
    image.onerror = () => reject(new Error("This image could not be read."));
    image.src = src;
  });
}

/**
 * Accepts JPEG/PNG/WEBP/GIF/SVG from any device (camera or gallery).
 * Raster images are downscaled and re-encoded so large phone photos always fit.
 */
export async function readImageFile(file: File): Promise<string> {
  const type = (file.type || "").toLowerCase();
  const looksLikeImage = type.startsWith("image/") || /\.(jpe?g|png|webp|gif|svg)$/i.test(file.name);
  if (!looksLikeImage) throw new Error("Please choose an image file (JPG, PNG, WEBP, GIF or SVG).");
  if (file.size > MAX_IMAGE_BYTES) throw new Error("Images must be 20 MB or smaller.");

  const dataUrl = await readAsDataUrl(file);
  if (PASSTHROUGH.includes(type)) {
    if (dataUrl.length > 1_200_000) throw new Error("This image is too large. Please choose a smaller file.");
    return dataUrl;
  }

  try {
    const image = await loadImage(dataUrl);
    const scale = Math.min(1, RASTER_MAX_EDGE / Math.max(image.width, image.height));
    const canvas = document.createElement("canvas");
    canvas.width = Math.max(1, Math.round(image.width * scale));
    canvas.height = Math.max(1, Math.round(image.height * scale));
    const ctx = canvas.getContext("2d");
    if (!ctx) return dataUrl;
    ctx.drawImage(image, 0, 0, canvas.width, canvas.height);
    let quality = 0.85;
    let out = canvas.toDataURL("image/jpeg", quality);
    while (out.length > 900_000 && quality > 0.4) {
      quality -= 0.15;
      out = canvas.toDataURL("image/jpeg", quality);
    }
    return out;
  } catch {
    return dataUrl;
  }
}
