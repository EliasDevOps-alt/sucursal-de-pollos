import { Button, FileButton, Image, Stack, Text } from '@mantine/core';
import { IconCamera } from '@tabler/icons-react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useEffect } from 'react';
import { api } from '../../api/client';
import { notifyError, notifyOk } from '../../lib/notify';

const MAX_SIDE = 1024; // lado mayor en píxeles
const MAX_BYTES = 400 * 1024; // el servidor acepta hasta 500 KB

/** Reduce la imagen a ~1000 px y la guarda como JPEG; baja la calidad hasta que pese menos de 400 KB. */
async function compress(file: File): Promise<string> {
  const bitmap = await createImageBitmap(file);
  const scale = Math.min(1, MAX_SIDE / Math.max(bitmap.width, bitmap.height));
  const canvas = document.createElement('canvas');
  canvas.width = Math.round(bitmap.width * scale);
  canvas.height = Math.round(bitmap.height * scale);
  const ctx = canvas.getContext('2d');
  if (!ctx) throw new Error('No se pudo procesar la imagen');
  ctx.drawImage(bitmap, 0, 0, canvas.width, canvas.height);
  bitmap.close();
  for (const quality of [0.7, 0.55, 0.4, 0.3]) {
    const dataUrl = canvas.toDataURL('image/jpeg', quality);
    // Tamaño real aproximado: la parte base64 pesa 3/4 de su largo.
    if ((dataUrl.length - dataUrl.indexOf(',') - 1) * 0.75 <= MAX_BYTES) return dataUrl;
  }
  throw new Error('La foto es demasiado pesada incluso comprimida: pruebe con otra');
}

/**
 * Foto de la fachada del negocio. La primera la sube quien administra clientes; cambiarla requiere Administración.
 * La imagen no es pública: se pide con la sesión y se muestra desde memoria.
 */
export function CustomerPhoto({ customerId, hasPhoto, canSet, canReplace }: { customerId: string; hasPhoto: boolean; canSet: boolean; canReplace: boolean }) {
  const qc = useQueryClient();
  const photo = useQuery({
    queryKey: ['customer-photo', customerId],
    enabled: hasPhoto,
    staleTime: Infinity,
    queryFn: async () => URL.createObjectURL((await api.get<Blob>(`/customers/${customerId}/photo`, { responseType: 'blob' })).data),
  });
  const url = photo.data;
  // Libera la imagen en memoria al cambiarla o salir de la pantalla.
  useEffect(() => () => { if (url) URL.revokeObjectURL(url); }, [url]);

  const upload = useMutation({
    mutationFn: async (file: File) => api.put(`/customers/${customerId}/photo`, { photo: await compress(file) }),
    onSuccess: () => {
      notifyOk('Foto guardada');
      qc.invalidateQueries({ queryKey: ['customers', customerId] });
      qc.invalidateQueries({ queryKey: ['customer-photo', customerId] });
    },
    onError: notifyError,
  });

  const canUpload = hasPhoto ? canReplace : canSet;
  return (
    <Stack gap="xs">
      <Text size="xs" c="dimmed">Foto del negocio</Text>
      {url ? <Image src={url} alt="Fachada del negocio" radius="md" mah={220} fit="cover" /> : <Text size="sm" c="dimmed">{hasPhoto ? 'Cargando foto…' : 'Sin foto'}</Text>}
      {canUpload && (
        <FileButton accept="image/*" onChange={(f) => f && upload.mutate(f)}>
          {(props) => (
            <Button {...props} variant="light" size="xs" leftSection={<IconCamera size={14} />} loading={upload.isPending}>
              {hasPhoto ? 'Cambiar foto' : 'Subir foto'}
            </Button>
          )}
        </FileButton>
      )}
      {hasPhoto && !canReplace && <Text size="xs" c="dimmed">Cambiar la foto lo autoriza Administración.</Text>}
    </Stack>
  );
}
