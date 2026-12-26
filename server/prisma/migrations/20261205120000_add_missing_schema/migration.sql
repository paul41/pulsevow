
-- Add missing enums
CREATE TYPE "SignalSource" AS ENUM ('EXPLICIT', 'INFERRED');
CREATE TYPE "LocationType" AS ENUM ('COUNTRY', 'STATE', 'CITY', 'DISTRICT');
CREATE TYPE "ArticleScope" AS ENUM ('GLOBAL', 'NATIONAL', 'REGIONAL', 'LOCAL');
CREATE TYPE "NotificationType" AS ENUM ('STORY_UPDATE', 'COMMENT_REPLY', 'LIKE', 'SYSTEM');

ALTER TABLE "User"
ADD COLUMN IF NOT EXISTS "language" TEXT NOT NULL DEFAULT 'English';
-- Add missing Article columns
ALTER TABLE "Article"
ADD COLUMN "language" TEXT,
ADD COLUMN "scope" "ArticleScope" NOT NULL DEFAULT 'GLOBAL';

-- Add missing NewsStory column
ALTER TABLE "NewsStory"
ADD COLUMN "lastArticleAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP;

-- Add missing Notification columns
ALTER TABLE "Notification"
ADD COLUMN "articleId" TEXT,
ADD COLUMN "storyId" TEXT,
ADD COLUMN "type" "NotificationType" NOT NULL DEFAULT 'SYSTEM';

-- UserProfile
CREATE TABLE "UserProfile" (
    "userId" TEXT NOT NULL,
    "profession" TEXT,
    "industryId" TEXT,
    "currentLocationId" TEXT,
    "nativeLocationId" TEXT,
    "timezone" TEXT,
    "onboardingCompleted" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "UserProfile_pkey" PRIMARY KEY ("userId")
);

-- UserInterest
CREATE TABLE "UserInterest" (
    "userId" TEXT NOT NULL,
    "categoryId" TEXT NOT NULL,
    "weight" DOUBLE PRECISION NOT NULL DEFAULT 1.0,
    "source" "SignalSource" NOT NULL DEFAULT 'EXPLICIT',
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "UserInterest_pkey" PRIMARY KEY ("userId", "categoryId")
);

-- UserTag
CREATE TABLE "UserTag" (
    "userId" TEXT NOT NULL,
    "tagId" TEXT NOT NULL,
    "weight" DOUBLE PRECISION NOT NULL DEFAULT 1.0,
    "source" "SignalSource" NOT NULL DEFAULT 'EXPLICIT',
    "updatedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "UserTag_pkey" PRIMARY KEY ("userId", "tagId")
);

-- UserEmbedding
CREATE TABLE "UserEmbedding" (
    "userId" TEXT NOT NULL,
    "model" TEXT NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "embedding" vector NOT NULL,
    CONSTRAINT "UserEmbedding_pkey" PRIMARY KEY ("userId")
);

-- HiddenArticle
CREATE TABLE "HiddenArticle" (
    "userId" TEXT NOT NULL,
    "articleId" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "HiddenArticle_pkey" PRIMARY KEY ("userId", "articleId")
);

-- StoryFollow
CREATE TABLE "StoryFollow" (
    "userId" TEXT NOT NULL,
    "storyId" TEXT NOT NULL,
    "notify" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "StoryFollow_pkey" PRIMARY KEY ("userId", "storyId")
);

-- Location
CREATE TABLE "Location" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "slug" TEXT NOT NULL,
    "type" "LocationType" NOT NULL,
    "parentId" TEXT,
    "countryCode" TEXT,
    "latitude" DOUBLE PRECISION,
    "longitude" DOUBLE PRECISION,
    "tagId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "Location_pkey" PRIMARY KEY ("id")
);

-- ArticleIndustry
CREATE TABLE "ArticleIndustry" (
    "articleId" TEXT NOT NULL,
    "industryId" TEXT NOT NULL,
    "confidence" DOUBLE PRECISION,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "ArticleIndustry_pkey" PRIMARY KEY ("articleId", "industryId")
);

-- Indexes
CREATE INDEX "UserProfile_industryId_idx" ON "UserProfile"("industryId");
CREATE INDEX "UserProfile_currentLocationId_idx" ON "UserProfile"("currentLocationId");
CREATE INDEX "UserProfile_nativeLocationId_idx" ON "UserProfile"("nativeLocationId");
CREATE INDEX "UserInterest_categoryId_idx" ON "UserInterest"("categoryId");
CREATE INDEX "UserTag_tagId_idx" ON "UserTag"("tagId");
CREATE INDEX "HiddenArticle_articleId_idx" ON "HiddenArticle"("articleId");
CREATE INDEX "StoryFollow_storyId_idx" ON "StoryFollow"("storyId");
CREATE UNIQUE INDEX "Location_slug_key" ON "Location"("slug");
CREATE UNIQUE INDEX "Location_tagId_key" ON "Location"("tagId");
CREATE INDEX "Location_parentId_idx" ON "Location"("parentId");
CREATE INDEX "Location_type_idx" ON "Location"("type");
CREATE INDEX "Location_name_idx" ON "Location"("name");
CREATE INDEX "ArticleIndustry_industryId_idx" ON "ArticleIndustry"("industryId");
CREATE INDEX "Article_scope_status_publishedAt_idx" ON "Article"("scope", "status", "publishedAt");
CREATE INDEX "Article_language_status_publishedAt_idx" ON "Article"("language", "status", "publishedAt");
CREATE INDEX "NewsStory_status_lastArticleAt_idx" ON "NewsStory"("status", "lastArticleAt");
CREATE INDEX "Notification_userId_createdAt_idx" ON "Notification"("userId", "createdAt");
CREATE INDEX "Source_locationId_idx" ON "Source"("locationId");

-- Foreign keys
ALTER TABLE "UserProfile" ADD CONSTRAINT "UserProfile_userId_fkey"
FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "UserProfile" ADD CONSTRAINT "UserProfile_industryId_fkey"
FOREIGN KEY ("industryId") REFERENCES "Industry"("id") ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE "UserProfile" ADD CONSTRAINT "UserProfile_currentLocationId_fkey"
FOREIGN KEY ("currentLocationId") REFERENCES "Location"("id") ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE "UserProfile" ADD CONSTRAINT "UserProfile_nativeLocationId_fkey"
FOREIGN KEY ("nativeLocationId") REFERENCES "Location"("id") ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE "UserInterest" ADD CONSTRAINT "UserInterest_categoryId_fkey"
FOREIGN KEY ("categoryId") REFERENCES "Category"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "UserInterest" ADD CONSTRAINT "UserInterest_userId_fkey"
FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "UserTag" ADD CONSTRAINT "UserTag_userId_fkey"
FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "UserTag" ADD CONSTRAINT "UserTag_tagId_fkey"
FOREIGN KEY ("tagId") REFERENCES "Tag"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "UserEmbedding" ADD CONSTRAINT "UserEmbedding_userId_fkey"
FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "HiddenArticle" ADD CONSTRAINT "HiddenArticle_userId_fkey"
FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "HiddenArticle" ADD CONSTRAINT "HiddenArticle_articleId_fkey"
FOREIGN KEY ("articleId") REFERENCES "Article"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "StoryFollow" ADD CONSTRAINT "StoryFollow_userId_fkey"
FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "StoryFollow" ADD CONSTRAINT "StoryFollow_storyId_fkey"
FOREIGN KEY ("storyId") REFERENCES "NewsStory"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "Location" ADD CONSTRAINT "Location_parentId_fkey"
FOREIGN KEY ("parentId") REFERENCES "Location"("id") ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE "Location" ADD CONSTRAINT "Location_tagId_fkey"
FOREIGN KEY ("tagId") REFERENCES "Tag"("id") ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE "ArticleIndustry" ADD CONSTRAINT "ArticleIndustry_articleId_fkey"
FOREIGN KEY ("articleId") REFERENCES "Article"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "ArticleIndustry" ADD CONSTRAINT "ArticleIndustry_industryId_fkey"
FOREIGN KEY ("industryId") REFERENCES "Industry"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "Notification" ADD CONSTRAINT "Notification_articleId_fkey"
FOREIGN KEY ("articleId") REFERENCES "Article"("id") ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE "Notification" ADD CONSTRAINT "Notification_storyId_fkey"
FOREIGN KEY ("storyId") REFERENCES "NewsStory"("id") ON DELETE CASCADE ON UPDATE CASCADE;
