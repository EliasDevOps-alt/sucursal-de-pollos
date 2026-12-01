-- Foto de referencia de la fachada del negocio del cliente (JPEG comprimido, una vigente y el resto como historial).
CREATE TABLE "customer_photos" (
    "id" UUID NOT NULL,
    "customer_id" UUID NOT NULL,
    "data" BYTEA NOT NULL,
    "mime_type" TEXT NOT NULL DEFAULT 'image/jpeg',
    "size_bytes" INTEGER NOT NULL,
    "created_by_id" UUID,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "customer_photos_pkey" PRIMARY KEY ("id")
);

CREATE INDEX "customer_photos_customer_id_created_at_idx" ON "customer_photos"("customer_id", "created_at");

ALTER TABLE "customer_photos" ADD CONSTRAINT "customer_photos_customer_id_fkey" FOREIGN KEY ("customer_id") REFERENCES "customers"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
