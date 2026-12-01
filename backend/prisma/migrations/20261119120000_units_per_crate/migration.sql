-- Tamaños de pollo: cada producto (grande, mediano, pequeño) indica cuántos pollos lleva un canastillo.
ALTER TABLE "products" ADD COLUMN "units_per_crate" INTEGER;
