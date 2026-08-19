CREATE TYPE public.order_status AS ENUM ('Pending', 'Contacted', 'Completed');

CREATE TABLE public.store_settings (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  store_name text NOT NULL DEFAULT 'Atelier Edit' CHECK (char_length(store_name) BETWEEN 1 AND 80),
  logo_url text CHECK (logo_url IS NULL OR char_length(logo_url) <= 2048),
  primary_color text NOT NULL DEFAULT '#19352D' CHECK (primary_color ~ '^#[0-9A-Fa-f]{6}$'),
  secondary_color text NOT NULL DEFAULT '#C9754D' CHECK (secondary_color ~ '^#[0-9A-Fa-f]{6}$'),
  whatsapp_number text NOT NULL DEFAULT '' CHECK (char_length(whatsapp_number) <= 24),
  announcement_text text NOT NULL DEFAULT 'Complimentary delivery on orders over $120' CHECK (char_length(announcement_text) <= 180),
  social_links jsonb NOT NULL DEFAULT '{}'::jsonb CHECK (jsonb_typeof(social_links) = 'object'),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.store_settings TO anon, authenticated;
GRANT INSERT, UPDATE, DELETE ON public.store_settings TO authenticated;
GRANT ALL ON public.store_settings TO service_role;
ALTER TABLE public.store_settings ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Public can view store settings" ON public.store_settings FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "Authenticated admins can add store settings" ON public.store_settings FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Authenticated admins can update store settings" ON public.store_settings FOR UPDATE TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Authenticated admins can delete store settings" ON public.store_settings FOR DELETE TO authenticated USING (true);

CREATE TABLE public.products (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL CHECK (char_length(name) BETWEEN 1 AND 120),
  price numeric(12,2) NOT NULL CHECK (price >= 0),
  description text NOT NULL DEFAULT '' CHECK (char_length(description) <= 4000),
  material text NOT NULL DEFAULT '' CHECK (char_length(material) <= 1000),
  stock integer NOT NULL DEFAULT 0 CHECK (stock >= 0),
  image_url text CHECK (image_url IS NULL OR char_length(image_url) <= 2048),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
GRANT SELECT ON public.products TO anon, authenticated;
GRANT INSERT, UPDATE, DELETE ON public.products TO authenticated;
GRANT ALL ON public.products TO service_role;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Public can view products" ON public.products FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "Authenticated admins can add products" ON public.products FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Authenticated admins can update products" ON public.products FOR UPDATE TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Authenticated admins can delete products" ON public.products FOR DELETE TO authenticated USING (true);

CREATE TABLE public.orders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_name text NOT NULL CHECK (char_length(customer_name) BETWEEN 1 AND 100),
  customer_phone text NOT NULL CHECK (char_length(customer_phone) BETWEEN 7 AND 24),
  order_items jsonb NOT NULL CHECK (jsonb_typeof(order_items) = 'array' AND jsonb_array_length(order_items) BETWEEN 1 AND 50),
  total_price numeric(12,2) NOT NULL CHECK (total_price >= 0),
  status public.order_status NOT NULL DEFAULT 'Pending',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
GRANT INSERT ON public.orders TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.orders TO authenticated;
GRANT ALL ON public.orders TO service_role;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Guests can place orders" ON public.orders FOR INSERT TO anon WITH CHECK (status = 'Pending');
CREATE POLICY "Authenticated admins can view orders" ON public.orders FOR SELECT TO authenticated USING (true);
CREATE POLICY "Authenticated admins can add orders" ON public.orders FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Authenticated admins can update orders" ON public.orders FOR UPDATE TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Authenticated admins can delete orders" ON public.orders FOR DELETE TO authenticated USING (true);

CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = public
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

CREATE TRIGGER set_store_settings_updated_at BEFORE UPDATE ON public.store_settings FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER set_products_updated_at BEFORE UPDATE ON public.products FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER set_orders_updated_at BEFORE UPDATE ON public.orders FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE INDEX orders_created_at_idx ON public.orders (created_at DESC);
CREATE INDEX orders_status_idx ON public.orders (status);
CREATE INDEX products_created_at_idx ON public.products (created_at DESC);

INSERT INTO public.store_settings (store_name, primary_color, secondary_color, whatsapp_number, announcement_text, social_links)
VALUES ('Atelier Edit', '#19352D', '#C9754D', '15551234567', 'Complimentary delivery on orders over $120', '{"instagram":"https://instagram.com","facebook":"https://facebook.com"}'::jsonb);

INSERT INTO public.products (name, price, description, material, stock, image_url) VALUES
('Sculpted Arc Earrings', 48.00, 'A softly sculpted statement pair designed to frame the face. Lightweight enough for all-day wear with a polished, gallery-inspired silhouette.', 'Gold-plated recycled brass. Nickel-free posts. Store dry and polish gently with a soft cloth.', 14, '/images/arc-earrings.jpg'),
('No. 3 Silk Scarf', 72.00, 'A fluid square scarf with a hand-drawn botanical motif. Style it at the neck, over the hair, or tied to your favorite carryall.', '100% silk twill with hand-rolled edges. Dry clean only.', 8, '/images/silk-scarf.jpg'),
('Petite Form Bag', 138.00, 'A compact structured bag with a softly curved profile, magnetic closure, and an interior card pocket.', 'Responsibly sourced pebbled leather, cotton lining, brushed metal hardware.', 5, '/images/petite-bag.jpg'),
('Signet Cuff', 64.00, 'An open cuff with a weighty, minimal profile that layers beautifully or stands confidently on its own.', '18k gold-plated stainless steel. Water resistant. Wipe clean after wear.', 0, '/images/signet-cuff.jpg'),
('Studio Chain', 86.00, 'A refined everyday chain with alternating organic links and an adjustable closure for effortless layering.', 'Gold vermeil over recycled sterling silver. Adjustable 41–48 cm.', 11, '/images/studio-chain.jpg'),
('Linen Knot Headband', 38.00, 'An easy, softly structured headband finished with a hand-tied center knot and comfortable flexible band.', 'European linen over a flexible padded base. Spot clean.', 19, '/images/linen-headband.jpg');