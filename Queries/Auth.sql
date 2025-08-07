ALTER TABLE users 
ADD COLUMN email TEXT UNIQUE NOT NULL DEFAULT '';

CREATE OR REPLACE FUNCTION public.handle_auth_user_created()
RETURNS TRIGGER AS $$
BEGIN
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
    NEW.raw_user_meta_data->>'name',
    NEW.raw_user_meta_data->>'phone',
    0.0,
    0.0,
    '',
    0.0
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_auth_user_created();

CREATE POLICY "Users can view their own data" ON "public"."users"
  FOR SELECT USING (auth.uid()::text = "userID"::text);

CREATE POLICY "Users can update their own data" ON "public"."users"
  FOR UPDATE USING (auth.uid()::text = "userID"::text);

ALTER TABLE "public"."users" ENABLE ROW LEVEL SECURITY;

GRANT SELECT, UPDATE ON "public"."users" TO authenticated;

CREATE OR REPLACE FUNCTION public.sync_user_selected_crops()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE public.users
  SET selected_crops = (
    SELECT array_agg("cropID") 
    FROM "userSelectedCrops" 
    WHERE "userID" = NEW."userID"
  )
  WHERE "userID" = NEW."userID";
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_user_crop_change
  AFTER INSERT OR UPDATE OR DELETE ON "userSelectedCrops"
  FOR EACH ROW EXECUTE PROCEDURE public.sync_user_selected_crops();

CREATE POLICY "Users can view their own bookings" ON "public"."bookings"
  FOR SELECT USING (auth.uid()::text = "userID"::text);

CREATE POLICY "Users can create their own bookings" ON "public"."bookings"
  FOR INSERT WITH CHECK (auth.uid()::text = "userID"::text);

CREATE POLICY "Users can update their own bookings" ON "public"."bookings"
  FOR UPDATE USING (auth.uid()::text = "userID"::text);

CREATE POLICY "Users can view all reviews" ON "public"."reviews"
  FOR SELECT USING (true);

CREATE POLICY "Users can create their own reviews" ON "public"."reviews"
  FOR INSERT WITH CHECK (auth.uid()::text = "userID"::text);

CREATE POLICY "Users can update their own reviews" ON "public"."reviews"
  FOR UPDATE USING (auth.uid()::text = "userID"::text);

CREATE POLICY "Users can view all requests" ON "public"."requests"
  FOR SELECT USING (true);

CREATE POLICY "Users can create their own requests" ON "public"."requests"
  FOR INSERT WITH CHECK (auth.uid()::text = "userId"::text);

CREATE POLICY "Users can update their own requests" ON "public"."requests"
  FOR UPDATE USING (auth.uid()::text = "userId"::text);

CREATE POLICY "Users can delete their own requests" ON "public"."requests"
  FOR DELETE USING (auth.uid()::text = "userId"::text);

ALTER TABLE "public"."bookings" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."reviews" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "public"."requests" ENABLE ROW LEVEL SECURITY;

GRANT SELECT, INSERT, UPDATE ON "public"."bookings" TO authenticated;
GRANT SELECT, INSERT, UPDATE ON "public"."reviews" TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON "public"."requests" TO authenticated; 