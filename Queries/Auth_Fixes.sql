CREATE OR REPLACE FUNCTION public.handle_auth_user_created()
RETURNS TRIGGER AS $$
BEGIN
  IF EXISTS (SELECT 1 FROM public.users WHERE "userID" = uuid(NEW.id)) THEN
    RETURN NEW;
  END IF;
  
  INSERT INTO public.users (
    "userID",
    email,
    name,
    phone,
    latitude,
    longitude,
    address,
    "fieldArea"
  ) VALUES (
    uuid(NEW.id),
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'name', split_part(NEW.email, '@', 1)),
    COALESCE(NEW.raw_user_meta_data->>'phone', ''),
    0.0,
    0.0,
    '',
    0.0
  );
  RETURN NEW;
EXCEPTION WHEN others THEN
  RAISE NOTICE 'Error creating user record: %', SQLERRM;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

ALTER TABLE users 
ALTER COLUMN email DROP NOT NULL;

CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'users' AND column_name = 'selectedCrops'
  ) THEN
    IF EXISTS (
      SELECT 1 FROM information_schema.columns 
      WHERE table_name = 'users' AND column_name = 'selected_crops'
    ) THEN
      ALTER TABLE users RENAME COLUMN selected_crops TO "selectedCrops";
    ELSE
      ALTER TABLE users ADD COLUMN "selectedCrops" UUID[] DEFAULT '{}';
    END IF;
  END IF;
END
$$;

CREATE OR REPLACE FUNCTION public.sync_user_selected_crops()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE public.users
  SET "selectedCrops" = (
    SELECT array_agg("cropID") 
    FROM "userSelectedCrops" 
    WHERE "userID" = NEW."userID"
  )
  WHERE "userID" = NEW."userID";
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_tables 
    WHERE tablename = 'users' AND rowsecurity = true
  ) THEN
    ALTER TABLE "public"."users" ENABLE ROW LEVEL SECURITY;
  END IF;
  
  IF NOT EXISTS (
    SELECT 1 FROM pg_tables 
    WHERE tablename = 'bookings' AND rowsecurity = true
  ) THEN
    ALTER TABLE "public"."bookings" ENABLE ROW LEVEL SECURITY;
  END IF;
  
  IF NOT EXISTS (
    SELECT 1 FROM pg_tables 
    WHERE tablename = 'reviews' AND rowsecurity = true
  ) THEN
    ALTER TABLE "public"."reviews" ENABLE ROW LEVEL SECURITY;
  END IF;
  
  IF NOT EXISTS (
    SELECT 1 FROM pg_tables 
    WHERE tablename = 'requests' AND rowsecurity = true
  ) THEN
    ALTER TABLE "public"."requests" ENABLE ROW LEVEL SECURITY;
  END IF;
END
$$; 