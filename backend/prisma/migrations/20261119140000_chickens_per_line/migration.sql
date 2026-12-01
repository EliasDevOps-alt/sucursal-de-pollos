-- Pollos por línea: canastillos × pollos por canastillo del producto, fijados al momento de vender o pedir.
ALTER TABLE "sale_items" ADD COLUMN "chickens" INTEGER NOT NULL DEFAULT 0;
ALTER TABLE "presale_items" ADD COLUMN "chickens" INTEGER NOT NULL DEFAULT 0;
ALTER TABLE "route_stop_items" ADD COLUMN "ordered_chickens" INTEGER NOT NULL DEFAULT 0;
