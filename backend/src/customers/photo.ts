/** Tamaño máximo de la foto ya comprimida. El teléfono y la web la reducen a ~1000 px (100–250 KB). */
export const MAX_PHOTO_BYTES = 500 * 1024;

/** Foto como data URL JPEG (lo que envían la web y la app). */
export const PHOTO_DATA_URL = /^data:image\/jpeg;base64,[A-Za-z0-9+/]+={0,2}$/;

/**
 * Convierte la data URL en bytes y comprueba que sea de verdad un JPEG (firma FF D8 FF) y no pase del máximo.
 * Devuelve el error en texto, o los bytes.
 */
export function parsePhoto(dataUrl: string): { error: string } | { bytes: Uint8Array<ArrayBuffer> } {
  if (!PHOTO_DATA_URL.test(dataUrl)) return { error: 'La foto debe ser una imagen JPEG' };
  // Uint8Array propio (no el Buffer del pool) para que Prisma lo acepte como Bytes.
  const bytes = new Uint8Array(Buffer.from(dataUrl.slice(dataUrl.indexOf(',') + 1), 'base64'));
  if (bytes.length < 3 || bytes[0] !== 0xff || bytes[1] !== 0xd8 || bytes[2] !== 0xff) return { error: 'La foto no es una imagen JPEG válida' };
  if (bytes.length > MAX_PHOTO_BYTES) return { error: `La foto pesa ${Math.round(bytes.length / 1024)} KB: el máximo es ${MAX_PHOTO_BYTES / 1024} KB (se comprime antes de enviar)` };
  return { bytes };
}
