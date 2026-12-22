-- TarabayMais database structure: every Prisma migration, in order.
-- A generated copy (commit c7e38b3). The source is 01_Source_Code/backend/prisma/migrations/.
-- Needs PostgreSQL with the pgvector extension available (CREATE EXTENSION vector).
-- Loading this by hand leaves no Prisma migration history: see README.md.

-- ==== 20260909152333_init ====

-- CreateEnum
CREATE TYPE "user_role" AS ENUM ('farmer', 'technician', 'officer');

-- CreateEnum
CREATE TYPE "crop_status" AS ENUM ('active', 'harvested', 'failed', 'cancelled');

-- CreateTable
CREATE TABLE "users" (
    "id" UUID NOT NULL,
    "first_name" VARCHAR(100) NOT NULL,
    "last_name" VARCHAR(100) NOT NULL,
    "phone" VARCHAR(30) NOT NULL,
    "password_hash" VARCHAR(255) NOT NULL,
    "role" "user_role" NOT NULL DEFAULT 'farmer',
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "farmer_profiles" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "rsbsa_number" VARCHAR(50),
    "preferred_language" VARCHAR(20) NOT NULL DEFAULT 'filipino',
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "farmer_profiles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "farms" (
    "id" UUID NOT NULL,
    "farmer_id" UUID NOT NULL,
    "name" VARCHAR(150) NOT NULL,
    "municipality" VARCHAR(100) NOT NULL,
    "barangay" VARCHAR(100) NOT NULL,
    "area_hectares" DECIMAL(10,2) NOT NULL,
    "latitude" DECIMAL(9,6),
    "longitude" DECIMAL(9,6),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "farms_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "crop_cycles" (
    "id" UUID NOT NULL,
    "farm_id" UUID NOT NULL,
    "crop_type" VARCHAR(50) NOT NULL DEFAULT 'corn',
    "variety" VARCHAR(100),
    "planting_date" DATE NOT NULL,
    "expected_harvest_date" DATE,
    "area_hectares" DECIMAL(10,2) NOT NULL,
    "status" "crop_status" NOT NULL DEFAULT 'active',
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "crop_cycles_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_phone_key" ON "users"("phone");

-- CreateIndex
CREATE UNIQUE INDEX "farmer_profiles_user_id_key" ON "farmer_profiles"("user_id");

-- AddForeignKey
ALTER TABLE "farmer_profiles" ADD CONSTRAINT "farmer_profiles_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "farms" ADD CONSTRAINT "farms_farmer_id_fkey" FOREIGN KEY ("farmer_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "crop_cycles" ADD CONSTRAINT "crop_cycles_farm_id_fkey" FOREIGN KEY ("farm_id") REFERENCES "farms"("id") ON DELETE CASCADE ON UPDATE CASCADE;


-- ==== 20260909154739_use_firebase_uid_as_primary_key ====

/*
  Warnings:

  - The primary key for the `users` table will be changed. If it partially fails, the table could be left without primary key constraint.
  - You are about to drop the column `password_hash` on the `users` table. All the data in the column will be lost.

*/
-- DropForeignKey
ALTER TABLE "farmer_profiles" DROP CONSTRAINT "farmer_profiles_user_id_fkey";

-- DropForeignKey
ALTER TABLE "farms" DROP CONSTRAINT "farms_farmer_id_fkey";

-- AlterTable
ALTER TABLE "farmer_profiles" ALTER COLUMN "user_id" SET DATA TYPE VARCHAR(128);

-- AlterTable
ALTER TABLE "farms" ALTER COLUMN "farmer_id" SET DATA TYPE VARCHAR(128);

-- AlterTable
ALTER TABLE "users" DROP CONSTRAINT "users_pkey",
DROP COLUMN "password_hash",
ALTER COLUMN "id" SET DATA TYPE VARCHAR(128),
ADD CONSTRAINT "users_pkey" PRIMARY KEY ("id");

-- AddForeignKey
ALTER TABLE "farmer_profiles" ADD CONSTRAINT "farmer_profiles_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "farms" ADD CONSTRAINT "farms_farmer_id_fkey" FOREIGN KEY ("farmer_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;


-- ==== 20260912070734_add_phase2_case_pipeline ====

/*
  Warnings:

  - The primary key for the `crop_cycles` table will be changed. If it partially fails, the table could be left without primary key constraint.
  - The primary key for the `farmer_profiles` table will be changed. If it partially fails, the table could be left without primary key constraint.
  - The primary key for the `farms` table will be changed. If it partially fails, the table could be left without primary key constraint.

*/
-- CreateEnum
CREATE TYPE "activity_type" AS ENUM ('preparation', 'planting', 'fertilizer', 'pest_control', 'irrigation', 'harvest', 'other');

-- CreateEnum
CREATE TYPE "severity_level" AS ENUM ('low', 'medium', 'high', 'critical');

-- CreateEnum
CREATE TYPE "case_status" AS ENUM ('submitted', 'under_review', 'inspected', 'resolved', 'rejected');

-- DropForeignKey
ALTER TABLE "crop_cycles" DROP CONSTRAINT "crop_cycles_farm_id_fkey";

-- AlterTable
ALTER TABLE "crop_cycles" DROP CONSTRAINT "crop_cycles_pkey",
ALTER COLUMN "id" SET DATA TYPE VARCHAR(64),
ALTER COLUMN "farm_id" SET DATA TYPE VARCHAR(64),
ADD CONSTRAINT "crop_cycles_pkey" PRIMARY KEY ("id");

-- AlterTable
ALTER TABLE "farmer_profiles" DROP CONSTRAINT "farmer_profiles_pkey",
ALTER COLUMN "id" SET DATA TYPE VARCHAR(64),
ADD CONSTRAINT "farmer_profiles_pkey" PRIMARY KEY ("id");

-- AlterTable
ALTER TABLE "farms" DROP CONSTRAINT "farms_pkey",
ALTER COLUMN "id" SET DATA TYPE VARCHAR(64),
ADD CONSTRAINT "farms_pkey" PRIMARY KEY ("id");

-- CreateTable
CREATE TABLE "crop_activities" (
    "id" VARCHAR(64) NOT NULL,
    "crop_cycle_id" VARCHAR(64) NOT NULL,
    "activity_type" "activity_type" NOT NULL,
    "description" TEXT NOT NULL,
    "cost_amount" DECIMAL(10,2),
    "performed_at" DATE NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "crop_activities_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "observations" (
    "id" VARCHAR(64) NOT NULL,
    "crop_cycle_id" VARCHAR(64) NOT NULL,
    "farmer_id" VARCHAR(128) NOT NULL,
    "title" VARCHAR(150) NOT NULL,
    "description" TEXT NOT NULL,
    "image_url" VARCHAR(500),
    "severity" "severity_level" NOT NULL DEFAULT 'low',
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "observations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "expert_requests" (
    "id" VARCHAR(64) NOT NULL,
    "observation_id" VARCHAR(64) NOT NULL,
    "assigned_technician_id" VARCHAR(128),
    "status" "case_status" NOT NULL DEFAULT 'submitted',
    "recommendation" TEXT,
    "resolved_at" TIMESTAMPTZ,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "expert_requests_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "disaster_reports" (
    "id" VARCHAR(64) NOT NULL,
    "farm_id" VARCHAR(64) NOT NULL,
    "disaster_type" VARCHAR(50) NOT NULL,
    "damage_percentage" DECIMAL(5,2) NOT NULL,
    "estimated_loss" DECIMAL(12,2),
    "status" "case_status" NOT NULL DEFAULT 'submitted',
    "verified_by_id" VARCHAR(128),
    "notes" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "disaster_reports_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "expert_requests_observation_id_key" ON "expert_requests"("observation_id");

-- AddForeignKey
ALTER TABLE "crop_cycles" ADD CONSTRAINT "crop_cycles_farm_id_fkey" FOREIGN KEY ("farm_id") REFERENCES "farms"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "crop_activities" ADD CONSTRAINT "crop_activities_crop_cycle_id_fkey" FOREIGN KEY ("crop_cycle_id") REFERENCES "crop_cycles"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "observations" ADD CONSTRAINT "observations_crop_cycle_id_fkey" FOREIGN KEY ("crop_cycle_id") REFERENCES "crop_cycles"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "observations" ADD CONSTRAINT "observations_farmer_id_fkey" FOREIGN KEY ("farmer_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "expert_requests" ADD CONSTRAINT "expert_requests_observation_id_fkey" FOREIGN KEY ("observation_id") REFERENCES "observations"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "expert_requests" ADD CONSTRAINT "expert_requests_assigned_technician_id_fkey" FOREIGN KEY ("assigned_technician_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "disaster_reports" ADD CONSTRAINT "disaster_reports_farm_id_fkey" FOREIGN KEY ("farm_id") REFERENCES "farms"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "disaster_reports" ADD CONSTRAINT "disaster_reports_verified_by_id_fkey" FOREIGN KEY ("verified_by_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;


-- ==== 20260913135112_add_ai_diagnosis_to_observations ====

-- AlterTable
ALTER TABLE "observations" ADD COLUMN     "ai_diagnosis" JSONB;


-- ==== 20260913154500_enable_pgvector_extension ====

-- Ensure the pgvector extension is available before any `vector` column is used.
-- Idempotent: safe to run even if the extension is already enabled.
-- NOTE: the database role must be allowed to create extensions. On Supabase,
-- pgvector is available and this succeeds; on a locked-down Postgres you may
-- need a superuser to run `CREATE EXTENSION vector;` once, out of band.
CREATE EXTENSION IF NOT EXISTS vector;


-- ==== 20260913154600_add_vector_table_for_rag ====

-- CreateTable
CREATE TABLE "knowledge_chunks" (
    "id" VARCHAR(64) NOT NULL,
    "title" VARCHAR(255) NOT NULL,
    "source" VARCHAR(255) NOT NULL,
    "category" VARCHAR(100) NOT NULL,
    "content" TEXT NOT NULL,
    "embedding" vector(768),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "knowledge_chunks_pkey" PRIMARY KEY ("id")
);


-- ==== 20261022000000_add_idempotency_key_to_observation ====

-- AlterTable
ALTER TABLE "observations" ADD COLUMN     "idempotency_key" VARCHAR(128) UNIQUE;


-- ==== 20261023142400_verify_indexes ====

-- AlterTable
ALTER TABLE "users" ADD COLUMN     "fcm_token" VARCHAR(255);


-- ==== 20261023220758_add_performance_indexes ====

-- Performance indexes for common query patterns
-- Generated from index audit (2026-10-23)

-- High priority: farmer-scoped farm list with ordering
CREATE INDEX IF NOT EXISTS idx_farms_farmer_id_created_at_desc ON "farms" ("farmer_id", "created_at" DESC);

-- High priority: crop cycles per farm ordered by planting date
CREATE INDEX IF NOT EXISTS idx_crop_cycles_farm_id_planting_date_desc ON "crop_cycles" ("farm_id", "planting_date" DESC);

-- High priority: activities per crop cycle ordered by performed date
CREATE INDEX IF NOT EXISTS idx_crop_activities_crop_cycle_id_performed_at_desc ON "crop_activities" ("crop_cycle_id", "performed_at" DESC);

-- High priority: observations per crop cycle ordered by created date
CREATE INDEX IF NOT EXISTS idx_observations_crop_cycle_id_created_at_desc ON "observations" ("crop_cycle_id", "created_at" DESC);

-- High priority: farmer-scoped observations (also used in expert_cases join)
CREATE INDEX IF NOT EXISTS idx_observations_farmer_id ON "observations" ("farmer_id");

-- Medium priority: active area aggregate on crop cycle creation
CREATE INDEX IF NOT EXISTS idx_crop_cycles_farm_id_status ON "crop_cycles" ("farm_id", "status");

-- Medium priority: expert requests listing (staff view)
CREATE INDEX IF NOT EXISTS idx_expert_requests_created_at_desc ON "expert_requests" ("created_at" DESC);

-- Medium priority: disaster reports listing + export range queries
CREATE INDEX IF NOT EXISTS idx_disaster_reports_created_at_desc ON "disaster_reports" ("created_at" DESC);

-- Medium priority: disaster reports join to farms (export aggregation)
CREATE INDEX IF NOT EXISTS idx_disaster_reports_farm_id ON "disaster_reports" ("farm_id");

-- Medium priority: vector similarity search for RAG (hnsw index)
-- Requires pgvector extension (enabled in migration 20260915000000)
CREATE INDEX IF NOT EXISTS idx_knowledge_chunks_embedding_hnsw ON "knowledge_chunks" USING hnsw ("embedding" vector_cosine_ops);

-- ==== 20261025000000_add_plant_scan_and_response_tracking ====

/*
  Add PlantScan model (every AI scan persisted), link Observations to scans via scan_id,
  and add first_response_at to ExpertRequest for response-time analytics.

  Warnings:
  - No data loss: all new columns/tables are additive and nullable.
  - Existing observations keep scan_id = NULL until re-linked.
*/

-- CreateEnum: scan_verdict
CREATE TYPE "scan_verdict" AS ENUM ('healthy', 'flagged');

-- CreateTable: plant_scans
CREATE TABLE "plant_scans" (
    "id" VARCHAR(64) NOT NULL,
    "crop_cycle_id" VARCHAR(64),
    "farmer_id" VARCHAR(128) NOT NULL,
    "raw_result" JSON NOT NULL,
    "diagnosis" VARCHAR(255),
    "confidence" DECIMAL(5,4),
    "severity" "severity_level",
    "verdict" "scan_verdict" NOT NULL DEFAULT 'flagged',
    "scan_id" VARCHAR(64),
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ NOT NULL,

    CONSTRAINT "plant_scans_pkey" PRIMARY KEY ("id")
);

-- CreateIndex: unique scan_id on plant_scans
CREATE UNIQUE INDEX "plant_scans_scan_id_key" ON "plant_scans"("scan_id");

-- CreateIndex: plant_scans created_at desc
CREATE INDEX "idx_plant_scans_created_at_desc" ON "plant_scans"("created_at" DESC);

-- CreateIndex: plant_scans farmer_id
CREATE INDEX "idx_plant_scans_farmer_id" ON "plant_scans"("farmer_id");

-- CreateIndex: plant_scans crop_cycle_id
CREATE INDEX "idx_plant_scans_crop_cycle_id" ON "plant_scans"("crop_cycle_id");

-- CreateIndex: plant_scans verdict + created_at desc
CREATE INDEX "idx_plant_scans_verdict_created_at_desc" ON "plant_scans"("verdict", "created_at" DESC);

-- AlterTable: add scan_id to observations (nullable, unique)
ALTER TABLE "observations" ADD COLUMN "scan_id" VARCHAR(64);

-- CreateIndex: unique scan_id on observations
CREATE UNIQUE INDEX "observations_scan_id_key" ON "observations"("scan_id");

-- CreateIndex: observations severity + created_at desc
CREATE INDEX "idx_observations_severity_created_at_desc" ON "observations"("severity", "created_at" DESC);

-- AlterTable: add first_response_at to expert_requests (nullable)
ALTER TABLE "expert_requests" ADD COLUMN "first_response_at" TIMESTAMPTZ;

-- CreateIndex: expert_requests first_response_at
CREATE INDEX "idx_expert_requests_first_response_at" ON "expert_requests"("first_response_at");

-- CreateIndex: expert_requests status + created_at desc
CREATE INDEX "idx_expert_requests_status_created_at_desc" ON "expert_requests"("status", "created_at" DESC);

-- AddForeignKey: observations.scan_id -> plant_scans.id
ALTER TABLE "observations" ADD CONSTRAINT "observations_scan_id_fkey" FOREIGN KEY ("scan_id") REFERENCES "plant_scans"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey: plant_scans.crop_cycle_id -> crop_cycles.id
ALTER TABLE "plant_scans" ADD CONSTRAINT "plant_scans_crop_cycle_id_fkey" FOREIGN KEY ("crop_cycle_id") REFERENCES "crop_cycles"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey: plant_scans.farmer_id -> users.id
ALTER TABLE "plant_scans" ADD CONSTRAINT "plant_scans_farmer_id_fkey" FOREIGN KEY ("farmer_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;


-- ==== 20261028000500_formalize_farm_names ====

UPDATE "farms"
SET "name" = INITCAP(BTRIM("name"))
WHERE "name" <> INITCAP(BTRIM("name"))
  AND ("name" = UPPER("name") OR "name" = LOWER("name"));


-- ==== 20261028163000_reconcile_fcm_token_column ====

ALTER TABLE "users"
ADD COLUMN IF NOT EXISTS "fcm_token" VARCHAR(255);


-- ==== 20261028170000_make_legacy_password_hash_nullable ====

DO $$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'users'
      AND column_name = 'password_hash'
  ) THEN
    ALTER TABLE "users" ALTER COLUMN "password_hash" DROP NOT NULL;
  END IF;
END $$;


-- ==== 20261116000000_add_user_activity_tracking ====

-- Track account activity so accounts idle for 6 months can be marked inactive.
ALTER TABLE "users" ADD COLUMN IF NOT EXISTS "is_active" BOOLEAN NOT NULL DEFAULT true;
ALTER TABLE "users" ADD COLUMN IF NOT EXISTS "last_active_at" TIMESTAMPTZ NOT NULL DEFAULT now();

-- Backfill: best evidence of past activity is the newest of the user's own
-- record update, observations and plant scans.
UPDATE "users" u
SET "last_active_at" = GREATEST(
  u."updated_at",
  COALESCE((SELECT MAX(o."created_at") FROM "observations" o WHERE o."farmer_id" = u."id"), u."created_at"),
  COALESCE((SELECT MAX(p."created_at") FROM "plant_scans" p WHERE p."farmer_id" = u."id"), u."created_at")
);

-- Mark accounts already idle for 6 months.
UPDATE "users"
SET "is_active" = false
WHERE "last_active_at" < now() - INTERVAL '6 months';

CREATE INDEX IF NOT EXISTS "idx_users_is_active_last_active_at"
  ON "users" ("is_active", "last_active_at");


-- ==== 20261125000000_audit_messages_notifications ====

-- Enums
CREATE TYPE "case_type" AS ENUM ('expert_request', 'disaster_report');
CREATE TYPE "scan_review_status" AS ENUM ('confirmed', 'corrected');

-- Users: staff jurisdiction + suspension
ALTER TABLE "users"
  ADD COLUMN "municipality" VARCHAR(100),
  ADD COLUMN "is_suspended" BOOLEAN NOT NULL DEFAULT false,
  ADD COLUMN "suspended_reason" VARCHAR(255);

-- Farmer profiles: RSBSA verification
ALTER TABLE "farmer_profiles"
  ADD COLUMN "rsbsa_verified" BOOLEAN NOT NULL DEFAULT false,
  ADD COLUMN "rsbsa_verified_at" TIMESTAMPTZ,
  ADD COLUMN "rsbsa_verified_by_id" VARCHAR(128);

-- Crop cycles: harvest yield and income
ALTER TABLE "crop_cycles"
  ADD COLUMN "harvested_at" DATE,
  ADD COLUMN "yield_kg" DECIMAL(12,2),
  ADD COLUMN "price_per_kg" DECIMAL(10,2);

-- Cases: rejection reason
ALTER TABLE "expert_requests" ADD COLUMN "rejection_reason" TEXT;
ALTER TABLE "disaster_reports" ADD COLUMN "rejection_reason" TEXT;

-- Plant scans: technician review of AI result
ALTER TABLE "plant_scans"
  ADD COLUMN "review_status" "scan_review_status",
  ADD COLUMN "corrected_diagnosis" VARCHAR(255),
  ADD COLUMN "review_note" TEXT,
  ADD COLUMN "reviewed_by_id" VARCHAR(128),
  ADD COLUMN "reviewed_at" TIMESTAMPTZ;
ALTER TABLE "plant_scans" ADD CONSTRAINT "plant_scans_reviewed_by_id_fkey"
  FOREIGN KEY ("reviewed_by_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- Case audit trail
CREATE TABLE "case_events" (
  "id" VARCHAR(64) NOT NULL,
  "case_type" "case_type" NOT NULL,
  "case_id" VARCHAR(64) NOT NULL,
  "actor_id" VARCHAR(128),
  "action" VARCHAR(50) NOT NULL,
  "from_status" "case_status",
  "to_status" "case_status",
  "note" TEXT,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "case_events_pkey" PRIMARY KEY ("id")
);
CREATE INDEX "idx_case_events_case" ON "case_events"("case_type", "case_id", "created_at");
ALTER TABLE "case_events" ADD CONSTRAINT "case_events_actor_id_fkey"
  FOREIGN KEY ("actor_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- Case conversation
CREATE TABLE "case_messages" (
  "id" VARCHAR(64) NOT NULL,
  "case_type" "case_type" NOT NULL,
  "case_id" VARCHAR(64) NOT NULL,
  "sender_id" VARCHAR(128) NOT NULL,
  "body" TEXT NOT NULL,
  "photo_urls" TEXT[] DEFAULT ARRAY[]::TEXT[],
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "case_messages_pkey" PRIMARY KEY ("id")
);
CREATE INDEX "idx_case_messages_case" ON "case_messages"("case_type", "case_id", "created_at");
ALTER TABLE "case_messages" ADD CONSTRAINT "case_messages_sender_id_fkey"
  FOREIGN KEY ("sender_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AI chat history
CREATE TABLE "chat_messages" (
  "id" VARCHAR(64) NOT NULL,
  "user_id" VARCHAR(128) NOT NULL,
  "crop_cycle_id" VARCHAR(64),
  "role" VARCHAR(16) NOT NULL,
  "content" TEXT NOT NULL,
  "sources" JSONB,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "chat_messages_pkey" PRIMARY KEY ("id")
);
CREATE INDEX "idx_chat_messages_user_cycle" ON "chat_messages"("user_id", "crop_cycle_id", "created_at");
CREATE INDEX "idx_chat_messages_user_role_created" ON "chat_messages"("user_id", "role", "created_at");
ALTER TABLE "chat_messages" ADD CONSTRAINT "chat_messages_user_id_fkey"
  FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- Notification inbox
CREATE TABLE "notifications" (
  "id" VARCHAR(64) NOT NULL,
  "user_id" VARCHAR(128) NOT NULL,
  "type" VARCHAR(50) NOT NULL,
  "title" VARCHAR(200) NOT NULL,
  "body" TEXT NOT NULL,
  "data" JSONB,
  "read_at" TIMESTAMPTZ,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "notifications_pkey" PRIMARY KEY ("id")
);
CREATE INDEX "idx_notifications_user_created" ON "notifications"("user_id", "created_at" DESC);
ALTER TABLE "notifications" ADD CONSTRAINT "notifications_user_id_fkey"
  FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- Announcements
CREATE TABLE "announcements" (
  "id" VARCHAR(64) NOT NULL,
  "author_id" VARCHAR(128) NOT NULL,
  "title" VARCHAR(200) NOT NULL,
  "body" TEXT NOT NULL,
  "municipality" VARCHAR(100),
  "barangay" VARCHAR(100),
  "send_sms" BOOLEAN NOT NULL DEFAULT false,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "announcements_pkey" PRIMARY KEY ("id")
);
CREATE INDEX "idx_announcements_created" ON "announcements"("created_at" DESC);
ALTER TABLE "announcements" ADD CONSTRAINT "announcements_author_id_fkey"
  FOREIGN KEY ("author_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;


-- ==== 20261202000000_add_knowledge_documents ====

-- Admin-uploaded source files for the RAG knowledge base.
-- Only adds things: existing knowledge_chunks rows, the "embedding" vector column
-- and its HNSW index are not touched. Runs after the pgvector extension
-- (20260913154500) and the knowledge_chunks table (20260913154600).

CREATE TYPE "knowledge_doc_status" AS ENUM ('pending', 'processing', 'review', 'active', 'failed');

CREATE TABLE "knowledge_documents" (
  "id" VARCHAR(64) NOT NULL,
  "title" VARCHAR(255) NOT NULL,
  "source_agency" VARCHAR(255) NOT NULL,
  "doc_type" VARCHAR(50) NOT NULL,
  "source_url" VARCHAR(500),
  "published_at" DATE,
  "file_url" VARCHAR(500) NOT NULL,
  "file_name" VARCHAR(255) NOT NULL,
  "mime_type" VARCHAR(100) NOT NULL,
  "file_size" INTEGER NOT NULL,
  "content_hash" VARCHAR(64) NOT NULL,
  "status" "knowledge_doc_status" NOT NULL DEFAULT 'pending',
  "stage" VARCHAR(20),
  "attempts" INTEGER NOT NULL DEFAULT 0,
  "error" TEXT,
  "uploaded_by" VARCHAR(128) NOT NULL,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updated_at" TIMESTAMPTZ NOT NULL,
  CONSTRAINT "knowledge_documents_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX "knowledge_documents_content_hash_key" ON "knowledge_documents"("content_hash");
CREATE INDEX "idx_knowledge_documents_status_created_at" ON "knowledge_documents"("status", "created_at");
ALTER TABLE "knowledge_documents" ADD CONSTRAINT "knowledge_documents_uploaded_by_fkey"
  FOREIGN KEY ("uploaded_by") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- Same protection as knowledge_chunks: no access through Supabase's public Data API.
-- The backend connects with a role that bypasses RLS.
ALTER TABLE "knowledge_documents" ENABLE ROW LEVEL SECURITY;

-- Link chunks to their document. Nullable, so existing rows stay valid.
ALTER TABLE "knowledge_chunks"
  ADD COLUMN "document_id" VARCHAR(64),
  ADD COLUMN "chunk_index" INTEGER,
  ADD COLUMN "section" TEXT,
  ADD COLUMN "metadata" JSONB;
CREATE UNIQUE INDEX "knowledge_chunks_document_id_chunk_index_key" ON "knowledge_chunks"("document_id", "chunk_index");
ALTER TABLE "knowledge_chunks" ADD CONSTRAINT "knowledge_chunks_document_id_fkey"
  FOREIGN KEY ("document_id") REFERENCES "knowledge_documents"("id") ON DELETE CASCADE ON UPDATE CASCADE;


-- ==== 20261202100000_enable_rls_on_remaining_tables ====

-- Block access through Supabase's public Data API, as on every other table.
-- No policies are needed: only the backend reads these tables, and its database
-- role is not limited by row-level security.
ALTER TABLE "announcements" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "case_events" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "case_messages" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "chat_messages" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "notifications" ENABLE ROW LEVEL SECURITY;


-- ==== 20261206000000_add_chat_answer_review ====

-- Technicians check Maisy's chat answers (Tama / May mali). Only adds nullable
-- columns, so existing messages are unchanged.
ALTER TABLE "chat_messages"
  ADD COLUMN "review_status" "scan_review_status",
  ADD COLUMN "review_note" TEXT,
  ADD COLUMN "reviewed_by_id" VARCHAR(128),
  ADD COLUMN "reviewed_at" TIMESTAMPTZ;
ALTER TABLE "chat_messages" ADD CONSTRAINT "chat_messages_reviewed_by_id_fkey"
  FOREIGN KEY ("reviewed_by_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;
CREATE INDEX "idx_chat_messages_role_review_created" ON "chat_messages"("role", "review_status", "created_at");


-- ==== 20261220000000_align_schema_with_prisma ====

-- B3: a database built only from the earlier migrations was missing things
-- that schema.prisma (and so the app) expects, so a fresh install could not
-- run: every signed-in request failed on users.password_hash.
--
-- The production database already has all of these (they were applied
-- outside the migrations; checked read-only on 2026-12-20), so every
-- statement only acts when its change is missing and does nothing there.
-- plant_scans.raw_result stays json, as in production (schema.prisma says
-- @db.Json).

-- Legacy column, still in schema.prisma. Migration 20260909154739 dropped it.
ALTER TABLE "users" ADD COLUMN IF NOT EXISTS "password_hash" VARCHAR(255);

-- Photos attached to a damage report.
ALTER TABLE "disaster_reports" ADD COLUMN IF NOT EXISTS "photo_urls" TEXT[] DEFAULT ARRAY[]::TEXT[];

-- The ACTION case status, in its schema.prisma position.
ALTER TYPE "case_status" ADD VALUE IF NOT EXISTS 'action' BEFORE 'resolved';

-- Declared in schema.prisma as @@index([scanId]).
CREATE INDEX IF NOT EXISTS "idx_observations_scan_id" ON "observations"("scan_id");


-- ==== 20261220120000_add_idempotency_key_to_activities_and_reports ====

-- B2: the offline queue sends a retry key with every action, but crop
-- activities and damage reports had nowhere to store it, so a resent sync
-- saved them twice (and a damage report alerted the technician twice).
-- Same column as observations.idempotency_key. Nullable, so existing rows and
-- older clients are unaffected; IF NOT EXISTS keeps it safe to re-run.

ALTER TABLE "crop_activities" ADD COLUMN IF NOT EXISTS "idempotency_key" VARCHAR(128);
CREATE UNIQUE INDEX IF NOT EXISTS "crop_activities_idempotency_key_key" ON "crop_activities"("idempotency_key");

ALTER TABLE "disaster_reports" ADD COLUMN IF NOT EXISTS "idempotency_key" VARCHAR(128);
CREATE UNIQUE INDEX IF NOT EXISTS "disaster_reports_idempotency_key_key" ON "disaster_reports"("idempotency_key");
