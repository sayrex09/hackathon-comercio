-- =====================================================================
-- Ayni 2.0 · SOS «persona desaparecida» (integración selectiva de happyface)
--
-- Solo AÑADE la combinación ('emergencia_reporte', 'desaparecido') a la lista
-- que valida `publicar` (20261108020000). No cambia funciones, permisos ni
-- tablas; las publicaciones existentes no se tocan.
--
-- En la app esta categoría NO sale en la cuadrícula genérica de SOS: solo se
-- crea desde «Buscar persona» (Mi familia), que publica únicamente los campos
-- que el usuario autorizó uno por uno, nunca datos médicos ni foto/vector
-- facial, y no publica el nombre de un menor.
--
-- Rollback: supabase/rollback/20261108030000_sos_desaparecido.down.sql
-- Prueba:   supabase/tests/dry_run.sh  (transacción con ROLLBACK, solo local)
-- =====================================================================

insert into privado.categorias_publicacion (tipo, categoria) values
  ('emergencia_reporte', 'desaparecido')
on conflict do nothing;
