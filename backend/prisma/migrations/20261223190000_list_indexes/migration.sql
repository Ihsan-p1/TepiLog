-- Without these, opening Saya, a photo's comments or the saved places reads the
-- whole table, and the trending query reads every photo of every place.
CREATE INDEX "idx_posts_location_uploaded" ON "posts"("location_id", "uploaded_at");
CREATE INDEX "idx_posts_user_uploaded" ON "posts"("user_id", "uploaded_at" DESC);
CREATE INDEX "idx_comments_post_created" ON "comments"("post_id", "created_at");
CREATE INDEX "idx_saved_locations_user_saved" ON "saved_locations"("user_id", "saved_at" DESC);
