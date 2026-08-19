ALTER TABLE public.store_settings
  ADD COLUMN hero_headline text NOT NULL DEFAULT 'Objects of quiet distinction',
  ADD COLUMN hero_subtitle text NOT NULL DEFAULT 'Considered pieces for everyday life, selected with an eye for form, function, and lasting quality.',
  ADD COLUMN promotional_text text NOT NULL DEFAULT 'A considered collection, made for you',
  ADD COLUMN about_text text NOT NULL DEFAULT 'We bring together distinctive products chosen for quality, utility, and enduring appeal.',
  ADD COLUMN contact_text text NOT NULL DEFAULT 'Questions about a product or order? Contact us and we will be happy to help.',
  ADD COLUMN hero_image_url text;