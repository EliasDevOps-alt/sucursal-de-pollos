-- Tara: peso de los canastillos del cliente cuando viene a la central con los suyos. weightKg sigue siendo el neto
-- que se cobra y sale del stock; la tara solo documenta el peso bruto de la balanza (bruto = neto + tara).
ALTER TABLE "sale_items" ADD COLUMN "tare_kg" DECIMAL(14,3) NOT NULL DEFAULT 0;
