
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Tabla de usuarios (perfil extendido)
CREATE TABLE public.usuarios (
    id UUID REFERENCES auth.users(id) PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    telefono VARCHAR(20),
    email VARCHAR(255) NOT NULL,
    fecha_nacimiento DATE,
    genero VARCHAR(20) CHECK (genero IN ('masculino', 'femenino', 'otro', 'prefiero_no_decir')),
    preferencias_comunicacion JSONB DEFAULT '{"email": true, "sms": false, "whatsapp": false}',
    notas_especiales TEXT,
    cliente_frecuente BOOLEAN DEFAULT FALSE,
    descuento_porcentaje INTEGER DEFAULT 0 CHECK (descuento_porcentaje >= 0 AND descuento_porcentaje <= 100),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de categorías de servicios
CREATE TABLE public.categorias_servicios (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    descripcion TEXT,
    icono VARCHAR(50), -- Nombre del ícono para la UI
    color VARCHAR(7) DEFAULT '#6366f1', -- Color hex para la categoría
    orden INTEGER DEFAULT 0,
    activo BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de servicios mejorada
CREATE TABLE public.servicios (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    categoria_id UUID REFERENCES public.categorias_servicios(id) ON DELETE SET NULL,
    nombre VARCHAR(150) NOT NULL,
    descripcion TEXT,
    precio DECIMAL(10,2) NOT NULL CHECK (precio >= 0),
    duracion_minutos INTEGER NOT NULL CHECK (duracion_minutos > 0),
    genero_objetivo VARCHAR(20) CHECK (genero_objetivo IN ('masculino', 'femenino', 'unisex')) DEFAULT 'unisex',
    requiere_consulta BOOLEAN DEFAULT FALSE,
    productos_incluidos TEXT[],
    imagen_url TEXT,
    activo BOOLEAN DEFAULT TRUE,
    popularidad INTEGER DEFAULT 0,
    descuento_porcentaje INTEGER DEFAULT 0 CHECK (descuento_porcentaje >= 0 AND descuento_porcentaje <= 100),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de estilistas/profesionales
CREATE TABLE public.estilistas (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    especialidades TEXT[],
    telefono VARCHAR(20),
    email VARCHAR(255),
    biografia TEXT,
    años_experiencia INTEGER DEFAULT 0,
    calificacion_promedio DECIMAL(3,2) DEFAULT 0.00 CHECK (calificacion_promedio >= 0 AND calificacion_promedio <= 5),
    foto_url TEXT,
    activo BOOLEAN DEFAULT TRUE,
    horario_trabajo JSONB DEFAULT '{"lunes": {"inicio": "09:00", "fin": "18:00"}, "martes": {"inicio": "09:00", "fin": "18:00"}, "miercoles": {"inicio": "09:00", "fin": "18:00"}, "jueves": {"inicio": "09:00", "fin": "18:00"}, "viernes": {"inicio": "09:00", "fin": "18:00"}, "sabado": {"inicio": "09:00", "fin": "16:00"}, "domingo": {"cerrado": true}}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de citas mejorada
CREATE TABLE public.citas (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    usuario_id UUID REFERENCES public.usuarios(id) ON DELETE CASCADE,
    servicio_id UUID REFERENCES public.servicios(id) ON DELETE RESTRICT,
    estilista_id UUID REFERENCES public.estilistas(id) ON DELETE SET NULL,
    fecha_hora TIMESTAMP WITH TIME ZONE NOT NULL,
    estado VARCHAR(20) CHECK (estado IN ('pendiente', 'confirmada', 'en_proceso', 'completada', 'cancelada', 'no_asistio')) DEFAULT 'pendiente',
    notas TEXT,
    precio_final DECIMAL(10,2),
    descuento_aplicado DECIMAL(10,2) DEFAULT 0,
    metodo_pago VARCHAR(30) CHECK (metodo_pago IN ('efectivo', 'tarjeta', 'transferencia', 'pendiente')) DEFAULT 'pendiente',
    calificacion INTEGER CHECK (calificacion >= 1 AND calificacion <= 5),
    comentario_calificacion TEXT,
    recordatorio_enviado BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de horarios disponibles
CREATE TABLE public.horarios_disponibles (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    estilista_id UUID REFERENCES public.estilistas(id) ON DELETE CASCADE,
    fecha DATE NOT NULL,
    hora_inicio TIME NOT NULL,
    hora_fin TIME NOT NULL,
    disponible BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Triggers para actualizar timestamps
CREATE TRIGGER update_usuarios_updated_at BEFORE UPDATE ON public.usuarios FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
CREATE TRIGGER update_categorias_servicios_updated_at BEFORE UPDATE ON public.categorias_servicios FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
CREATE TRIGGER update_servicios_updated_at BEFORE UPDATE ON public.servicios FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
CREATE TRIGGER update_estilistas_updated_at BEFORE UPDATE ON public.estilistas FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();
CREATE TRIGGER update_citas_updated_at BEFORE UPDATE ON public.citas FOR EACH ROW EXECUTE PROCEDURE update_updated_at_column();

-- Función para crear usuario automáticamente
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.usuarios (id, nombre, apellido, email)
    VALUES (
        NEW.id,
        COALESCE(NEW.raw_user_meta_data->>'nombre', 'Usuario'),
        COALESCE(NEW.raw_user_meta_data->>'apellido', 'Nuevo'),
        NEW.email
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger para crear usuario automáticamente
CREATE OR REPLACE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Políticas de seguridad (RLS)
ALTER TABLE public.usuarios ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categorias_servicios ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.servicios ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.estilistas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.citas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.horarios_disponibles ENABLE ROW LEVEL SECURITY;

-- Políticas para usuarios
CREATE POLICY "Los usuarios pueden ver su propio perfil" ON public.usuarios FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Los usuarios pueden actualizar su propio perfil" ON public.usuarios FOR UPDATE USING (auth.uid() = id);

-- Políticas para categorías y servicios (lectura pública)
CREATE POLICY "Todos pueden ver categorías activas" ON public.categorias_servicios FOR SELECT USING (activo = true);
CREATE POLICY "Todos pueden ver servicios activos" ON public.servicios FOR SELECT USING (activo = true);
CREATE POLICY "Todos pueden ver estilistas activos" ON public.estilistas FOR SELECT USING (activo = true);
CREATE POLICY "Todos pueden ver horarios disponibles" ON public.horarios_disponibles FOR SELECT USING (disponible = true);

-- Políticas para citas
CREATE POLICY "Los usuarios pueden ver sus propias citas" ON public.citas FOR SELECT USING (auth.uid() = usuario_id);
CREATE POLICY "Los usuarios pueden crear sus propias citas" ON public.citas FOR INSERT WITH CHECK (auth.uid() = usuario_id);
CREATE POLICY "Los usuarios pueden actualizar sus propias citas" ON public.citas FOR UPDATE USING (auth.uid() = usuario_id);

-- Insertar categorías de servicios para peluquería unisex
INSERT INTO public.categorias_servicios (nombre, descripcion, icono, color, orden) VALUES
('Cortes y Peinados', 'Cortes modernos y peinados para todos los estilos', 'content_cut', '#e91e63', 1),
('Coloración', 'Tintes, mechas, balayage y tratamientos de color', 'palette', '#9c27b0', 2),
('Tratamientos Capilares', 'Hidratación, reparación y cuidado del cabello', 'spa', '#00bcd4', 3),
('Peinados Especiales', 'Peinados para eventos, bodas y ocasiones especiales', 'auto_awesome', '#ff9800', 4),
('Cuidado Facial', 'Limpieza facial, depilación de cejas y cuidado de la piel', 'face', '#4caf50', 5),
('Manicure y Pedicure', 'Cuidado completo de manos y pies', 'back_hand', '#f44336', 6),
('Servicios para Hombres', 'Servicios especializados para el cuidado masculino', 'man', '#607d8b', 7),
('Servicios para Mujeres', 'Servicios especializados para el cuidado femenino', 'woman', '#e91e63', 8);

-- Insertar servicios específicos de peluquería unisex
INSERT INTO public.servicios (categoria_id, nombre, descripcion, precio, duracion_minutos, genero_objetivo, productos_incluidos) VALUES
-- Cortes y Peinados
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Cortes y Peinados'), 'Corte Clásico Unisex', 'Corte tradicional adaptado a tu estilo personal', 25.00, 45, 'unisex', ARRAY['Shampoo', 'Acondicionador', 'Styling']),
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Cortes y Peinados'), 'Corte Moderno', 'Cortes actuales siguiendo las últimas tendencias', 35.00, 60, 'unisex', ARRAY['Shampoo', 'Acondicionador', 'Styling', 'Cera o Gel']),
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Cortes y Peinados'), 'Corte + Barba', 'Corte de cabello con arreglo de barba incluido', 40.00, 75, 'masculino', ARRAY['Shampoo', 'Acondicionador', 'Aceite para barba', 'Styling']),
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Cortes y Peinados'), 'Corte Infantil', 'Corte especial para niños con paciencia y cuidado', 20.00, 30, 'unisex', ARRAY['Shampoo suave', 'Acondicionador']),

-- Coloración
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Coloración'), 'Tinte Completo', 'Coloración total del cabello con productos profesionales', 60.00, 120, 'unisex', ARRAY['Tinte profesional', 'Shampoo', 'Mascarilla', 'Protector']),
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Coloración'), 'Mechas Tradicionales', 'Mechas con gorro o papel aluminio', 80.00, 150, 'unisex', ARRAY['Decolorante', 'Tinte', 'Shampoo', 'Mascarilla']),
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Coloración'), 'Balayage', 'Técnica de coloración natural y degradada', 120.00, 180, 'unisex', ARRAY['Decolorante', 'Tinte', 'Shampoo', 'Mascarilla', 'Protector térmico']),
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Coloración'), 'Retoque de Raíces', 'Aplicación de color solo en raíces', 45.00, 90, 'unisex', ARRAY['Tinte', 'Shampoo', 'Acondicionador']),

-- Tratamientos Capilares
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Tratamientos Capilares'), 'Hidratación Profunda', 'Tratamiento intensivo para cabello seco y dañado', 50.00, 90, 'unisex', ARRAY['Mascarilla hidratante', 'Shampoo', 'Acondicionador', 'Sérum']),
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Tratamientos Capilares'), 'Keratina', 'Alisado y reparación con keratina', 150.00, 240, 'unisex', ARRAY['Keratina', 'Shampoo sin sal', 'Acondicionador', 'Protector térmico']),
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Tratamientos Capilares'), 'Botox Capilar', 'Tratamiento reparador y rejuvenecedor', 80.00, 120, 'unisex', ARRAY['Botox capilar', 'Shampoo', 'Mascarilla', 'Sérum']),

-- Peinados Especiales
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Peinados Especiales'), 'Peinado de Novia', 'Peinado elegante para el día más especial', 100.00, 120, 'femenino', ARRAY['Productos de fijación', 'Accesorios', 'Spray fijador']),
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Peinados Especiales'), 'Peinado de Fiesta', 'Peinado sofisticado para eventos especiales', 60.00, 90, 'unisex', ARRAY['Productos de fijación', 'Spray fijador']),
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Peinados Especiales'), 'Ondas y Rizos', 'Creación de ondas naturales o rizos definidos', 40.00, 60, 'unisex', ARRAY['Mousse', 'Crema para rizos', 'Difusor']),

-- Cuidado Facial
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Cuidado Facial'), 'Depilación de Cejas', 'Diseño y depilación profesional de cejas', 15.00, 30, 'unisex', ARRAY['Cera', 'Loción calmante']),
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Cuidado Facial'), 'Limpieza Facial Básica', 'Limpieza profunda y hidratación facial', 35.00, 60, 'unisex', ARRAY['Limpiador', 'Exfoliante', 'Mascarilla', 'Hidratante']),
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Cuidado Facial'), 'Depilación Facial Completa', 'Depilación de cejas, labio superior y mentón', 25.00, 45, 'femenino', ARRAY['Cera', 'Loción calmante']),

-- Manicure y Pedicure
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Manicure y Pedicure'), 'Manicure Clásico', 'Cuidado completo de manos y uñas', 20.00, 45, 'unisex', ARRAY['Esmalte base', 'Esmalte color', 'Top coat', 'Crema hidratante']),
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Manicure y Pedicure'), 'Pedicure Completo', 'Cuidado integral de pies y uñas', 30.00, 60, 'unisex', ARRAY['Exfoliante', 'Esmalte', 'Crema hidratante']),
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Manicure y Pedicure'), 'Manicure + Pedicure', 'Combo completo de manos y pies', 45.00, 90, 'unisex', ARRAY['Esmaltes', 'Cremas', 'Exfoliante']),

-- Servicios para Hombres
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Servicios para Hombres'), 'Afeitado Clásico', 'Afeitado tradicional con navaja y toallas calientes', 25.00, 45, 'masculino', ARRAY['Espuma de afeitar', 'Loción aftershave', 'Toallas calientes']),
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Servicios para Hombres'), 'Arreglo de Barba', 'Diseño y mantenimiento de barba', 20.00, 30, 'masculino', ARRAY['Aceite para barba', 'Bálsamo', 'Cera']),
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Servicios para Hombres'), 'Combo Masculino Completo', 'Corte + barba + cejas + masaje capilar', 55.00, 90, 'masculino', ARRAY['Productos completos de cuidado masculino']),

-- Servicios para Mujeres
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Servicios para Mujeres'), 'Brushing', 'Secado y peinado con cepillo', 25.00, 45, 'femenino', ARRAY['Protector térmico', 'Spray fijador']),
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Servicios para Mujeres'), 'Alisado Temporal', 'Alisado con plancha y productos protectores', 30.00, 60, 'femenino', ARRAY['Protector térmico', 'Sérum alisador', 'Spray fijador']),
((SELECT id FROM public.categorias_servicios WHERE nombre = 'Servicios para Mujeres'), 'Paquete Novia Completo', 'Corte + color + peinado + maquillaje', 200.00, 300, 'femenino', ARRAY['Productos completos de belleza']);

-- Insertar estilistas de ejemplo
INSERT INTO public.estilistas (nombre, apellido, especialidades, telefono, email, biografia, años_experiencia, calificacion_promedio) VALUES
('María', 'González', ARRAY['Coloración', 'Cortes femeninos', 'Peinados de novia'], '+1234567890', 'maria@peluqueria.com', 'Especialista en coloración con 8 años de experiencia. Apasionada por crear looks únicos.', 8, 4.8),
('Carlos', 'Rodríguez', ARRAY['Cortes masculinos', 'Barbería', 'Afeitado clásico'], '+1234567891', 'carlos@peluqueria.com', 'Maestro barbero con técnicas tradicionales y modernas. Experto en cuidado masculino.', 12, 4.9),
('Ana', 'Martínez', ARRAY['Tratamientos capilares', 'Keratina', 'Hidratación'], '+1234567892', 'ana@peluqueria.com', 'Especialista en salud capilar y tratamientos reparadores. Certificada en técnicas avanzadas.', 6, 4.7),
('Diego', 'López', ARRAY['Cortes unisex', 'Peinados modernos', 'Styling'], '+1234567893', 'diego@peluqueria.com', 'Estilista versátil con enfoque en tendencias actuales. Creativo y detallista.', 5, 4.6);

-- Índices para mejorar rendimiento
CREATE INDEX idx_citas_usuario_fecha ON public.citas(usuario_id, fecha_hora);
CREATE INDEX idx_citas_estilista_fecha ON public.citas(estilista_id, fecha_hora);
CREATE INDEX idx_servicios_categoria ON public.servicios(categoria_id);
CREATE INDEX idx_servicios_activo ON public.servicios(activo);
CREATE INDEX idx_horarios_estilista_fecha ON public.horarios_disponibles(estilista_id, fecha);

-- Comentarios para documentación
COMMENT ON TABLE public.usuarios IS 'Perfiles de usuarios/clientes de la peluquería';
COMMENT ON TABLE public.categorias_servicios IS 'Categorías para organizar los servicios de la peluquería';
COMMENT ON TABLE public.servicios IS 'Servicios ofrecidos por la peluquería unisex';
COMMENT ON TABLE public.estilistas IS 'Profesionales que trabajan en la peluquería';
COMMENT ON TABLE public.citas IS 'Reservas de citas de los clientes';
COMMENT ON TABLE public.horarios_disponibles IS 'Horarios disponibles de cada estilista';