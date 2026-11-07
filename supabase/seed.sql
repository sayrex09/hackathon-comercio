-- =====================================================================
-- Ayni · datos de demostración (SOLO desarrollo local / demo)
-- Cambia v_lat / v_lng por la ubicación del evento para que el GPS real
-- de los celulares caiga dentro del barrio sembrado.
-- Usuarios demo: <nombre>@ayni.pe / contraseña: ayni2026
-- =====================================================================

create or replace function pg_temp.crear_usuario(p_email text, p_nombre text, p_rol text default 'vecino', p_telefono text default null)
returns uuid language plpgsql as $$
declare v_id uuid := gen_random_uuid();
begin
  insert into auth.users (
    instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
    raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
    confirmation_token, recovery_token, email_change_token_new, email_change, is_anonymous)
  values (
    '00000000-0000-0000-0000-000000000000', v_id, 'authenticated', 'authenticated', p_email,
    extensions.crypt('ayni2026', extensions.gen_salt('bf')), now(),
    '{"provider":"email","providers":["email"]}'::jsonb, jsonb_build_object('full_name', p_nombre),
    now(), now(), '', '', '', '', false);
  insert into auth.identities (id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
  values (gen_random_uuid(), v_id, v_id::text, jsonb_build_object('sub', v_id::text, 'email', p_email), 'email', now(), now(), now());
  update public.perfiles set rol = p_rol, telefono = p_telefono, verificado = true, barrio = 'Miraflores' where id = v_id;
  return v_id;
end $$;

do $$
declare
  -- Centro del barrio demo: Parque Kennedy, Miraflores (Lima)
  v_lat double precision := -12.1196;
  v_lng double precision := -77.0300;

  u_mod   uuid := pg_temp.crear_usuario('moderador@ayni.pe', 'Brigada Vecinal Miraflores', 'moderador', '51999000001');
  u_maria uuid := pg_temp.crear_usuario('maria@ayni.pe',  'María Quispe',   'vecino', '51999000002');
  u_jose  uuid := pg_temp.crear_usuario('jose@ayni.pe',   'José Huamán',    'vecino', '51999000003');
  u_ana   uuid := pg_temp.crear_usuario('ana@ayni.pe',    'Ana Torres',     'vecino', '51999000004');
  u_luis  uuid := pg_temp.crear_usuario('luis@ayni.pe',   'Luis Paredes',   'vecino', '51999000005');
  u_rosa  uuid := pg_temp.crear_usuario('rosa@ayni.pe',   'Rosa Mamani',    'vecino', '51999000006');
  u_carlos uuid := pg_temp.crear_usuario('carlos@ayni.pe','Carlos Flores',  'vecino', '51999000007');

  v_emerg uuid;
begin
  perform set_config('ayni.seed', 'true', true);

  -- ---------------- Servicios (economía local) ----------------
  insert into public.publicaciones (client_id, autor_id, tipo, categoria, titulo, descripcion, precio_ref, contacto, ubicacion, creado_en) values
  (gen_random_uuid(), u_maria, 'servicio', 'gasfiteria',   'Gasfitería a domicilio – María',      'Fugas, cañerías, termas. Atiendo el mismo día en Miraflores y Surquillo.', 'desde S/ 40', '51999000002', public.punto(v_lat + 0.0021, v_lng - 0.0014), now() - interval '12 days'),
  (gen_random_uuid(), u_jose,  'servicio', 'electricidad', 'Electricista certificado – José',     'Instalaciones, cortocircuitos, tableros. Trabajo con boleta.', 'desde S/ 50', '51999000003', public.punto(v_lat - 0.0032, v_lng + 0.0025), now() - interval '20 days'),
  (gen_random_uuid(), u_luis,  'servicio', 'carpinteria',  'Carpintero – muebles y reparaciones', 'Arreglo puertas, closets y hago muebles a medida.', 'a tratar', '51999000005', public.punto(v_lat + 0.0048, v_lng + 0.0036), now() - interval '8 days'),
  (gen_random_uuid(), u_ana,   'servicio', 'mascotas',     'Paseo perros por las mañanas',        'Paseos de 45 min por el malecón. Grupos de máximo 3 perritos.', 'S/ 15 por paseo', '51999000004', public.punto(v_lat - 0.0015, v_lng - 0.0042), now() - interval '5 days'),
  (gen_random_uuid(), u_rosa,  'servicio', 'clases',       'Clases de matemática para escolares', 'Primaria y secundaria. En mi casa o a domicilio.', 'S/ 25 la hora', '51999000006', public.punto(v_lat + 0.0008, v_lng + 0.0061), now() - interval '3 days'),
  (gen_random_uuid(), u_carlos,'servicio', 'cerrajeria',   'Cerrajería 24 h – Carlos',            'Apertura de puertas, cambio de chapas, duplicados.', 'desde S/ 30', '51999000007', public.punto(v_lat - 0.0055, v_lng - 0.0020), now() - interval '30 days'),
  (gen_random_uuid(), u_luis,  'servicio', 'gasfiteria',   'Gasfitero – Luis (fines de semana)',  'Solo sábados y domingos.', 'desde S/ 35', '51999000005', public.punto(v_lat + 0.0070, v_lng - 0.0050), now() - interval '2 days'),
  (gen_random_uuid(), u_rosa,  'servicio', 'otro',         'Costura y arreglos de ropa',          'Bastas, cierres, ajustes. Entrego en 2 días.', 'desde S/ 10', '51999000006', public.punto(v_lat - 0.0010, v_lng + 0.0015), now() - interval '15 days');

  -- ---------------- Recomendaciones ----------------
  insert into public.publicaciones (client_id, autor_id, tipo, categoria, titulo, descripcion, ubicacion, creado_en) values
  (gen_random_uuid(), u_ana,  'recomendacion', 'otro',    'Recomiendo la bodega de Don Pepe',          'Fían a los vecinos de siempre y tienen pan fresco a las 6 am.', public.punto(v_lat + 0.0012, v_lng - 0.0030), now() - interval '4 days'),
  (gen_random_uuid(), u_jose, 'recomendacion', 'otro',    'Menú casero a S/ 10 en la Sra. Juana',      'Jr. Porta cuadra 2. Sopa y segundo, limpio y rico.', public.punto(v_lat - 0.0025, v_lng - 0.0012), now() - interval '6 days'),
  (gen_random_uuid(), u_maria,'recomendacion', 'clases',  'Buen taller de guitarra para niños',        'Mi hijo va hace 1 año, el profe es muy paciente.', public.punto(v_lat + 0.0035, v_lng + 0.0010), now() - interval '9 days');

  -- ---------------- Muro solidario: piden ----------------
  insert into public.publicaciones (client_id, autor_id, tipo, categoria, titulo, descripcion, ubicacion, creado_en) values
  (gen_random_uuid(), u_rosa,  'favor_pide', 'herramientas',  'Necesito una escalera por 2 horas',          'Para cambiar un foco alto. La devuelvo el mismo día.', public.punto(v_lat + 0.0005, v_lng + 0.0020), now() - interval '3 hours'),
  (gen_random_uuid(), u_carlos,'favor_pide', 'movilidad',     'Alguien que lleve a mi mamá a cita médica',  'Jueves 9 am al Hospital Casimiro Ulloa. Silla de ruedas plegable.', public.punto(v_lat - 0.0040, v_lng + 0.0045), now() - interval '1 day'),
  (gen_random_uuid(), u_ana,   'favor_pide', 'habilidades',   'Ayuda para configurar celular de mi abuela', 'Solo 20 minutos, WhatsApp y videollamada.', public.punto(v_lat + 0.0028, v_lng - 0.0055), now() - interval '2 days'),
  (gen_random_uuid(), u_jose,  'favor_pide', 'materiales',    'Busco cartones y cajas para mudanza',        'Las recojo yo.', public.punto(v_lat - 0.0018, v_lng + 0.0008), now() - interval '5 hours');

  -- ---------------- Muro solidario: ofrecen ----------------
  insert into public.publicaciones (client_id, autor_id, tipo, categoria, titulo, descripcion, ubicacion, creado_en) values
  (gen_random_uuid(), u_luis,  'favor_ofrece', 'herramientas', 'Presto taladro y caja de herramientas',   'Fines de semana. Solo pido que lo devuelvan limpio.', public.punto(v_lat + 0.0046, v_lng + 0.0030), now() - interval '2 days'),
  (gen_random_uuid(), u_maria, 'favor_ofrece', 'materiales',   'Regalo ropa de bebé 0–12 meses',           'En buen estado, 2 bolsas.', public.punto(v_lat + 0.0020, v_lng - 0.0016), now() - interval '1 day'),
  (gen_random_uuid(), u_rosa,  'favor_ofrece', 'habilidades',  'Enseño a hacer pan en casa (gratis)',      'Sábado 10 am, traigan su delantal.', public.punto(v_lat + 0.0009, v_lng + 0.0058), now() - interval '6 hours'),
  (gen_random_uuid(), u_carlos,'favor_ofrece', 'ayuda_temporal','Cuido mascotas si viajas (gratis)',       'Tengo patio. Perros pequeños o gatos.', public.punto(v_lat - 0.0050, v_lng - 0.0024), now() - interval '4 days'),
  (gen_random_uuid(), u_ana,   'favor_ofrece', 'movilidad',    'Voy a Surquillo cada mañana, llevo a 2',  'Salgo 7:30 am desde Av. Larco.', public.punto(v_lat - 0.0012, v_lng - 0.0040), now() - interval '12 hours');

  -- ---------------- Avales (Visto Bueno Vecinal) ----------------
  insert into public.avales (publicacion_id, usuario_id, comentario, ubicacion_aval)
  select p.id, u.id, c.comentario, public.punto(v_lat + 0.001, v_lng + 0.001)
    from public.publicaciones p
    join (values
      ('Gasfitería a domicilio – María',      'jose@ayni.pe',   'Vino en 1 hora y arregló la fuga.'),
      ('Gasfitería a domicilio – María',      'ana@ayni.pe',    'Precio justo, muy recomendada.'),
      ('Gasfitería a domicilio – María',      'luis@ayni.pe',   null),
      ('Gasfitería a domicilio – María',      'rosa@ayni.pe',   'Siempre la llamo.'),
      ('Gasfitería a domicilio – María',      'carlos@ayni.pe', null),
      ('Gasfitería a domicilio – María',      'moderador@ayni.pe', null),
      ('Electricista certificado – José',     'maria@ayni.pe',  'Serio y puntual.'),
      ('Electricista certificado – José',     'ana@ayni.pe',    null),
      ('Electricista certificado – José',     'carlos@ayni.pe', 'Me arregló el tablero.'),
      ('Carpintero – muebles y reparaciones', 'rosa@ayni.pe',   'Hizo mi closet, quedó lindo.'),
      ('Paseo perros por las mañanas',        'luis@ayni.pe',   'Mi perro la adora.'),
      ('Paseo perros por las mañanas',        'jose@ayni.pe',   null),
      ('Clases de matemática para escolares', 'carlos@ayni.pe', 'Mi hija subió sus notas.'),
      ('Cerrajería 24 h – Carlos',            'maria@ayni.pe',  'Me abrió la puerta a las 2 am.'),
      ('Recomiendo la bodega de Don Pepe',    'rosa@ayni.pe',   null),
      ('Recomiendo la bodega de Don Pepe',    'luis@ayni.pe',   null),
      ('Menú casero a S/ 10 en la Sra. Juana','ana@ayni.pe',    'Confirmado, riquísimo.'),
      ('Presto taladro y caja de herramientas','maria@ayni.pe', 'Ya me lo prestó una vez.')
    ) as c(titulo, email, comentario) on c.titulo = p.titulo
    join auth.users u on u.email = c.email;

  -- ---------------- Recursos de emergencia (directorio offline) ----------------
  insert into public.recursos_emergencia (nombre, tipo, telefono, direccion, ubicacion, zona, orden) values
  ('Bomberos',                           'bomberos', '116', null, null, 'Perú', 1),
  ('SAMU – Emergencias médicas',         'samu',     '106', null, null, 'Perú', 2),
  ('Policía Nacional',                   'policia',  '105', null, null, 'Perú', 3),
  ('INDECI – Defensa Civil',             'indeci',   '115', null, null, 'Perú', 4),
  ('Serenazgo Miraflores (Alerta Miraflores)', 'serenazgo', '013133773', 'Av. José Pardo 601', public.punto(-12.1186, -77.0354), 'Miraflores', 10),
  ('Hospital de Emergencias Casimiro Ulloa', 'hospital', '012040900', 'Av. República de Panamá 6355', public.punto(-12.1278, -77.0163), 'Miraflores', 20),
  ('Punto de encuentro: Parque Kennedy', 'punto_encuentro', null, 'Av. Diagonal con Av. Larco', public.punto(-12.1196, -77.0300), 'Miraflores', 30),
  ('Punto de encuentro: Parque Reducto', 'punto_encuentro', null, 'Av. Benavides cuadra 6', public.punto(-12.1273, -77.0239), 'Miraflores', 31),
  ('Albergue temporal: Complejo Manuel Bonilla', 'albergue', null, 'Av. del Ejército 1086', public.punto(-12.1172, -77.0459), 'Miraflores', 40),
  ('Brigada Vecinal Miraflores – Zona 3', 'grupo_apoyo', '51999000001', 'Coordinan por WhatsApp', public.punto(-12.1210, -77.0290), 'Miraflores', 50),
  ('Junta Vecinal Surquillo – Cercado',  'grupo_apoyo', '51999000008', null, public.punto(-12.1130, -77.0190), 'Surquillo', 51);

  -- ---------------- Emergencia de demo (inactiva; se activa desde /admin) ----------------
  insert into public.emergencias (titulo, tipo, descripcion, centro, radio_m, activa, creado_por, creado_en, cerrado_en)
  values ('Sismo 7.0 – Lima', 'sismo', 'Sismo de magnitud 7.0 con epicentro frente a Lima. Reporta tu situación y ofrece recursos.',
          public.punto(v_lat, v_lng), 5000, false, u_mod, now() - interval '1 day', now() - interval '1 day')
  returning id into v_emerg;

  -- Reportes/recursos ligados a esa emergencia (quedan "resueltos" como historial)
  insert into public.publicaciones (client_id, autor_id, tipo, categoria, titulo, descripcion, ubicacion, urgencia, emergencia_id, estado, creado_en) values
  (gen_random_uuid(), u_rosa,  'emergencia_reporte', 'otro',   'Adulto mayor sin poder bajar del 2.º piso', 'Mi vecina de 82 años, escaleras con grietas.', public.punto(v_lat + 0.0015, v_lng + 0.0010), 3, v_emerg, 'resuelta', now() - interval '1 day'),
  (gen_random_uuid(), u_jose,  'emergencia_recurso', 'agua',   'Tengo 40 L de agua y espacio para 4 personas', 'Casa de un piso, patio amplio.', public.punto(v_lat - 0.0020, v_lng - 0.0030), null, v_emerg, 'resuelta', now() - interval '1 day');
end $$;
