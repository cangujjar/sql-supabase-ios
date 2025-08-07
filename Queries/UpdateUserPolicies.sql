DROP POLICY IF EXISTS "Users can view their own data" ON "public"."users";

CREATE POLICY "Users can view all users" ON "public"."users"
  FOR SELECT USING (true);

DROP POLICY IF EXISTS "Users can update their own data" ON "public"."users";
CREATE POLICY "Users can update their own data" ON "public"."users"
  FOR UPDATE USING (auth.uid()::text = "userID"::text);

ALTER TABLE "public"."users" FORCE ROW LEVEL SECURITY; 