import { Prisma } from '@prisma/client';

/**
 * El descuento por kg de un cliente debe ser 0 o una de las opciones de su tipo
 * (ej. Broster: 0.50; Frial: 0.20 o 0.10). Devuelve el mensaje de error, o null si es válido.
 */
export function discountPerKgError(options: Prisma.Decimal[], value: number | Prisma.Decimal | null | undefined, typeName: string): string | null {
  const v = new Prisma.Decimal(value ?? 0);
  if (v.isZero()) return null;
  if (v.isNegative()) return 'El descuento no puede ser negativo';
  if (options.some((o) => o.eq(v))) return null;
  return options.length
    ? `El descuento de ${v.toFixed(2)} Bs/kg no corresponde al tipo ${typeName}: elija ${options.map((o) => o.toFixed(2)).join(' o ')}`
    : `El tipo ${typeName} no tiene descuentos por kg configurados`;
}
