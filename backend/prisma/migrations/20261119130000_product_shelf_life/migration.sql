-- Vida útil por producto: mínima (desde ahí el lote está "por vencer") y máxima (vencimiento propuesto al recibir).
ALTER TABLE "products" ADD COLUMN "shelf_life_min_days" INTEGER;
ALTER TABLE "products" ADD COLUMN "shelf_life_max_days" INTEGER;
-- Pollo entero fresco: 3 a 5 días.
UPDATE "products" SET "shelf_life_min_days" = 3, "shelf_life_max_days" = 5 WHERE "code" IN ('PE-SOF', 'PE-PIO');
