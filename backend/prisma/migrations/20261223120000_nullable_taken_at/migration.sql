-- A photo without an EXIF capture date is stored as unknown (NULL), not as its upload time.
-- Rows saved before this keep their value: a false date cannot be told from a real one.
ALTER TABLE "posts" ALTER COLUMN "taken_at" DROP NOT NULL;

-- Match the feed and cover order. Prisma's schema cannot express NULLS LAST, so it lives here only.
DROP INDEX "idx_posts_location_taken";
CREATE INDEX "idx_posts_location_taken" ON "posts"("location_id", "taken_at" DESC NULLS LAST, "id" DESC);
