-- Descuento en Bs por kg: cada tipo de cliente define los descuentos permitidos y cada cliente tiene asignado uno.
ALTER TABLE "customer_types" ADD COLUMN "discount_options" DECIMAL(8,2)[] DEFAULT ARRAY[]::DECIMAL(8,2)[];
ALTER TABLE "customers" ADD COLUMN "discount_per_kg" DECIMAL(8,2) NOT NULL DEFAULT 0;
