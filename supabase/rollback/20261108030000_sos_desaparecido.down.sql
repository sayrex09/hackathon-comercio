-- Rollback de 20261108030000: `publicar` vuelve a rechazar (AY010) la
-- categoría `desaparecido`. Las publicaciones ya creadas con ella se
-- conservan (no se borra contenido de usuarios). Si se aplicó con
-- `supabase migration up`, borrar también la fila version = '20261108030000'
-- de supabase_migrations.schema_migrations.
delete from privado.categorias_publicacion
 where tipo = 'emergencia_reporte' and categoria = 'desaparecido';
