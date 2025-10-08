-- ===============================================
-- TABLES SERVICECONNECT
-- ===============================================

-- Extension pour UUID
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Table des utilisateurs (étendue de auth.users)
CREATE TABLE public.profiles (
  id UUID REFERENCES auth.users(id) PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  first_name TEXT NOT NULL,
  last_name TEXT NOT NULL,
  phone_number TEXT,
  profile_image_url TEXT,
  user_type TEXT NOT NULL CHECK (user_type IN ('client', 'provider')),
  is_email_verified BOOLEAN DEFAULT FALSE,
  is_phone_verified BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Table des services
CREATE TABLE public.services (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  category TEXT NOT NULL CHECK (category IN (
    'artisan', 'beaute', 'nettoyage', 'jardinage', 
    'informatique', 'sante', 'education', 'transport', 
    'evenementiel', 'autre'
  )),
  base_price DECIMAL(10,2) NOT NULL,
  price_type TEXT NOT NULL CHECK (price_type IN ('fixe', 'horaire', 'surDevis')),
  provider_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  image_urls TEXT[] DEFAULT '{}',
  tags TEXT[] DEFAULT '{}',
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'pause', 'inactive')),
  duration INTEGER DEFAULT 60, -- en minutes
  is_available_on_weekends BOOLEAN DEFAULT TRUE,
  location TEXT,
  latitude DECIMAL(10, 8),
  longitude DECIMAL(11, 8),
  max_distance INTEGER DEFAULT 50, -- en km
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Table des réservations
CREATE TABLE public.bookings (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  service_id UUID REFERENCES public.services(id) ON DELETE CASCADE,
  client_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  provider_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  requested_date DATE NOT NULL,
  requested_time TIME,
  status TEXT DEFAULT 'pending' CHECK (status IN (
    'pending', 'confirmed', 'inProgress', 'completed', 'cancelled'
  )),
  total_price DECIMAL(10,2) NOT NULL,
  notes TEXT,
  address TEXT,
  latitude DECIMAL(10, 8),
  longitude DECIMAL(11, 8),
  cancel_reason TEXT,
  payment_status TEXT DEFAULT 'pending' CHECK (payment_status IN (
    'pending', 'paid', 'refunded', 'failed'
  )),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Table des avis
CREATE TABLE public.reviews (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  booking_id UUID REFERENCES public.bookings(id) ON DELETE CASCADE,
  service_id UUID REFERENCES public.services(id) ON DELETE CASCADE,
  client_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  provider_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
  rating DECIMAL(2,1) NOT NULL CHECK (rating >= 1 AND rating <= 5),
  comment TEXT,
  image_urls TEXT[] DEFAULT '{}',
  is_verified BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ===============================================
-- TRIGGERS POUR UPDATED_AT
-- ===============================================

-- Fonction pour mettre à jour updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ language 'plpgsql';

-- Triggers
CREATE TRIGGER update_profiles_updated_at 
  BEFORE UPDATE ON public.profiles 
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_services_updated_at 
  BEFORE UPDATE ON public.services 
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_bookings_updated_at 
  BEFORE UPDATE ON public.bookings 
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ===============================================
-- FONCTION POUR CRÉER UN PROFIL AUTOMATIQUEMENT
-- ===============================================

-- Fonction pour créer automatiquement un profil lors de l'inscription
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, first_name, last_name, user_type)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'first_name', 'User'),
    COALESCE(NEW.raw_user_meta_data->>'last_name', ''),
    COALESCE(NEW.raw_user_meta_data->>'user_type', 'client')
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger pour créer automatiquement un profil
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ===============================================
-- RLS (ROW LEVEL SECURITY)
-- ===============================================

-- Activer RLS sur toutes les tables
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.services ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;

-- Politiques pour les profils
CREATE POLICY "Les utilisateurs peuvent voir leur propre profil" ON public.profiles
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Les utilisateurs peuvent mettre à jour leur propre profil" ON public.profiles
  FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Tout le monde peut voir les profils publics des prestataires" ON public.profiles
  FOR SELECT USING (user_type = 'provider');

-- Politiques pour les services
CREATE POLICY "Tout le monde peut voir les services actifs" ON public.services
  FOR SELECT USING (status = 'active');

CREATE POLICY "Les prestataires peuvent gérer leurs services" ON public.services
  FOR ALL USING (auth.uid() = provider_id);

-- Politiques pour les réservations
CREATE POLICY "Les utilisateurs peuvent voir leurs réservations" ON public.bookings
  FOR SELECT USING (auth.uid() = client_id OR auth.uid() = provider_id);

CREATE POLICY "Les clients peuvent créer des réservations" ON public.bookings
  FOR INSERT WITH CHECK (auth.uid() = client_id);

CREATE POLICY "Les utilisateurs concernés peuvent modifier les réservations" ON public.bookings
  FOR UPDATE USING (auth.uid() = client_id OR auth.uid() = provider_id);

-- Politiques pour les avis
CREATE POLICY "Tout le monde peut voir les avis" ON public.reviews
  FOR SELECT USING (true);

CREATE POLICY "Les clients peuvent créer des avis" ON public.reviews
  FOR INSERT WITH CHECK (auth.uid() = client_id);

-- ===============================================
-- INDEXES POUR PERFORMANCE
-- ===============================================

-- Index pour les recherches
CREATE INDEX idx_services_category ON public.services(category);
CREATE INDEX idx_services_provider_id ON public.services(provider_id);
CREATE INDEX idx_services_location ON public.services(latitude, longitude);
CREATE INDEX idx_bookings_client_id ON public.bookings(client_id);
CREATE INDEX idx_bookings_provider_id ON public.bookings(provider_id);
CREATE INDEX idx_bookings_service_id ON public.bookings(service_id);
CREATE INDEX idx_reviews_service_id ON public.reviews(service_id);
CREATE INDEX idx_reviews_provider_id ON public.reviews(provider_id);

-- ===============================================
-- DONNÉES D'EXEMPLE
-- ===============================================

-- Cela sera ajouté une fois les tables créées
-- INSERT INTO public.profiles (id, email, first_name, last_name, user_type) VALUES ...;