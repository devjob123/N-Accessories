ALTER TABLE public.store_settings DROP CONSTRAINT IF EXISTS store_settings_logo_url_check;
ALTER TABLE public.store_settings ADD CONSTRAINT store_settings_logo_url_check CHECK (logo_url IS NULL OR char_length(logo_url) <= 4000000);
ALTER TABLE public.store_settings DROP CONSTRAINT IF EXISTS store_settings_hero_image_url_check;
ALTER TABLE public.store_settings ADD CONSTRAINT store_settings_hero_image_url_check CHECK (hero_image_url IS NULL OR char_length(hero_image_url) <= 4000000);
ALTER TABLE public.products DROP CONSTRAINT IF EXISTS products_image_url_check;
ALTER TABLE public.products ADD CONSTRAINT products_image_url_check CHECK (image_url IS NULL OR char_length(image_url) <= 4000000);