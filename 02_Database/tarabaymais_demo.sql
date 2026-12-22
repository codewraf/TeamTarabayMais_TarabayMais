--
-- PostgreSQL database dump
--

\restrict YSanvuyrgZ0PLZCkdjSjPjA2z7ztNT5hZR25nhke9G49zmy2xDB5ck3GuHzCKeG

-- Dumped from database version 17.12 (Debian 17.12-1.pgdg12+1)
-- Dumped by pg_dump version 17.12 (Debian 17.12-1.pgdg12+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: vector; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS vector WITH SCHEMA public;


--
-- Name: EXTENSION vector; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION vector IS 'vector data type and ivfflat and hnsw access methods';


--
-- Name: activity_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.activity_type AS ENUM (
    'preparation',
    'planting',
    'fertilizer',
    'pest_control',
    'irrigation',
    'harvest',
    'other'
);


--
-- Name: case_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.case_status AS ENUM (
    'submitted',
    'under_review',
    'inspected',
    'action',
    'resolved',
    'rejected'
);


--
-- Name: case_type; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.case_type AS ENUM (
    'expert_request',
    'disaster_report'
);


--
-- Name: crop_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.crop_status AS ENUM (
    'active',
    'harvested',
    'failed',
    'cancelled'
);


--
-- Name: knowledge_doc_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.knowledge_doc_status AS ENUM (
    'pending',
    'processing',
    'review',
    'active',
    'failed'
);


--
-- Name: scan_review_status; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.scan_review_status AS ENUM (
    'confirmed',
    'corrected'
);


--
-- Name: scan_verdict; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.scan_verdict AS ENUM (
    'healthy',
    'flagged'
);


--
-- Name: severity_level; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.severity_level AS ENUM (
    'low',
    'medium',
    'high',
    'critical'
);


--
-- Name: user_role; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.user_role AS ENUM (
    'farmer',
    'technician',
    'officer'
);


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: _prisma_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public._prisma_migrations (
    id character varying(36) NOT NULL,
    checksum character varying(64) NOT NULL,
    finished_at timestamp with time zone,
    migration_name character varying(255) NOT NULL,
    logs text,
    rolled_back_at timestamp with time zone,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    applied_steps_count integer DEFAULT 0 NOT NULL
);


--
-- Name: announcements; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.announcements (
    id character varying(64) NOT NULL,
    author_id character varying(128) NOT NULL,
    title character varying(200) NOT NULL,
    body text NOT NULL,
    municipality character varying(100),
    barangay character varying(100),
    send_sms boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: case_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.case_events (
    id character varying(64) NOT NULL,
    case_type public.case_type NOT NULL,
    case_id character varying(64) NOT NULL,
    actor_id character varying(128),
    action character varying(50) NOT NULL,
    from_status public.case_status,
    to_status public.case_status,
    note text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: case_messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.case_messages (
    id character varying(64) NOT NULL,
    case_type public.case_type NOT NULL,
    case_id character varying(64) NOT NULL,
    sender_id character varying(128) NOT NULL,
    body text NOT NULL,
    photo_urls text[] DEFAULT ARRAY[]::text[],
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: chat_messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.chat_messages (
    id character varying(64) NOT NULL,
    user_id character varying(128) NOT NULL,
    crop_cycle_id character varying(64),
    role character varying(16) NOT NULL,
    content text NOT NULL,
    sources jsonb,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    review_status public.scan_review_status,
    review_note text,
    reviewed_by_id character varying(128),
    reviewed_at timestamp with time zone
);


--
-- Name: crop_activities; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.crop_activities (
    id character varying(64) NOT NULL,
    crop_cycle_id character varying(64) NOT NULL,
    activity_type public.activity_type NOT NULL,
    description text NOT NULL,
    cost_amount numeric(10,2),
    performed_at date NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    idempotency_key character varying(128)
);


--
-- Name: crop_cycles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.crop_cycles (
    id character varying(64) NOT NULL,
    farm_id character varying(64) NOT NULL,
    crop_type character varying(50) DEFAULT 'corn'::character varying NOT NULL,
    variety character varying(100),
    planting_date date NOT NULL,
    expected_harvest_date date,
    area_hectares numeric(10,2) NOT NULL,
    status public.crop_status DEFAULT 'active'::public.crop_status NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    harvested_at date,
    yield_kg numeric(12,2),
    price_per_kg numeric(10,2)
);


--
-- Name: disaster_reports; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.disaster_reports (
    id character varying(64) NOT NULL,
    farm_id character varying(64) NOT NULL,
    disaster_type character varying(50) NOT NULL,
    damage_percentage numeric(5,2) NOT NULL,
    estimated_loss numeric(12,2),
    status public.case_status DEFAULT 'submitted'::public.case_status NOT NULL,
    verified_by_id character varying(128),
    notes text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    rejection_reason text,
    photo_urls text[] DEFAULT ARRAY[]::text[],
    idempotency_key character varying(128)
);


--
-- Name: expert_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.expert_requests (
    id character varying(64) NOT NULL,
    observation_id character varying(64) NOT NULL,
    assigned_technician_id character varying(128),
    status public.case_status DEFAULT 'submitted'::public.case_status NOT NULL,
    recommendation text,
    resolved_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    first_response_at timestamp with time zone,
    rejection_reason text
);


--
-- Name: farmer_profiles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.farmer_profiles (
    id character varying(64) NOT NULL,
    user_id character varying(128) NOT NULL,
    rsbsa_number character varying(50),
    preferred_language character varying(20) DEFAULT 'filipino'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    rsbsa_verified boolean DEFAULT false NOT NULL,
    rsbsa_verified_at timestamp with time zone,
    rsbsa_verified_by_id character varying(128)
);


--
-- Name: farms; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.farms (
    id character varying(64) NOT NULL,
    farmer_id character varying(128) NOT NULL,
    name character varying(150) NOT NULL,
    municipality character varying(100) NOT NULL,
    barangay character varying(100) NOT NULL,
    area_hectares numeric(10,2) NOT NULL,
    latitude numeric(9,6),
    longitude numeric(9,6),
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: knowledge_chunks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.knowledge_chunks (
    id character varying(64) NOT NULL,
    title character varying(255) NOT NULL,
    source character varying(255) NOT NULL,
    category character varying(100) NOT NULL,
    content text NOT NULL,
    embedding public.vector(768),
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    document_id character varying(64),
    chunk_index integer,
    section text,
    metadata jsonb
);


--
-- Name: knowledge_documents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.knowledge_documents (
    id character varying(64) NOT NULL,
    title character varying(255) NOT NULL,
    source_agency character varying(255) NOT NULL,
    doc_type character varying(50) NOT NULL,
    source_url character varying(500),
    published_at date,
    file_url character varying(500) NOT NULL,
    file_name character varying(255) NOT NULL,
    mime_type character varying(100) NOT NULL,
    file_size integer NOT NULL,
    content_hash character varying(64) NOT NULL,
    status public.knowledge_doc_status DEFAULT 'pending'::public.knowledge_doc_status NOT NULL,
    stage character varying(20),
    attempts integer DEFAULT 0 NOT NULL,
    error text,
    uploaded_by character varying(128) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: notifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notifications (
    id character varying(64) NOT NULL,
    user_id character varying(128) NOT NULL,
    type character varying(50) NOT NULL,
    title character varying(200) NOT NULL,
    body text NOT NULL,
    data jsonb,
    read_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: observations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.observations (
    id character varying(64) NOT NULL,
    crop_cycle_id character varying(64) NOT NULL,
    farmer_id character varying(128) NOT NULL,
    title character varying(150) NOT NULL,
    description text NOT NULL,
    image_url character varying(500),
    severity public.severity_level DEFAULT 'low'::public.severity_level NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ai_diagnosis jsonb,
    idempotency_key character varying(128),
    scan_id character varying(64)
);


--
-- Name: plant_scans; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plant_scans (
    id character varying(64) NOT NULL,
    crop_cycle_id character varying(64),
    farmer_id character varying(128) NOT NULL,
    raw_result json NOT NULL,
    diagnosis character varying(255),
    confidence numeric(5,4),
    severity public.severity_level,
    verdict public.scan_verdict DEFAULT 'flagged'::public.scan_verdict NOT NULL,
    scan_id character varying(64),
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    review_status public.scan_review_status,
    corrected_diagnosis character varying(255),
    review_note text,
    reviewed_by_id character varying(128),
    reviewed_at timestamp with time zone
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id character varying(128) NOT NULL,
    first_name character varying(100) NOT NULL,
    last_name character varying(100) NOT NULL,
    phone character varying(30) NOT NULL,
    role public.user_role DEFAULT 'farmer'::public.user_role NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    fcm_token character varying(255),
    is_active boolean DEFAULT true NOT NULL,
    last_active_at timestamp with time zone DEFAULT now() NOT NULL,
    municipality character varying(100),
    is_suspended boolean DEFAULT false NOT NULL,
    suspended_reason character varying(255),
    password_hash character varying(255)
);


--
-- Data for Name: _prisma_migrations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public._prisma_migrations (id, checksum, finished_at, migration_name, logs, rolled_back_at, started_at, applied_steps_count) FROM stdin;
c30e560a-ca0f-4430-88c6-a3ac275c6c28	f9c5b8eea93159fbb67039ac5c05800d7ae7bfb6a67cc0342d73aa9c40ce8a7d	2026-12-21 10:39:42.777254+00	20260909152333_init	\N	\N	2026-12-21 10:39:42.733552+00	1
ce6bd310-a46e-4abc-948e-e1498dfdeaa9	4fba1fd58aee754fb634b1ddbbd571badd2e1f58b99f0ff958740d371ff84f8d	2026-12-21 10:39:43.108959+00	20261116000000_add_user_activity_tracking	\N	\N	2026-12-21 10:39:43.097346+00	1
26253620-6a2b-4040-ae03-ea8b51cb8b29	0104446e574f39632843ad0780f43230579cebaf576354d76c44d402f0c6957d	2026-12-21 10:39:42.850114+00	20260909154739_use_firebase_uid_as_primary_key	\N	\N	2026-12-21 10:39:42.780026+00	1
c37b78b5-2c8c-4b72-9484-2b9f2bc1ed5a	0c76afeff13468a23fe17d6d8e62ae5003d061c7ee70d1be8c440707c9fa7453	2026-12-21 10:39:42.930534+00	20260912070734_add_phase2_case_pipeline	\N	\N	2026-12-21 10:39:42.852215+00	1
5a5caac5-988e-42bc-840b-922a292146b1	310a9426f5bf5ca107cf4565000698b1f3d4501df286fde19447c8467ae26a35	2026-12-21 10:39:42.940253+00	20260913135112_add_ai_diagnosis_to_observations	\N	\N	2026-12-21 10:39:42.933864+00	1
518d5ebd-064c-4992-9845-4592cd0558f3	f9456bcbad52c5114aaa0498f1800439b8f7790a868ad0717e591a9ad3a0b0cc	2026-12-21 10:39:43.176282+00	20261125000000_audit_messages_notifications	\N	\N	2026-12-21 10:39:43.110801+00	1
9a9df860-1bc4-4df4-a1c7-d67cd52a6e30	bd688fea961ad08f0817627e829990b74da3ac8f344acbb22a88314a43ee08bc	2026-12-21 10:39:42.977811+00	20260913154500_enable_pgvector_extension	\N	\N	2026-12-21 10:39:42.941831+00	1
bc12425f-90f2-4aea-8474-875372033bb4	1a04ddefef6006894b2f6dd9809a6690e5d76eb067f5681ac286b3ff8b8f8281	2026-12-21 10:39:42.989853+00	20260913154600_add_vector_table_for_rag	\N	\N	2026-12-21 10:39:42.981758+00	1
4cd46dcb-10f7-477c-aad9-6fd272588416	b6f17b7cee90b387bdd4c03cdb33b9932bab09d2088f96624b9c24151d8b6059	2026-12-21 10:39:42.998063+00	20261022000000_add_idempotency_key_to_observation	\N	\N	2026-12-21 10:39:42.991825+00	1
d2209ea3-e733-45da-80fe-377a9e6aab6e	b9a0fc41f380d7691f2a36e42fe19136d494b801df0ecb8c2c5e03774b6becf8	2026-12-21 10:39:43.207371+00	20261202000000_add_knowledge_documents	\N	\N	2026-12-21 10:39:43.178353+00	1
888ae5dd-8349-41f4-b475-35d7a6fc3ec2	2e9de69a297dfc4797855943c096e277ab86bdbefe96d45f808164a89428d201	2026-12-21 10:39:43.00624+00	20261023142400_verify_indexes	\N	\N	2026-12-21 10:39:42.99978+00	1
b7b803b2-0bc6-4bc0-a24d-1357c09c0773	cb745f73a5964b5aca75a7712c596a0550dac27d2a294377563b3d43da314c0f	2026-12-21 10:39:43.030684+00	20261023220758_add_performance_indexes	\N	\N	2026-12-21 10:39:43.007909+00	1
45338dc5-28b9-48fd-b471-c588ffe392a9	9111791a3f0e0b4a128cdaee63ef8a3d3242cc313a2fb67c65ed9c98e4693e94	2026-12-21 10:39:43.066479+00	20261025000000_add_plant_scan_and_response_tracking	\N	\N	2026-12-21 10:39:43.032485+00	1
4b19b521-3f61-4a78-8230-99b65525a244	94c1d1d428a4c5e956225c4e40221bd5573594f3dd038766d60f6d97886c35f9	2026-12-21 10:39:43.223905+00	20261202100000_enable_rls_on_remaining_tables	\N	\N	2026-12-21 10:39:43.210408+00	1
0050acae-24b2-4ed4-9390-dc95971837c3	f862216a87181470d94972ed505c2c8ecedfa7f69f88921d3ac4cc98a0f77805	2026-12-21 10:39:43.072876+00	20261028000500_formalize_farm_names	\N	\N	2026-12-21 10:39:43.067985+00	1
e01f5576-c2ad-49b6-bf3c-c07115e7a9e5	862433a5c1b302d945fd475b00b95f6a26e0f248cb274e4bd85f90be3133cead	2026-12-21 10:39:43.079892+00	20261028163000_reconcile_fcm_token_column	\N	\N	2026-12-21 10:39:43.075129+00	1
a965b3e3-9295-43ae-80aa-35314e78d9ff	94a0c72f153e10fe680693545cada517143a5a0a48e4f4dfc414895607e5cb43	2026-12-21 10:39:43.094647+00	20261028170000_make_legacy_password_hash_nullable	\N	\N	2026-12-21 10:39:43.081665+00	1
3d6525fd-ef97-47e8-a760-b102ce2e32f6	2b5969ffe08d964f77bc76b924c1b128daaa705e2075ed1e9c632248ec990a32	2026-12-21 10:39:43.237546+00	20261206000000_add_chat_answer_review	\N	\N	2026-12-21 10:39:43.225872+00	1
68508417-0027-4eb3-b464-1c49fc4393b6	678841c5dec42dd254650047a076cfa6d1d497437f78633de0d283ae9625f30a	2026-12-21 10:39:43.252022+00	20261220000000_align_schema_with_prisma	\N	\N	2026-12-21 10:39:43.240383+00	1
88f6a3e6-ca06-45dd-a6e7-ac540375a8a9	1e27111f2f311eb8f2df778592db06e1bdb78363271f643d7365e8224c1679bd	2026-12-21 10:39:43.265429+00	20261220120000_add_idempotency_key_to_activities_and_reports	\N	\N	2026-12-21 10:39:43.253867+00	1
\.


--
-- Data for Name: announcements; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.announcements (id, author_id, title, body, municipality, barangay, send_sms, created_at) FROM stdin;
demo-announcement-1	demo-technician	Pulong ng mga magsasaka ng mais	Pulong sa barangay hall sa Biyernes, 8:00 ng umaga.	Baggao	Agaman Norte	f	2026-12-12 01:00:00+00
demo-announcement-2	demo-officer	Paalala bago ang tag-ulan	Linisin ang mga kanal sa paligid ng bukid para hindi bumaha.	\N	\N	f	2026-12-01 01:00:00+00
\.


--
-- Data for Name: case_events; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.case_events (id, case_type, case_id, actor_id, action, from_status, to_status, note, created_at) FROM stdin;
demo-event-001	expert_request	demo-case-pedro-1	demo-farmer	CREATED	\N	submitted	\N	2026-12-17 03:00:00+00
demo-event-002	expert_request	demo-case-pedro-1	demo-technician	ASSIGNED	\N	\N	\N	2026-12-18 05:00:00+00
demo-event-003	expert_request	demo-case-pedro-1	demo-technician	STATUS_CHANGED	submitted	under_review	\N	2026-12-18 05:00:00+00
demo-event-004	expert_request	demo-case-carlos-1	demo-farmer-carlos	CREATED	\N	submitted	\N	2026-12-18 03:00:00+00
demo-event-005	expert_request	demo-case-ana-1	demo-farmer-ana	CREATED	\N	submitted	\N	2026-12-19 03:00:00+00
demo-event-006	expert_request	demo-case-roberto-1	demo-farmer-roberto	CREATED	\N	submitted	\N	2026-12-06 03:00:00+00
demo-event-007	expert_request	demo-case-roberto-1	demo-technician	ASSIGNED	\N	\N	\N	2026-12-07 05:00:00+00
demo-event-008	expert_request	demo-case-roberto-1	demo-technician	STATUS_CHANGED	submitted	under_review	\N	2026-12-07 05:00:00+00
demo-event-009	expert_request	demo-case-roberto-1	demo-technician	STATUS_CHANGED	under_review	resolved	\N	2026-12-09 07:00:00+00
demo-event-010	expert_request	demo-case-roberto-1	demo-technician	RECOMMENDATION	\N	\N	Nabisita ang bukid. Alisin at ilayo ang mga tuyong dahon sa ibaba, at iwasang magbasa ng dahon kapag nagdidilig. Babalikan sa susunod na linggo.	2026-12-09 08:00:00+00
demo-event-011	expert_request	demo-case-josefina-1	demo-farmer-josefina	CREATED	\N	submitted	\N	2026-12-12 03:00:00+00
demo-event-012	expert_request	demo-case-josefina-1	demo-technician	ASSIGNED	\N	\N	\N	2026-12-13 05:00:00+00
demo-event-013	expert_request	demo-case-josefina-1	demo-technician	STATUS_CHANGED	submitted	under_review	\N	2026-12-13 05:00:00+00
demo-event-014	expert_request	demo-case-josefina-1	demo-technician	STATUS_CHANGED	under_review	inspected	\N	2026-12-14 07:00:00+00
demo-event-015	expert_request	demo-case-danilo-1	demo-farmer-danilo	CREATED	\N	submitted	\N	2026-12-11 03:00:00+00
demo-event-016	expert_request	demo-case-danilo-1	demo-technician-alcala	ASSIGNED	\N	\N	\N	2026-12-12 05:00:00+00
demo-event-017	expert_request	demo-case-danilo-1	demo-technician-alcala	STATUS_CHANGED	submitted	under_review	\N	2026-12-12 05:00:00+00
demo-event-018	expert_request	demo-case-danilo-1	demo-technician-alcala	STATUS_CHANGED	under_review	action	\N	2026-12-13 07:00:00+00
demo-event-019	expert_request	demo-case-danilo-1	demo-technician-alcala	RECOMMENDATION	\N	\N	Isasama ang bukid sa pagbisita ng MAO sa Abbeg ngayong linggo.	2026-12-13 08:00:00+00
demo-event-020	expert_request	demo-case-marites-1	demo-farmer-marites	CREATED	\N	submitted	\N	2026-11-26 03:00:00+00
demo-event-021	expert_request	demo-case-marites-1	demo-technician-alcala	ASSIGNED	\N	\N	\N	2026-11-27 05:00:00+00
demo-event-022	expert_request	demo-case-marites-1	demo-technician-alcala	REJECTED	submitted	rejected	Malabo ang litrato. Pakikuhanan muli nang malapitan, sa liwanag ng araw.	2026-11-27 05:00:00+00
demo-event-023	expert_request	demo-case-ernesto-1	demo-farmer-ernesto	CREATED	\N	submitted	\N	2026-12-16 03:00:00+00
demo-event-024	disaster_report	demo-report-pedro-1	demo-farmer	CREATED	\N	submitted	\N	2026-12-15 04:00:00+00
demo-event-025	disaster_report	demo-report-pedro-1	demo-technician	STATUS_CHANGED	submitted	under_review	\N	2026-12-16 06:00:00+00
demo-event-026	disaster_report	demo-report-roberto-1	demo-farmer-roberto	CREATED	\N	submitted	\N	2026-11-23 04:00:00+00
demo-event-027	disaster_report	demo-report-roberto-1	demo-technician	STATUS_CHANGED	submitted	under_review	\N	2026-11-24 06:00:00+00
demo-event-028	disaster_report	demo-report-roberto-1	demo-technician	STATUS_CHANGED	under_review	resolved	\N	2026-11-27 06:00:00+00
demo-event-029	disaster_report	demo-report-marites-1	demo-farmer-marites	CREATED	\N	submitted	\N	2026-12-17 04:00:00+00
demo-event-030	disaster_report	demo-report-ernesto-1	demo-farmer-ernesto	CREATED	\N	submitted	\N	2026-12-08 04:00:00+00
demo-event-031	disaster_report	demo-report-ernesto-1	demo-technician-alcala	STATUS_CHANGED	submitted	inspected	\N	2026-12-09 06:00:00+00
\.


--
-- Data for Name: case_messages; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.case_messages (id, case_type, case_id, sender_id, body, photo_urls, created_at) FROM stdin;
demo-message-1	expert_request	demo-case-pedro-1	demo-technician	Magandang araw po, Mang Pedro. Nakita ko ang litrato. Ilang hanay po ang may ganitong butas?	{}	2026-12-18 05:00:00+00
demo-message-2	expert_request	demo-case-pedro-1	demo-farmer	Mga lima hanggang anim na hanay po, sa bandang hilaga ng bukid.	{}	2026-12-18 07:00:00+00
demo-message-3	expert_request	demo-case-pedro-1	demo-technician	Sige po, dadaan ako sa Huwebes para tingnan. Huwag po munang mag-spray hangga't hindi natin nasusuri.	{}	2026-12-19 01:00:00+00
demo-message-4	disaster_report	demo-report-pedro-1	demo-technician	Natanggap po ang ulat. Isasama ko ito sa pagbisita ko sa Agaman Norte.	{}	2026-12-16 06:00:00+00
\.


--
-- Data for Name: chat_messages; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.chat_messages (id, user_id, crop_cycle_id, role, content, sources, created_at, review_status, review_note, reviewed_by_id, reviewed_at) FROM stdin;
demo-chat-1	demo-farmer	demo-cycle-pedro-1	user	Kailan po ba dapat maglagay ng ikalawang abono?	\N	2026-12-05 02:00:00+00	\N	\N	\N	\N
demo-chat-2	demo-farmer	demo-cycle-pedro-1	assistant	Karaniwang inilalagay ang ikalawang abono bago mamulaklak ang mais. Ang eksaktong araw at dami ay depende sa lupa at binhi ninyo, kaya mainam na itanong ito sa inyong technician.	{"items": [], "grounding": "NONE"}	2026-12-05 02:00:01+00	confirmed	\N	demo-technician	2026-12-06 03:00:00+00
demo-chat-3	demo-farmer	demo-cycle-pedro-1	user	May butas po ang mga dahon ng mais ko. Ano po ang dapat kong gawin?	\N	2026-12-17 04:00:02+00	\N	\N	\N	\N
demo-chat-4	demo-farmer	demo-cycle-pedro-1	assistant	Kuhanan po ng malinaw na litrato ang dahon gamit ang scanner, at tingnan kung may uod sa gitna ng halaman. Kung marami ang apektado, ipasuri sa technician bago gumamit ng anumang gamot.	{"items": [], "grounding": "NONE"}	2026-12-17 04:00:03+00	\N	\N	\N	\N
\.


--
-- Data for Name: crop_activities; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.crop_activities (id, crop_cycle_id, activity_type, description, cost_amount, performed_at, created_at, idempotency_key) FROM stdin;
demo-cycle-pedro-1-activity-1	demo-cycle-pedro-1	preparation	Pag-aararo at pagsusuyod ng bukid	5250.00	2026-10-27	2026-10-27 09:00:00+00	\N
demo-cycle-pedro-1-activity-2	demo-cycle-pedro-1	planting	Pagtatanim ng binhi (IPB Var 6)	7200.00	2026-11-03	2026-11-03 09:00:00+00	\N
demo-cycle-pedro-1-activity-3	demo-cycle-pedro-1	fertilizer	Unang paglalagay ng abono	3900.00	2026-11-17	2026-11-17 09:00:00+00	\N
demo-cycle-pedro-1-activity-4	demo-cycle-pedro-1	other	Pagbubunot ng damo	1200.00	2026-11-24	2026-11-24 09:00:00+00	\N
demo-cycle-pedro-1-activity-5	demo-cycle-pedro-1	irrigation	Pagpapatubig	1800.00	2026-12-01	2026-12-01 09:00:00+00	\N
demo-cycle-pedro-1-activity-6	demo-cycle-pedro-1	fertilizer	Ikalawang paglalagay ng abono	3900.00	2026-12-08	2026-12-08 09:00:00+00	\N
demo-cycle-pedro-1-activity-7	demo-cycle-pedro-1	pest_control	Pagsugpo sa peste ayon sa payo ng technician	2250.00	2026-12-18	2026-12-18 09:00:00+00	\N
demo-cycle-pedro-2-activity-1	demo-cycle-pedro-2	preparation	Pag-aararo at pagsusuyod ng bukid	2625.00	2026-11-24	2026-11-24 09:00:00+00	\N
demo-cycle-pedro-2-activity-2	demo-cycle-pedro-2	planting	Pagtatanim ng binhi (Puting mais (katutubo))	3600.00	2026-12-01	2026-12-01 09:00:00+00	\N
demo-cycle-pedro-2-activity-3	demo-cycle-pedro-2	fertilizer	Unang paglalagay ng abono	1950.00	2026-12-15	2026-12-15 09:00:00+00	\N
demo-cycle-josefina-activity-1	demo-cycle-josefina	preparation	Pag-aararo at pagsusuyod ng bukid	7000.00	2026-09-30	2026-09-30 09:00:00+00	\N
demo-cycle-josefina-activity-2	demo-cycle-josefina	planting	Pagtatanim ng binhi (IPB Var 6)	9600.00	2026-10-07	2026-10-07 09:00:00+00	\N
demo-cycle-josefina-activity-3	demo-cycle-josefina	fertilizer	Unang paglalagay ng abono	5200.00	2026-10-21	2026-10-21 09:00:00+00	\N
demo-cycle-josefina-activity-4	demo-cycle-josefina	other	Pagbubunot ng damo	1600.00	2026-10-28	2026-10-28 09:00:00+00	\N
demo-cycle-josefina-activity-5	demo-cycle-josefina	irrigation	Pagpapatubig	2400.00	2026-11-04	2026-11-04 09:00:00+00	\N
demo-cycle-josefina-activity-6	demo-cycle-josefina	fertilizer	Ikalawang paglalagay ng abono	5200.00	2026-11-11	2026-11-11 09:00:00+00	\N
demo-cycle-josefina-activity-7	demo-cycle-josefina	pest_control	Pagsugpo sa peste ayon sa payo ng technician	3000.00	2026-11-21	2026-11-21 09:00:00+00	\N
demo-cycle-josefina-activity-8	demo-cycle-josefina	irrigation	Pagpapatubig bago mamulaklak	2400.00	2026-12-16	2026-12-16 09:00:00+00	\N
demo-cycle-carlos-activity-1	demo-cycle-carlos	preparation	Pag-aararo at pagsusuyod ng bukid	4375.00	2026-09-10	2026-09-10 09:00:00+00	\N
demo-cycle-carlos-activity-2	demo-cycle-carlos	planting	Pagtatanim ng binhi (Dilaw na hybrid)	6000.00	2026-09-17	2026-09-17 09:00:00+00	\N
demo-cycle-carlos-activity-3	demo-cycle-carlos	fertilizer	Unang paglalagay ng abono	3250.00	2026-10-01	2026-10-01 09:00:00+00	\N
demo-cycle-carlos-activity-4	demo-cycle-carlos	other	Pagbubunot ng damo	1000.00	2026-10-08	2026-10-08 09:00:00+00	\N
demo-cycle-carlos-activity-5	demo-cycle-carlos	irrigation	Pagpapatubig	1500.00	2026-10-15	2026-10-15 09:00:00+00	\N
demo-cycle-carlos-activity-6	demo-cycle-carlos	fertilizer	Ikalawang paglalagay ng abono	3250.00	2026-10-22	2026-10-22 09:00:00+00	\N
demo-cycle-carlos-activity-7	demo-cycle-carlos	pest_control	Pagsugpo sa peste ayon sa payo ng technician	1875.00	2026-11-01	2026-11-01 09:00:00+00	\N
demo-cycle-carlos-activity-8	demo-cycle-carlos	irrigation	Pagpapatubig bago mamulaklak	1500.00	2026-11-26	2026-11-26 09:00:00+00	\N
demo-cycle-ana-activity-1	demo-cycle-ana	preparation	Pag-aararo at pagsusuyod ng bukid	3500.00	2026-11-09	2026-11-09 09:00:00+00	\N
demo-cycle-ana-activity-2	demo-cycle-ana	planting	Pagtatanim ng binhi (Dilaw na hybrid)	4800.00	2026-11-16	2026-11-16 09:00:00+00	\N
demo-cycle-ana-activity-3	demo-cycle-ana	fertilizer	Unang paglalagay ng abono	2600.00	2026-11-30	2026-11-30 09:00:00+00	\N
demo-cycle-ana-activity-4	demo-cycle-ana	other	Pagbubunot ng damo	800.00	2026-12-07	2026-12-07 09:00:00+00	\N
demo-cycle-ana-activity-5	demo-cycle-ana	irrigation	Pagpapatubig	1200.00	2026-12-14	2026-12-14 09:00:00+00	\N
demo-cycle-ana-activity-6	demo-cycle-ana	fertilizer	Ikalawang paglalagay ng abono	2600.00	2026-12-21	2026-12-21 09:00:00+00	\N
demo-cycle-roberto-activity-1	demo-cycle-roberto	preparation	Pag-aararo at pagsusuyod ng bukid	10500.00	2026-08-26	2026-08-26 09:00:00+00	\N
demo-cycle-roberto-activity-2	demo-cycle-roberto	planting	Pagtatanim ng binhi (IPB Var 6)	14400.00	2026-09-02	2026-09-02 09:00:00+00	\N
demo-cycle-roberto-activity-3	demo-cycle-roberto	fertilizer	Unang paglalagay ng abono	7800.00	2026-09-16	2026-09-16 09:00:00+00	\N
demo-cycle-roberto-activity-4	demo-cycle-roberto	other	Pagbubunot ng damo	2400.00	2026-09-23	2026-09-23 09:00:00+00	\N
demo-cycle-roberto-activity-5	demo-cycle-roberto	irrigation	Pagpapatubig	3600.00	2026-09-30	2026-09-30 09:00:00+00	\N
demo-cycle-roberto-activity-6	demo-cycle-roberto	fertilizer	Ikalawang paglalagay ng abono	7800.00	2026-10-07	2026-10-07 09:00:00+00	\N
demo-cycle-roberto-activity-7	demo-cycle-roberto	pest_control	Pagsugpo sa peste ayon sa payo ng technician	4500.00	2026-10-17	2026-10-17 09:00:00+00	\N
demo-cycle-roberto-activity-8	demo-cycle-roberto	irrigation	Pagpapatubig bago mamulaklak	3600.00	2026-11-11	2026-11-11 09:00:00+00	\N
demo-cycle-lorna-activity-1	demo-cycle-lorna	preparation	Pag-aararo at pagsusuyod ng bukid	2800.00	2026-12-06	2026-12-06 09:00:00+00	\N
demo-cycle-lorna-activity-2	demo-cycle-lorna	planting	Pagtatanim ng binhi (Puting mais (katutubo))	3840.00	2026-12-13	2026-12-13 09:00:00+00	\N
demo-cycle-danilo-activity-1	demo-cycle-danilo	preparation	Pag-aararo at pagsusuyod ng bukid	8750.00	2026-10-15	2026-10-15 09:00:00+00	\N
demo-cycle-danilo-activity-2	demo-cycle-danilo	planting	Pagtatanim ng binhi (Dilaw na hybrid)	12000.00	2026-10-22	2026-10-22 09:00:00+00	\N
demo-cycle-danilo-activity-3	demo-cycle-danilo	fertilizer	Unang paglalagay ng abono	6500.00	2026-11-05	2026-11-05 09:00:00+00	\N
demo-cycle-danilo-activity-4	demo-cycle-danilo	other	Pagbubunot ng damo	2000.00	2026-11-12	2026-11-12 09:00:00+00	\N
demo-cycle-danilo-activity-5	demo-cycle-danilo	irrigation	Pagpapatubig	3000.00	2026-11-19	2026-11-19 09:00:00+00	\N
demo-cycle-danilo-activity-6	demo-cycle-danilo	fertilizer	Ikalawang paglalagay ng abono	6500.00	2026-11-26	2026-11-26 09:00:00+00	\N
demo-cycle-danilo-activity-7	demo-cycle-danilo	pest_control	Pagsugpo sa peste ayon sa payo ng technician	3750.00	2026-12-06	2026-12-06 09:00:00+00	\N
demo-cycle-marites-activity-1	demo-cycle-marites	preparation	Pag-aararo at pagsusuyod ng bukid	4200.00	2026-09-17	2026-09-17 09:00:00+00	\N
demo-cycle-marites-activity-2	demo-cycle-marites	planting	Pagtatanim ng binhi (IPB Var 6)	5760.00	2026-09-24	2026-09-24 09:00:00+00	\N
demo-cycle-marites-activity-3	demo-cycle-marites	fertilizer	Unang paglalagay ng abono	3120.00	2026-10-08	2026-10-08 09:00:00+00	\N
demo-cycle-marites-activity-4	demo-cycle-marites	other	Pagbubunot ng damo	960.00	2026-10-15	2026-10-15 09:00:00+00	\N
demo-cycle-marites-activity-5	demo-cycle-marites	irrigation	Pagpapatubig	1440.00	2026-10-22	2026-10-22 09:00:00+00	\N
demo-cycle-marites-activity-6	demo-cycle-marites	fertilizer	Ikalawang paglalagay ng abono	3120.00	2026-10-29	2026-10-29 09:00:00+00	\N
demo-cycle-marites-activity-7	demo-cycle-marites	pest_control	Pagsugpo sa peste ayon sa payo ng technician	1800.00	2026-11-08	2026-11-08 09:00:00+00	\N
demo-cycle-marites-activity-8	demo-cycle-marites	irrigation	Pagpapatubig bago mamulaklak	1440.00	2026-12-03	2026-12-03 09:00:00+00	\N
demo-cycle-ernesto-activity-1	demo-cycle-ernesto	preparation	Pag-aararo at pagsusuyod ng bukid	6300.00	2026-10-23	2026-10-23 09:00:00+00	\N
demo-cycle-ernesto-activity-2	demo-cycle-ernesto	planting	Pagtatanim ng binhi (Dilaw na hybrid)	8640.00	2026-10-30	2026-10-30 09:00:00+00	\N
demo-cycle-ernesto-activity-3	demo-cycle-ernesto	fertilizer	Unang paglalagay ng abono	4680.00	2026-11-13	2026-11-13 09:00:00+00	\N
demo-cycle-ernesto-activity-4	demo-cycle-ernesto	other	Pagbubunot ng damo	1440.00	2026-11-20	2026-11-20 09:00:00+00	\N
demo-cycle-ernesto-activity-5	demo-cycle-ernesto	irrigation	Pagpapatubig	2160.00	2026-11-27	2026-11-27 09:00:00+00	\N
demo-cycle-ernesto-activity-6	demo-cycle-ernesto	fertilizer	Ikalawang paglalagay ng abono	4680.00	2026-12-04	2026-12-04 09:00:00+00	\N
demo-cycle-ernesto-activity-7	demo-cycle-ernesto	pest_control	Pagsugpo sa peste ayon sa payo ng technician	2700.00	2026-12-14	2026-12-14 09:00:00+00	\N
demo-cycle-gloria-activity-1	demo-cycle-gloria	preparation	Pag-aararo at pagsusuyod ng bukid	3150.00	2026-11-26	2026-11-26 09:00:00+00	\N
demo-cycle-gloria-activity-2	demo-cycle-gloria	planting	Pagtatanim ng binhi (Puting mais (katutubo))	4320.00	2026-12-03	2026-12-03 09:00:00+00	\N
demo-cycle-gloria-activity-3	demo-cycle-gloria	fertilizer	Unang paglalagay ng abono	2340.00	2026-12-17	2026-12-17 09:00:00+00	\N
demo-cycle-pedro-1-last-season-activity-1	demo-cycle-pedro-1-last-season	preparation	Pag-aararo at pagsusuyod ng bukid	5250.00	2026-04-18	2026-04-18 09:00:00+00	\N
demo-cycle-pedro-1-last-season-activity-2	demo-cycle-pedro-1-last-season	planting	Pagtatanim ng binhi	7200.00	2026-04-25	2026-04-25 09:00:00+00	\N
demo-cycle-pedro-1-last-season-activity-3	demo-cycle-pedro-1-last-season	fertilizer	Unang paglalagay ng abono	3900.00	2026-05-09	2026-05-09 09:00:00+00	\N
demo-cycle-pedro-1-last-season-activity-4	demo-cycle-pedro-1-last-season	other	Pagbubunot ng damo	1200.00	2026-05-16	2026-05-16 09:00:00+00	\N
demo-cycle-pedro-1-last-season-activity-5	demo-cycle-pedro-1-last-season	irrigation	Pagpapatubig	1800.00	2026-05-23	2026-05-23 09:00:00+00	\N
demo-cycle-pedro-1-last-season-activity-6	demo-cycle-pedro-1-last-season	fertilizer	Ikalawang paglalagay ng abono	3900.00	2026-05-30	2026-05-30 09:00:00+00	\N
demo-cycle-pedro-1-last-season-activity-7	demo-cycle-pedro-1-last-season	pest_control	Pagsugpo sa peste ayon sa payo ng technician	2250.00	2026-06-09	2026-06-09 09:00:00+00	\N
demo-cycle-pedro-1-last-season-activity-8	demo-cycle-pedro-1-last-season	irrigation	Pagpapatubig bago mamulaklak	1800.00	2026-07-04	2026-07-04 09:00:00+00	\N
demo-cycle-pedro-1-last-season-activity-9	demo-cycle-pedro-1-last-season	harvest	Pag-aani	9000.00	2026-08-15	2026-08-15 09:00:00+00	\N
\.


--
-- Data for Name: crop_cycles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.crop_cycles (id, farm_id, crop_type, variety, planting_date, expected_harvest_date, area_hectares, status, created_at, updated_at, harvested_at, yield_kg, price_per_kg) FROM stdin;
demo-cycle-pedro-1	demo-farm-pedro-1	corn	IPB Var 6	2026-11-03	2027-02-21	1.50	active	2026-11-02 01:00:00+00	2026-12-21 10:39:44.52+00	\N	\N	\N
demo-cycle-pedro-2	demo-farm-pedro-2	corn	Puting mais (katutubo)	2026-12-01	2027-03-21	0.75	active	2026-11-30 01:00:00+00	2026-12-21 10:39:44.52+00	\N	\N	\N
demo-cycle-josefina	demo-farm-josefina	corn	IPB Var 6	2026-10-07	2027-01-25	2.00	active	2026-10-06 01:00:00+00	2026-12-21 10:39:44.52+00	\N	\N	\N
demo-cycle-carlos	demo-farm-carlos	corn	Dilaw na hybrid	2026-09-17	2027-01-05	1.25	active	2026-09-16 01:00:00+00	2026-12-21 10:39:44.52+00	\N	\N	\N
demo-cycle-ana	demo-farm-ana	corn	Dilaw na hybrid	2026-11-16	2027-03-06	1.00	active	2026-11-15 01:00:00+00	2026-12-21 10:39:44.52+00	\N	\N	\N
demo-cycle-roberto	demo-farm-roberto	corn	IPB Var 6	2026-09-02	2026-12-21	3.00	active	2026-09-01 01:00:00+00	2026-12-21 10:39:44.52+00	\N	\N	\N
demo-cycle-lorna	demo-farm-lorna	corn	Puting mais (katutubo)	2026-12-13	2027-04-02	0.80	active	2026-12-12 01:00:00+00	2026-12-21 10:39:44.52+00	\N	\N	\N
demo-cycle-danilo	demo-farm-danilo	corn	Dilaw na hybrid	2026-10-22	2027-02-09	2.50	active	2026-10-21 01:00:00+00	2026-12-21 10:39:44.52+00	\N	\N	\N
demo-cycle-marites	demo-farm-marites	corn	IPB Var 6	2026-09-24	2027-01-12	1.20	active	2026-09-23 01:00:00+00	2026-12-21 10:39:44.52+00	\N	\N	\N
demo-cycle-ernesto	demo-farm-ernesto	corn	Dilaw na hybrid	2026-10-30	2027-02-17	1.80	active	2026-10-29 01:00:00+00	2026-12-21 10:39:44.52+00	\N	\N	\N
demo-cycle-gloria	demo-farm-gloria	corn	Puting mais (katutubo)	2026-12-03	2027-03-23	0.90	active	2026-12-02 01:00:00+00	2026-12-21 10:39:44.52+00	\N	\N	\N
demo-cycle-pedro-1-last-season	demo-farm-pedro-1	corn	IPB Var 6	2026-04-25	2026-08-13	1.50	harvested	2026-04-24 01:00:00+00	2026-12-21 10:39:44.52+00	2026-08-15	4200.00	14.50
\.


--
-- Data for Name: disaster_reports; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.disaster_reports (id, farm_id, disaster_type, damage_percentage, estimated_loss, status, verified_by_id, notes, created_at, updated_at, rejection_reason, photo_urls, idempotency_key) FROM stdin;
demo-report-pedro-1	demo-farm-pedro-1	TYPHOON	30.00	18000.00	under_review	demo-technician	Natumba ang mga halaman sa silangang bahagi pagkatapos ng malakas na hangin.	2026-12-15 04:00:00+00	2026-12-16 06:00:00+00	\N	{}	\N
demo-report-roberto-1	demo-farm-roberto	FLOOD	45.00	52000.00	resolved	demo-technician	Lumubog ang mababang bahagi ng bukid nang dalawang araw.	2026-11-23 04:00:00+00	2026-11-24 06:00:00+00	\N	{}	\N
demo-report-marites-1	demo-farm-marites	DROUGHT	20.00	9000.00	submitted	\N	Tatlong linggong walang ulan; natutuyo ang mga dahon.	2026-12-17 04:00:00+00	2026-12-18 06:00:00+00	\N	{}	\N
demo-report-ernesto-1	demo-farm-ernesto	PEST_OUTBREAK	15.00	7500.00	inspected	demo-technician-alcala	Maraming uod sa halos lahat ng hanay.	2026-12-08 04:00:00+00	2026-12-09 06:00:00+00	\N	{}	\N
\.


--
-- Data for Name: expert_requests; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.expert_requests (id, observation_id, assigned_technician_id, status, recommendation, resolved_at, created_at, updated_at, first_response_at, rejection_reason) FROM stdin;
demo-case-pedro-1	demo-obs-pedro-1	demo-technician	under_review	\N	\N	2026-12-17 03:00:00+00	2026-12-18 07:00:00+00	2026-12-18 05:00:00+00	\N
demo-case-carlos-1	demo-obs-carlos-1	\N	submitted	\N	\N	2026-12-18 03:00:00+00	2026-12-18 07:00:00+00	\N	\N
demo-case-ana-1	demo-obs-ana-1	\N	submitted	\N	\N	2026-12-19 03:00:00+00	2026-12-19 07:00:00+00	\N	\N
demo-case-roberto-1	demo-obs-roberto-1	demo-technician	resolved	Nabisita ang bukid. Alisin at ilayo ang mga tuyong dahon sa ibaba, at iwasang magbasa ng dahon kapag nagdidilig. Babalikan sa susunod na linggo.	2026-12-09 07:00:00+00	2026-12-06 03:00:00+00	2026-12-09 07:00:00+00	2026-12-07 05:00:00+00	\N
demo-case-josefina-1	demo-obs-josefina-1	demo-technician	inspected	\N	\N	2026-12-12 03:00:00+00	2026-12-13 07:00:00+00	2026-12-13 05:00:00+00	\N
demo-case-danilo-1	demo-obs-danilo-1	demo-technician-alcala	action	Isasama ang bukid sa pagbisita ng MAO sa Abbeg ngayong linggo.	\N	2026-12-11 03:00:00+00	2026-12-12 07:00:00+00	2026-12-12 05:00:00+00	\N
demo-case-marites-1	demo-obs-marites-1	demo-technician-alcala	rejected	\N	\N	2026-11-26 03:00:00+00	2026-11-27 07:00:00+00	2026-11-27 05:00:00+00	Malabo ang litrato. Pakikuhanan muli nang malapitan, sa liwanag ng araw.
demo-case-ernesto-1	demo-obs-ernesto-1	\N	submitted	\N	\N	2026-12-16 03:00:00+00	2026-12-16 07:00:00+00	\N	\N
\.


--
-- Data for Name: farmer_profiles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.farmer_profiles (id, user_id, rsbsa_number, preferred_language, created_at, rsbsa_verified, rsbsa_verified_at, rsbsa_verified_by_id) FROM stdin;
demo-farmer-profile	demo-farmer	DEMO-RSBSA-0001	filipino	2026-12-21 10:39:44.486+00	t	2026-10-22 01:00:00+00	demo-officer
demo-farmer-josefina-profile	demo-farmer-josefina	DEMO-RSBSA-0002	filipino	2026-12-21 10:39:44.486+00	t	2026-10-23 01:00:00+00	demo-officer
demo-farmer-carlos-profile	demo-farmer-carlos	DEMO-RSBSA-0003	filipino	2026-12-21 10:39:44.486+00	f	\N	\N
demo-farmer-ana-profile	demo-farmer-ana	DEMO-RSBSA-0004	filipino	2026-12-21 10:39:44.486+00	t	2026-10-25 01:00:00+00	demo-officer
demo-farmer-roberto-profile	demo-farmer-roberto	DEMO-RSBSA-0005	filipino	2026-12-21 10:39:44.486+00	t	2026-10-26 01:00:00+00	demo-officer
demo-farmer-lorna-profile	demo-farmer-lorna	DEMO-RSBSA-0006	filipino	2026-12-21 10:39:44.486+00	f	\N	\N
demo-farmer-danilo-profile	demo-farmer-danilo	DEMO-RSBSA-0007	filipino	2026-12-21 10:39:44.486+00	t	2026-10-28 01:00:00+00	demo-officer
demo-farmer-marites-profile	demo-farmer-marites	DEMO-RSBSA-0008	filipino	2026-12-21 10:39:44.486+00	t	2026-10-29 01:00:00+00	demo-officer
demo-farmer-ernesto-profile	demo-farmer-ernesto	DEMO-RSBSA-0009	filipino	2026-12-21 10:39:44.486+00	f	\N	\N
demo-farmer-gloria-profile	demo-farmer-gloria	DEMO-RSBSA-0010	filipino	2026-12-21 10:39:44.486+00	t	2026-10-31 01:00:00+00	demo-officer
\.


--
-- Data for Name: farms; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.farms (id, farmer_id, name, municipality, barangay, area_hectares, latitude, longitude, created_at, updated_at) FROM stdin;
demo-farm-pedro-1	demo-farmer	Sakahan sa Agaman Norte	Baggao	Agaman Norte	1.50	17.733500	121.817200	2026-10-04 01:00:00+00	2026-12-21 10:39:44.504+00
demo-farm-pedro-2	demo-farmer	Bukid sa Annayatan	Baggao	Annayatan	0.75	17.712800	121.819500	2026-11-01 01:00:00+00	2026-12-21 10:39:44.504+00
demo-farm-josefina	demo-farmer-josefina	Sakahan ni Josefina	Baggao	Awallan	2.00	17.749100	121.804900	2026-09-07 01:00:00+00	2026-12-21 10:39:44.504+00
demo-farm-carlos	demo-farmer-carlos	Maisan sa Barsat	Baggao	Barsat East	1.25	17.708900	121.829100	2026-08-18 01:00:00+00	2026-12-21 10:39:44.504+00
demo-farm-ana	demo-farmer-ana	Bukid sa Canagatan	Baggao	Canagatan	1.00	17.699300	121.832800	2026-10-17 01:00:00+00	2026-12-21 10:39:44.504+00
demo-farm-roberto	demo-farmer-roberto	Sakahan sa Dabbac	Baggao	Dabbac Grande	3.00	17.695200	121.837100	2026-08-03 01:00:00+00	2026-12-21 10:39:44.504+00
demo-farm-lorna	demo-farmer-lorna	Bukid ni Lorna	Baggao	Bitag Pequeño	0.80	17.751800	121.799300	2026-11-13 01:00:00+00	2026-12-21 10:39:44.504+00
demo-farm-danilo	demo-farmer-danilo	Maisan sa Abbeg	Alcala	Abbeg	2.50	17.909200	121.667100	2026-09-22 01:00:00+00	2026-12-21 10:39:44.504+00
demo-farm-marites	demo-farmer-marites	Bukid sa Agani	Alcala	Agani	1.20	17.895100	121.663300	2026-08-25 01:00:00+00	2026-12-21 10:39:44.504+00
demo-farm-ernesto	demo-farmer-ernesto	Sakahan sa Cabuluan	Alcala	Cabuluan	1.80	17.918800	121.656200	2026-09-30 01:00:00+00	2026-12-21 10:39:44.504+00
demo-farm-gloria	demo-farmer-gloria	Bukid ni Gloria	Alcala	Damurog	0.90	17.913100	121.644900	2026-11-03 01:00:00+00	2026-12-21 10:39:44.504+00
\.


--
-- Data for Name: knowledge_chunks; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.knowledge_chunks (id, title, source, category, content, embedding, created_at, document_id, chunk_index, section, metadata) FROM stdin;
\.


--
-- Data for Name: knowledge_documents; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.knowledge_documents (id, title, source_agency, doc_type, source_url, published_at, file_url, file_name, mime_type, file_size, content_hash, status, stage, attempts, error, uploaded_by, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: notifications; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.notifications (id, user_id, type, title, body, data, read_at, created_at) FROM stdin;
demo-notification-1	demo-farmer	CASE_STATUS	Sinusuri na ang iyong kaso	Tinitingnan na ng technician ang iyong ulat tungkol sa harabas.	{"caseId": "demo-case-pedro-1", "caseType": "EXPERT_REQUEST"}	\N	2026-12-18 05:00:00+00
demo-notification-2	demo-farmer	CASE_MESSAGE	Bagong mensahe mula sa technician	Sige po, dadaan ako sa Huwebes para tingnan.	{"caseId": "demo-case-pedro-1", "caseType": "EXPERT_REQUEST"}	\N	2026-12-19 01:00:00+00
demo-notification-3	demo-farmer	ANNOUNCEMENT	Pulong ng mga magsasaka ng mais	Pulong sa barangay hall sa Biyernes, 8:00 ng umaga.	\N	2026-12-13 02:00:00+00	2026-12-12 01:00:00+00
\.


--
-- Data for Name: observations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.observations (id, crop_cycle_id, farmer_id, title, description, image_url, severity, created_at, ai_diagnosis, idempotency_key, scan_id) FROM stdin;
demo-obs-pedro-1	demo-cycle-pedro-1	demo-farmer	[Hinihinging Tulong sa LGU Technician] Harabas	May mga butas at dumi ng uod sa gitna ng dahon.\n\nInirerekomendang aksyon: Suriin ang ibang halaman sa bukid at kumonsulta sa technician bago gumamit ng anumang gamot.	\N	high	2026-12-17 03:00:00+00	{"scanId": "demo-scan-pedro-3", "sources": [], "grounded": false, "severity": "HIGH", "confidence": 0.87, "description": "May mga butas at dumi ng uod sa gitna ng dahon.", "isCornPlant": true, "diseaseNameFil": "Harabas", "confidenceLevel": "HIGH", "diseaseDetected": "Fall Armyworm", "recommendedAction": "Suriin ang ibang halaman sa bukid at kumonsulta sa technician bago gumamit ng anumang gamot.", "possibleLookalikes": [], "aiRecommendedAction": "Suriin ang ibang halaman sa bukid at kumonsulta sa technician bago gumamit ng anumang gamot."}	\N	demo-scan-pedro-3
demo-obs-pedro-2	demo-cycle-pedro-1	demo-farmer	Kalawang	May maliliit na kulay-kalawang na batik sa magkabilang panig ng dahon.\n\nInirerekomendang aksyon: Bantayan kung kumakalat sa ibang halaman at itala ang mga apektadong bahagi.	\N	medium	2026-12-09 03:00:00+00	{"scanId": "demo-scan-pedro-2", "sources": [], "grounded": false, "severity": "MEDIUM", "confidence": 0.82, "description": "May maliliit na kulay-kalawang na batik sa magkabilang panig ng dahon.", "isCornPlant": true, "diseaseNameFil": "Kalawang", "confidenceLevel": "MEDIUM", "diseaseDetected": "Common Rust", "recommendedAction": "Bantayan kung kumakalat sa ibang halaman at itala ang mga apektadong bahagi.", "possibleLookalikes": [], "aiRecommendedAction": "Bantayan kung kumakalat sa ibang halaman at itala ang mga apektadong bahagi."}	\N	demo-scan-pedro-2
demo-obs-pedro-3	demo-cycle-pedro-2	demo-farmer	Naninilaw na dulo ng ilang dahon	Napansin ko sa tatlong hanay malapit sa kanal. Binabantayan ko pa.	\N	low	2026-12-12 03:00:00+00	\N	\N	\N
demo-obs-carlos-1	demo-cycle-carlos	demo-farmer-carlos	Pagkabulok ng tangkay	Malambot at kulay-kape ang tangkay malapit sa lupa; may mga halamang natutumba.\n\nInirerekomendang aksyon: Ipasuri agad sa technician.	\N	critical	2026-12-18 03:00:00+00	{"scanId": "demo-scan-carlos-2", "sources": [], "grounded": false, "severity": "CRITICAL", "confidence": 0.84, "description": "Malambot at kulay-kape ang tangkay malapit sa lupa; may mga halamang natutumba.", "isCornPlant": true, "diseaseNameFil": "Pagkabulok ng tangkay", "confidenceLevel": "MEDIUM", "diseaseDetected": "Stalk Rot", "recommendedAction": "Ipasuri agad sa technician.", "possibleLookalikes": [], "aiRecommendedAction": "Ipasuri agad sa technician."}	\N	demo-scan-carlos-2
demo-obs-ana-1	demo-cycle-ana	demo-farmer-ana	[Hinihinging Tulong sa LGU Technician] Harabas	May mga butas at dumi ng uod sa gitna ng dahon.\n\nInirerekomendang aksyon: Suriin ang ibang halaman sa bukid at kumonsulta sa technician bago gumamit ng anumang gamot.	\N	high	2026-12-19 03:00:00+00	{"scanId": "demo-scan-ana-2", "sources": [], "grounded": false, "severity": "HIGH", "confidence": 0.87, "description": "May mga butas at dumi ng uod sa gitna ng dahon.", "isCornPlant": true, "diseaseNameFil": "Harabas", "confidenceLevel": "HIGH", "diseaseDetected": "Fall Armyworm", "recommendedAction": "Suriin ang ibang halaman sa bukid at kumonsulta sa technician bago gumamit ng anumang gamot.", "possibleLookalikes": [], "aiRecommendedAction": "Suriin ang ibang halaman sa bukid at kumonsulta sa technician bago gumamit ng anumang gamot."}	\N	demo-scan-ana-2
demo-obs-roberto-1	demo-cycle-roberto	demo-farmer-roberto	Pagkatuyo ng dahon (leaf blight)	May mahahabang kulay-abong batik sa mga dahon sa ibaba.\n\nInirerekomendang aksyon: Ipasuri sa technician, lalo na kung umaabot na sa mga dahon sa itaas.	\N	high	2026-12-06 03:00:00+00	{"scanId": "demo-scan-roberto-2", "sources": [], "grounded": false, "severity": "HIGH", "confidence": 0.79, "description": "May mahahabang kulay-abong batik sa mga dahon sa ibaba.", "isCornPlant": true, "diseaseNameFil": "Pagkatuyo ng dahon (leaf blight)", "confidenceLevel": "MEDIUM", "diseaseDetected": "Northern Corn Leaf Blight", "recommendedAction": "Ipasuri sa technician, lalo na kung umaabot na sa mga dahon sa itaas.", "possibleLookalikes": [], "aiRecommendedAction": "Ipasuri sa technician, lalo na kung umaabot na sa mga dahon sa itaas."}	\N	demo-scan-roberto-2
demo-obs-josefina-1	demo-cycle-josefina	demo-farmer-josefina	[Hinihinging Tulong sa LGU Technician] Kakulangan sa nitrogen	Naninilaw ang dahon mula sa dulo papunta sa gitna, sa mga dahon sa ibaba.\n\nInirerekomendang aksyon: Itanong sa technician ang tamang abono at oras ng paglalagay para sa inyong bukid.	\N	high	2026-12-12 03:00:00+00	{"scanId": "demo-scan-josefina-2", "sources": [], "grounded": false, "severity": "MEDIUM", "confidence": 0.74, "description": "Naninilaw ang dahon mula sa dulo papunta sa gitna, sa mga dahon sa ibaba.", "isCornPlant": true, "diseaseNameFil": "Kakulangan sa nitrogen", "confidenceLevel": "MEDIUM", "diseaseDetected": "Nitrogen Deficiency", "recommendedAction": "Itanong sa technician ang tamang abono at oras ng paglalagay para sa inyong bukid.", "possibleLookalikes": [], "aiRecommendedAction": "Itanong sa technician ang tamang abono at oras ng paglalagay para sa inyong bukid."}	\N	demo-scan-josefina-2
demo-obs-danilo-1	demo-cycle-danilo	demo-farmer-danilo	Harabas	May mga butas at dumi ng uod sa gitna ng dahon.\n\nInirerekomendang aksyon: Suriin ang ibang halaman sa bukid at kumonsulta sa technician bago gumamit ng anumang gamot.	\N	high	2026-12-11 03:00:00+00	{"scanId": "demo-scan-danilo-2", "sources": [], "grounded": false, "severity": "HIGH", "confidence": 0.87, "description": "May mga butas at dumi ng uod sa gitna ng dahon.", "isCornPlant": true, "diseaseNameFil": "Harabas", "confidenceLevel": "HIGH", "diseaseDetected": "Fall Armyworm", "recommendedAction": "Suriin ang ibang halaman sa bukid at kumonsulta sa technician bago gumamit ng anumang gamot.", "possibleLookalikes": [], "aiRecommendedAction": "Suriin ang ibang halaman sa bukid at kumonsulta sa technician bago gumamit ng anumang gamot."}	\N	demo-scan-danilo-2
demo-obs-marites-1	demo-cycle-marites	demo-farmer-marites	[Hinihinging Tulong sa LGU Technician] Kalawang	May maliliit na kulay-kalawang na batik sa magkabilang panig ng dahon.\n\nInirerekomendang aksyon: Bantayan kung kumakalat sa ibang halaman at itala ang mga apektadong bahagi.	\N	high	2026-11-26 03:00:00+00	{"scanId": "demo-scan-marites-1", "sources": [], "grounded": false, "severity": "MEDIUM", "confidence": 0.82, "description": "May maliliit na kulay-kalawang na batik sa magkabilang panig ng dahon.", "isCornPlant": true, "diseaseNameFil": "Kalawang", "confidenceLevel": "MEDIUM", "diseaseDetected": "Common Rust", "recommendedAction": "Bantayan kung kumakalat sa ibang halaman at itala ang mga apektadong bahagi.", "possibleLookalikes": [], "aiRecommendedAction": "Bantayan kung kumakalat sa ibang halaman at itala ang mga apektadong bahagi."}	\N	demo-scan-marites-1
demo-obs-ernesto-1	demo-cycle-ernesto	demo-farmer-ernesto	Pagkatuyo ng dahon (leaf blight)	May mahahabang kulay-abong batik sa mga dahon sa ibaba.\n\nInirerekomendang aksyon: Ipasuri sa technician, lalo na kung umaabot na sa mga dahon sa itaas.	\N	high	2026-12-16 03:00:00+00	{"scanId": "demo-scan-ernesto-2", "sources": [], "grounded": false, "severity": "HIGH", "confidence": 0.79, "description": "May mahahabang kulay-abong batik sa mga dahon sa ibaba.", "isCornPlant": true, "diseaseNameFil": "Pagkatuyo ng dahon (leaf blight)", "confidenceLevel": "MEDIUM", "diseaseDetected": "Northern Corn Leaf Blight", "recommendedAction": "Ipasuri sa technician, lalo na kung umaabot na sa mga dahon sa itaas.", "possibleLookalikes": [], "aiRecommendedAction": "Ipasuri sa technician, lalo na kung umaabot na sa mga dahon sa itaas."}	\N	demo-scan-ernesto-2
demo-obs-gloria-1	demo-cycle-gloria	demo-farmer-gloria	Maraming damo sa pagitan ng hanay	Nagbunot na kami ng damo kahapon.	\N	low	2026-12-14 03:00:00+00	\N	\N	\N
\.


--
-- Data for Name: plant_scans; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.plant_scans (id, crop_cycle_id, farmer_id, raw_result, diagnosis, confidence, severity, verdict, scan_id, created_at, updated_at, review_status, corrected_diagnosis, review_note, reviewed_by_id, reviewed_at) FROM stdin;
demo-scan-pedro-1	demo-cycle-pedro-1	demo-farmer	{"isCornPlant":true,"diseaseDetected":"None","diseaseNameFil":"None","severity":"LOW","confidence":0.91,"description":"Malusog ang dahon. Walang nakitang peste o sakit sa litrato.","recommendedAction":"Ituloy ang regular na pagbabantay sa bukid.","aiRecommendedAction":"Ituloy ang regular na pagbabantay sa bukid.","grounded":false,"sources":[],"confidenceLevel":"HIGH","possibleLookalikes":[]}	None	0.9100	low	healthy	\N	2026-11-21 02:00:00+00	2026-12-21 10:39:44.578+00	\N	\N	\N	\N	\N
demo-scan-pedro-2	demo-cycle-pedro-1	demo-farmer	{"isCornPlant":true,"diseaseDetected":"Common Rust","diseaseNameFil":"Kalawang","severity":"MEDIUM","confidence":0.82,"description":"May maliliit na kulay-kalawang na batik sa magkabilang panig ng dahon.","recommendedAction":"Bantayan kung kumakalat sa ibang halaman at itala ang mga apektadong bahagi.","aiRecommendedAction":"Bantayan kung kumakalat sa ibang halaman at itala ang mga apektadong bahagi.","grounded":false,"sources":[],"confidenceLevel":"MEDIUM","possibleLookalikes":[]}	Common Rust	0.8200	medium	flagged	\N	2026-12-09 02:00:00+00	2026-12-21 10:39:44.578+00	confirmed	\N	\N	demo-technician	2026-12-10 06:00:00+00
demo-scan-pedro-3	demo-cycle-pedro-1	demo-farmer	{"isCornPlant":true,"diseaseDetected":"Fall Armyworm","diseaseNameFil":"Harabas","severity":"HIGH","confidence":0.87,"description":"May mga butas at dumi ng uod sa gitna ng dahon.","recommendedAction":"Suriin ang ibang halaman sa bukid at kumonsulta sa technician bago gumamit ng anumang gamot.","aiRecommendedAction":"Suriin ang ibang halaman sa bukid at kumonsulta sa technician bago gumamit ng anumang gamot.","grounded":false,"sources":[],"confidenceLevel":"HIGH","possibleLookalikes":[]}	Fall Armyworm	0.8700	high	flagged	\N	2026-12-17 02:00:00+00	2026-12-21 10:39:44.578+00	\N	\N	\N	\N	\N
demo-scan-pedro-4	demo-cycle-pedro-2	demo-farmer	{"isCornPlant":true,"diseaseDetected":"None","diseaseNameFil":"None","severity":"LOW","confidence":0.91,"description":"Malusog ang dahon. Walang nakitang peste o sakit sa litrato.","recommendedAction":"Ituloy ang regular na pagbabantay sa bukid.","aiRecommendedAction":"Ituloy ang regular na pagbabantay sa bukid.","grounded":false,"sources":[],"confidenceLevel":"HIGH","possibleLookalikes":[]}	None	0.9100	low	healthy	\N	2026-12-15 02:00:00+00	2026-12-21 10:39:44.578+00	\N	\N	\N	\N	\N
demo-scan-josefina-1	demo-cycle-josefina	demo-farmer-josefina	{"isCornPlant":true,"diseaseDetected":"None","diseaseNameFil":"None","severity":"LOW","confidence":0.91,"description":"Malusog ang dahon. Walang nakitang peste o sakit sa litrato.","recommendedAction":"Ituloy ang regular na pagbabantay sa bukid.","aiRecommendedAction":"Ituloy ang regular na pagbabantay sa bukid.","grounded":false,"sources":[],"confidenceLevel":"HIGH","possibleLookalikes":[]}	None	0.9100	low	healthy	\N	2026-11-11 02:00:00+00	2026-12-21 10:39:44.578+00	\N	\N	\N	\N	\N
demo-scan-josefina-2	demo-cycle-josefina	demo-farmer-josefina	{"isCornPlant":true,"diseaseDetected":"Nitrogen Deficiency","diseaseNameFil":"Kakulangan sa nitrogen","severity":"MEDIUM","confidence":0.74,"description":"Naninilaw ang dahon mula sa dulo papunta sa gitna, sa mga dahon sa ibaba.","recommendedAction":"Itanong sa technician ang tamang abono at oras ng paglalagay para sa inyong bukid.","aiRecommendedAction":"Itanong sa technician ang tamang abono at oras ng paglalagay para sa inyong bukid.","grounded":false,"sources":[],"confidenceLevel":"MEDIUM","possibleLookalikes":[]}	Nitrogen Deficiency	0.7400	medium	flagged	\N	2026-12-12 02:00:00+00	2026-12-21 10:39:44.578+00	corrected	Kakulangan sa potassium	Ang paninilaw ay nasa gilid ng dahon, hindi sa gitna.	demo-technician	2026-12-13 06:00:00+00
demo-scan-carlos-1	demo-cycle-carlos	demo-farmer-carlos	{"isCornPlant":true,"diseaseDetected":"None","diseaseNameFil":"None","severity":"LOW","confidence":0.91,"description":"Malusog ang dahon. Walang nakitang peste o sakit sa litrato.","recommendedAction":"Ituloy ang regular na pagbabantay sa bukid.","aiRecommendedAction":"Ituloy ang regular na pagbabantay sa bukid.","grounded":false,"sources":[],"confidenceLevel":"HIGH","possibleLookalikes":[]}	None	0.9100	low	healthy	\N	2026-11-01 02:00:00+00	2026-12-21 10:39:44.578+00	\N	\N	\N	\N	\N
demo-scan-carlos-2	demo-cycle-carlos	demo-farmer-carlos	{"isCornPlant":true,"diseaseDetected":"Stalk Rot","diseaseNameFil":"Pagkabulok ng tangkay","severity":"CRITICAL","confidence":0.84,"description":"Malambot at kulay-kape ang tangkay malapit sa lupa; may mga halamang natutumba.","recommendedAction":"Ipasuri agad sa technician.","aiRecommendedAction":"Ipasuri agad sa technician.","grounded":false,"sources":[],"confidenceLevel":"MEDIUM","possibleLookalikes":[]}	Stalk Rot	0.8400	critical	flagged	\N	2026-12-18 02:00:00+00	2026-12-21 10:39:44.578+00	\N	\N	\N	\N	\N
demo-scan-ana-1	demo-cycle-ana	demo-farmer-ana	{"isCornPlant":true,"diseaseDetected":"None","diseaseNameFil":"None","severity":"LOW","confidence":0.91,"description":"Malusog ang dahon. Walang nakitang peste o sakit sa litrato.","recommendedAction":"Ituloy ang regular na pagbabantay sa bukid.","aiRecommendedAction":"Ituloy ang regular na pagbabantay sa bukid.","grounded":false,"sources":[],"confidenceLevel":"HIGH","possibleLookalikes":[]}	None	0.9100	low	healthy	\N	2026-12-01 02:00:00+00	2026-12-21 10:39:44.578+00	\N	\N	\N	\N	\N
demo-scan-ana-2	demo-cycle-ana	demo-farmer-ana	{"isCornPlant":true,"diseaseDetected":"Fall Armyworm","diseaseNameFil":"Harabas","severity":"HIGH","confidence":0.87,"description":"May mga butas at dumi ng uod sa gitna ng dahon.","recommendedAction":"Suriin ang ibang halaman sa bukid at kumonsulta sa technician bago gumamit ng anumang gamot.","aiRecommendedAction":"Suriin ang ibang halaman sa bukid at kumonsulta sa technician bago gumamit ng anumang gamot.","grounded":false,"sources":[],"confidenceLevel":"HIGH","possibleLookalikes":[]}	Fall Armyworm	0.8700	high	flagged	\N	2026-12-19 02:00:00+00	2026-12-21 10:39:44.578+00	\N	\N	\N	\N	\N
demo-scan-roberto-1	demo-cycle-roberto	demo-farmer-roberto	{"isCornPlant":true,"diseaseDetected":"Common Rust","diseaseNameFil":"Kalawang","severity":"MEDIUM","confidence":0.82,"description":"May maliliit na kulay-kalawang na batik sa magkabilang panig ng dahon.","recommendedAction":"Bantayan kung kumakalat sa ibang halaman at itala ang mga apektadong bahagi.","aiRecommendedAction":"Bantayan kung kumakalat sa ibang halaman at itala ang mga apektadong bahagi.","grounded":false,"sources":[],"confidenceLevel":"MEDIUM","possibleLookalikes":[]}	Common Rust	0.8200	medium	flagged	\N	2026-11-06 02:00:00+00	2026-12-21 10:39:44.578+00	\N	\N	\N	\N	\N
demo-scan-roberto-2	demo-cycle-roberto	demo-farmer-roberto	{"isCornPlant":true,"diseaseDetected":"Northern Corn Leaf Blight","diseaseNameFil":"Pagkatuyo ng dahon (leaf blight)","severity":"HIGH","confidence":0.79,"description":"May mahahabang kulay-abong batik sa mga dahon sa ibaba.","recommendedAction":"Ipasuri sa technician, lalo na kung umaabot na sa mga dahon sa itaas.","aiRecommendedAction":"Ipasuri sa technician, lalo na kung umaabot na sa mga dahon sa itaas.","grounded":false,"sources":[],"confidenceLevel":"MEDIUM","possibleLookalikes":[]}	Northern Corn Leaf Blight	0.7900	high	flagged	\N	2026-12-06 02:00:00+00	2026-12-21 10:39:44.578+00	confirmed	\N	\N	demo-technician	2026-12-07 06:00:00+00
demo-scan-lorna-1	demo-cycle-lorna	demo-farmer-lorna	{"isCornPlant":true,"diseaseDetected":"None","diseaseNameFil":"None","severity":"LOW","confidence":0.91,"description":"Malusog ang dahon. Walang nakitang peste o sakit sa litrato.","recommendedAction":"Ituloy ang regular na pagbabantay sa bukid.","aiRecommendedAction":"Ituloy ang regular na pagbabantay sa bukid.","grounded":false,"sources":[],"confidenceLevel":"HIGH","possibleLookalikes":[]}	None	0.9100	low	healthy	\N	2026-12-20 02:00:00+00	2026-12-21 10:39:44.578+00	\N	\N	\N	\N	\N
demo-scan-danilo-1	demo-cycle-danilo	demo-farmer-danilo	{"isCornPlant":true,"diseaseDetected":"None","diseaseNameFil":"None","severity":"LOW","confidence":0.91,"description":"Malusog ang dahon. Walang nakitang peste o sakit sa litrato.","recommendedAction":"Ituloy ang regular na pagbabantay sa bukid.","aiRecommendedAction":"Ituloy ang regular na pagbabantay sa bukid.","grounded":false,"sources":[],"confidenceLevel":"HIGH","possibleLookalikes":[]}	None	0.9100	low	healthy	\N	2026-11-16 02:00:00+00	2026-12-21 10:39:44.578+00	\N	\N	\N	\N	\N
demo-scan-danilo-2	demo-cycle-danilo	demo-farmer-danilo	{"isCornPlant":true,"diseaseDetected":"Fall Armyworm","diseaseNameFil":"Harabas","severity":"HIGH","confidence":0.87,"description":"May mga butas at dumi ng uod sa gitna ng dahon.","recommendedAction":"Suriin ang ibang halaman sa bukid at kumonsulta sa technician bago gumamit ng anumang gamot.","aiRecommendedAction":"Suriin ang ibang halaman sa bukid at kumonsulta sa technician bago gumamit ng anumang gamot.","grounded":false,"sources":[],"confidenceLevel":"HIGH","possibleLookalikes":[]}	Fall Armyworm	0.8700	high	flagged	\N	2026-12-11 02:00:00+00	2026-12-21 10:39:44.578+00	\N	\N	\N	\N	\N
demo-scan-marites-1	demo-cycle-marites	demo-farmer-marites	{"isCornPlant":true,"diseaseDetected":"Common Rust","diseaseNameFil":"Kalawang","severity":"MEDIUM","confidence":0.82,"description":"May maliliit na kulay-kalawang na batik sa magkabilang panig ng dahon.","recommendedAction":"Bantayan kung kumakalat sa ibang halaman at itala ang mga apektadong bahagi.","aiRecommendedAction":"Bantayan kung kumakalat sa ibang halaman at itala ang mga apektadong bahagi.","grounded":false,"sources":[],"confidenceLevel":"MEDIUM","possibleLookalikes":[]}	Common Rust	0.8200	medium	flagged	\N	2026-11-26 02:00:00+00	2026-12-21 10:39:44.578+00	\N	\N	\N	\N	\N
demo-scan-ernesto-1	demo-cycle-ernesto	demo-farmer-ernesto	{"isCornPlant":true,"diseaseDetected":"None","diseaseNameFil":"None","severity":"LOW","confidence":0.91,"description":"Malusog ang dahon. Walang nakitang peste o sakit sa litrato.","recommendedAction":"Ituloy ang regular na pagbabantay sa bukid.","aiRecommendedAction":"Ituloy ang regular na pagbabantay sa bukid.","grounded":false,"sources":[],"confidenceLevel":"HIGH","possibleLookalikes":[]}	None	0.9100	low	healthy	\N	2026-10-30 02:00:00+00	2026-12-21 10:39:44.578+00	\N	\N	\N	\N	\N
demo-scan-ernesto-2	demo-cycle-ernesto	demo-farmer-ernesto	{"isCornPlant":true,"diseaseDetected":"Northern Corn Leaf Blight","diseaseNameFil":"Pagkatuyo ng dahon (leaf blight)","severity":"HIGH","confidence":0.79,"description":"May mahahabang kulay-abong batik sa mga dahon sa ibaba.","recommendedAction":"Ipasuri sa technician, lalo na kung umaabot na sa mga dahon sa itaas.","aiRecommendedAction":"Ipasuri sa technician, lalo na kung umaabot na sa mga dahon sa itaas.","grounded":false,"sources":[],"confidenceLevel":"MEDIUM","possibleLookalikes":[]}	Northern Corn Leaf Blight	0.7900	high	flagged	\N	2026-12-16 02:00:00+00	2026-12-21 10:39:44.578+00	\N	\N	\N	\N	\N
demo-scan-gloria-1	demo-cycle-gloria	demo-farmer-gloria	{"isCornPlant":true,"diseaseDetected":"None","diseaseNameFil":"None","severity":"LOW","confidence":0.91,"description":"Malusog ang dahon. Walang nakitang peste o sakit sa litrato.","recommendedAction":"Ituloy ang regular na pagbabantay sa bukid.","aiRecommendedAction":"Ituloy ang regular na pagbabantay sa bukid.","grounded":false,"sources":[],"confidenceLevel":"HIGH","possibleLookalikes":[]}	None	0.9100	low	healthy	\N	2026-12-14 02:00:00+00	2026-12-21 10:39:44.578+00	\N	\N	\N	\N	\N
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, first_name, last_name, phone, role, created_at, updated_at, fcm_token, is_active, last_active_at, municipality, is_suspended, suspended_reason, password_hash) FROM stdin;
demo-farmer	Pedro	Bautista	+639000000101	farmer	2026-12-21 10:39:44.466+00	2026-12-21 10:39:44.466+00	\N	t	2026-12-20 02:00:00+00	Baggao	f	\N	\N
demo-technician	Ramon	Villanueva	+639000000201	technician	2026-12-21 10:39:44.466+00	2026-12-21 10:39:44.466+00	\N	t	2026-12-20 02:00:00+00	Baggao	f	\N	\N
demo-officer	Luz	Cabrera	+639000000301	officer	2026-12-21 10:39:44.466+00	2026-12-21 10:39:44.466+00	\N	t	2026-12-20 02:00:00+00	\N	f	\N	\N
demo-technician-alcala	Elena	Ramos	+639000000202	technician	2026-12-21 10:39:44.466+00	2026-12-21 10:39:44.466+00	\N	t	2026-12-20 02:00:00+00	Alcala	f	\N	\N
demo-farmer-josefina	Josefina	Reyes	+639000000102	farmer	2026-12-21 10:39:44.466+00	2026-12-21 10:39:44.466+00	\N	t	2026-12-21 03:00:00+00	Baggao	f	\N	\N
demo-farmer-carlos	Carlos	Mendoza	+639000000103	farmer	2026-12-21 10:39:44.466+00	2026-12-21 10:39:44.466+00	\N	t	2026-12-20 03:00:00+00	Baggao	f	\N	\N
demo-farmer-ana	Ana	Santiago	+639000000104	farmer	2026-12-21 10:39:44.466+00	2026-12-21 10:39:44.466+00	\N	t	2026-12-19 03:00:00+00	Baggao	f	\N	\N
demo-farmer-roberto	Roberto	Garcia	+639000000105	farmer	2026-12-21 10:39:44.466+00	2026-12-21 10:39:44.466+00	\N	t	2026-12-18 03:00:00+00	Baggao	f	\N	\N
demo-farmer-lorna	Lorna	Pascual	+639000000106	farmer	2026-12-21 10:39:44.466+00	2026-12-21 10:39:44.466+00	\N	t	2026-12-17 03:00:00+00	Baggao	f	\N	\N
demo-farmer-danilo	Danilo	Ramos	+639000000107	farmer	2026-12-21 10:39:44.466+00	2026-12-21 10:39:44.466+00	\N	t	2026-12-21 03:00:00+00	Alcala	f	\N	\N
demo-farmer-marites	Marites	Domingo	+639000000108	farmer	2026-12-21 10:39:44.466+00	2026-12-21 10:39:44.466+00	\N	t	2026-12-20 03:00:00+00	Alcala	f	\N	\N
demo-farmer-ernesto	Ernesto	Castillo	+639000000109	farmer	2026-12-21 10:39:44.466+00	2026-12-21 10:39:44.466+00	\N	t	2026-12-19 03:00:00+00	Alcala	f	\N	\N
demo-farmer-gloria	Gloria	Tomas	+639000000110	farmer	2026-12-21 10:39:44.466+00	2026-12-21 10:39:44.466+00	\N	t	2026-12-18 03:00:00+00	Alcala	f	\N	\N
\.


--
-- Name: _prisma_migrations _prisma_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public._prisma_migrations
    ADD CONSTRAINT _prisma_migrations_pkey PRIMARY KEY (id);


--
-- Name: announcements announcements_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.announcements
    ADD CONSTRAINT announcements_pkey PRIMARY KEY (id);


--
-- Name: case_events case_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_events
    ADD CONSTRAINT case_events_pkey PRIMARY KEY (id);


--
-- Name: case_messages case_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_messages
    ADD CONSTRAINT case_messages_pkey PRIMARY KEY (id);


--
-- Name: chat_messages chat_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT chat_messages_pkey PRIMARY KEY (id);


--
-- Name: crop_activities crop_activities_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.crop_activities
    ADD CONSTRAINT crop_activities_pkey PRIMARY KEY (id);


--
-- Name: crop_cycles crop_cycles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.crop_cycles
    ADD CONSTRAINT crop_cycles_pkey PRIMARY KEY (id);


--
-- Name: disaster_reports disaster_reports_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.disaster_reports
    ADD CONSTRAINT disaster_reports_pkey PRIMARY KEY (id);


--
-- Name: expert_requests expert_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expert_requests
    ADD CONSTRAINT expert_requests_pkey PRIMARY KEY (id);


--
-- Name: farmer_profiles farmer_profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.farmer_profiles
    ADD CONSTRAINT farmer_profiles_pkey PRIMARY KEY (id);


--
-- Name: farms farms_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.farms
    ADD CONSTRAINT farms_pkey PRIMARY KEY (id);


--
-- Name: knowledge_chunks knowledge_chunks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.knowledge_chunks
    ADD CONSTRAINT knowledge_chunks_pkey PRIMARY KEY (id);


--
-- Name: knowledge_documents knowledge_documents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.knowledge_documents
    ADD CONSTRAINT knowledge_documents_pkey PRIMARY KEY (id);


--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- Name: observations observations_idempotency_key_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.observations
    ADD CONSTRAINT observations_idempotency_key_key UNIQUE (idempotency_key);


--
-- Name: observations observations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.observations
    ADD CONSTRAINT observations_pkey PRIMARY KEY (id);


--
-- Name: plant_scans plant_scans_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant_scans
    ADD CONSTRAINT plant_scans_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: crop_activities_idempotency_key_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX crop_activities_idempotency_key_key ON public.crop_activities USING btree (idempotency_key);


--
-- Name: disaster_reports_idempotency_key_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX disaster_reports_idempotency_key_key ON public.disaster_reports USING btree (idempotency_key);


--
-- Name: expert_requests_observation_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX expert_requests_observation_id_key ON public.expert_requests USING btree (observation_id);


--
-- Name: farmer_profiles_user_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX farmer_profiles_user_id_key ON public.farmer_profiles USING btree (user_id);


--
-- Name: idx_announcements_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_announcements_created ON public.announcements USING btree (created_at DESC);


--
-- Name: idx_case_events_case; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_case_events_case ON public.case_events USING btree (case_type, case_id, created_at);


--
-- Name: idx_case_messages_case; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_case_messages_case ON public.case_messages USING btree (case_type, case_id, created_at);


--
-- Name: idx_chat_messages_role_review_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_chat_messages_role_review_created ON public.chat_messages USING btree (role, review_status, created_at);


--
-- Name: idx_chat_messages_user_cycle; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_chat_messages_user_cycle ON public.chat_messages USING btree (user_id, crop_cycle_id, created_at);


--
-- Name: idx_chat_messages_user_role_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_chat_messages_user_role_created ON public.chat_messages USING btree (user_id, role, created_at);


--
-- Name: idx_crop_activities_crop_cycle_id_performed_at_desc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_crop_activities_crop_cycle_id_performed_at_desc ON public.crop_activities USING btree (crop_cycle_id, performed_at DESC);


--
-- Name: idx_crop_cycles_farm_id_planting_date_desc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_crop_cycles_farm_id_planting_date_desc ON public.crop_cycles USING btree (farm_id, planting_date DESC);


--
-- Name: idx_crop_cycles_farm_id_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_crop_cycles_farm_id_status ON public.crop_cycles USING btree (farm_id, status);


--
-- Name: idx_disaster_reports_created_at_desc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_disaster_reports_created_at_desc ON public.disaster_reports USING btree (created_at DESC);


--
-- Name: idx_disaster_reports_farm_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_disaster_reports_farm_id ON public.disaster_reports USING btree (farm_id);


--
-- Name: idx_expert_requests_created_at_desc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_expert_requests_created_at_desc ON public.expert_requests USING btree (created_at DESC);


--
-- Name: idx_expert_requests_first_response_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_expert_requests_first_response_at ON public.expert_requests USING btree (first_response_at);


--
-- Name: idx_expert_requests_status_created_at_desc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_expert_requests_status_created_at_desc ON public.expert_requests USING btree (status, created_at DESC);


--
-- Name: idx_farms_farmer_id_created_at_desc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_farms_farmer_id_created_at_desc ON public.farms USING btree (farmer_id, created_at DESC);


--
-- Name: idx_knowledge_chunks_embedding_hnsw; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_knowledge_chunks_embedding_hnsw ON public.knowledge_chunks USING hnsw (embedding public.vector_cosine_ops);


--
-- Name: idx_knowledge_documents_status_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_knowledge_documents_status_created_at ON public.knowledge_documents USING btree (status, created_at);


--
-- Name: idx_notifications_user_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_notifications_user_created ON public.notifications USING btree (user_id, created_at DESC);


--
-- Name: idx_observations_crop_cycle_id_created_at_desc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_observations_crop_cycle_id_created_at_desc ON public.observations USING btree (crop_cycle_id, created_at DESC);


--
-- Name: idx_observations_farmer_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_observations_farmer_id ON public.observations USING btree (farmer_id);


--
-- Name: idx_observations_scan_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_observations_scan_id ON public.observations USING btree (scan_id);


--
-- Name: idx_observations_severity_created_at_desc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_observations_severity_created_at_desc ON public.observations USING btree (severity, created_at DESC);


--
-- Name: idx_plant_scans_created_at_desc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_plant_scans_created_at_desc ON public.plant_scans USING btree (created_at DESC);


--
-- Name: idx_plant_scans_crop_cycle_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_plant_scans_crop_cycle_id ON public.plant_scans USING btree (crop_cycle_id);


--
-- Name: idx_plant_scans_farmer_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_plant_scans_farmer_id ON public.plant_scans USING btree (farmer_id);


--
-- Name: idx_plant_scans_verdict_created_at_desc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_plant_scans_verdict_created_at_desc ON public.plant_scans USING btree (verdict, created_at DESC);


--
-- Name: idx_users_is_active_last_active_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_is_active_last_active_at ON public.users USING btree (is_active, last_active_at);


--
-- Name: knowledge_chunks_document_id_chunk_index_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX knowledge_chunks_document_id_chunk_index_key ON public.knowledge_chunks USING btree (document_id, chunk_index);


--
-- Name: knowledge_documents_content_hash_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX knowledge_documents_content_hash_key ON public.knowledge_documents USING btree (content_hash);


--
-- Name: observations_scan_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX observations_scan_id_key ON public.observations USING btree (scan_id);


--
-- Name: plant_scans_scan_id_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX plant_scans_scan_id_key ON public.plant_scans USING btree (scan_id);


--
-- Name: users_phone_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX users_phone_key ON public.users USING btree (phone);


--
-- Name: announcements announcements_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.announcements
    ADD CONSTRAINT announcements_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: case_events case_events_actor_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_events
    ADD CONSTRAINT case_events_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: case_messages case_messages_sender_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.case_messages
    ADD CONSTRAINT case_messages_sender_id_fkey FOREIGN KEY (sender_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: chat_messages chat_messages_reviewed_by_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT chat_messages_reviewed_by_id_fkey FOREIGN KEY (reviewed_by_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: chat_messages chat_messages_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT chat_messages_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: crop_activities crop_activities_crop_cycle_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.crop_activities
    ADD CONSTRAINT crop_activities_crop_cycle_id_fkey FOREIGN KEY (crop_cycle_id) REFERENCES public.crop_cycles(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: crop_cycles crop_cycles_farm_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.crop_cycles
    ADD CONSTRAINT crop_cycles_farm_id_fkey FOREIGN KEY (farm_id) REFERENCES public.farms(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: disaster_reports disaster_reports_farm_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.disaster_reports
    ADD CONSTRAINT disaster_reports_farm_id_fkey FOREIGN KEY (farm_id) REFERENCES public.farms(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: disaster_reports disaster_reports_verified_by_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.disaster_reports
    ADD CONSTRAINT disaster_reports_verified_by_id_fkey FOREIGN KEY (verified_by_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: expert_requests expert_requests_assigned_technician_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expert_requests
    ADD CONSTRAINT expert_requests_assigned_technician_id_fkey FOREIGN KEY (assigned_technician_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: expert_requests expert_requests_observation_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expert_requests
    ADD CONSTRAINT expert_requests_observation_id_fkey FOREIGN KEY (observation_id) REFERENCES public.observations(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: farmer_profiles farmer_profiles_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.farmer_profiles
    ADD CONSTRAINT farmer_profiles_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: farms farms_farmer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.farms
    ADD CONSTRAINT farms_farmer_id_fkey FOREIGN KEY (farmer_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: knowledge_chunks knowledge_chunks_document_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.knowledge_chunks
    ADD CONSTRAINT knowledge_chunks_document_id_fkey FOREIGN KEY (document_id) REFERENCES public.knowledge_documents(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: knowledge_documents knowledge_documents_uploaded_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.knowledge_documents
    ADD CONSTRAINT knowledge_documents_uploaded_by_fkey FOREIGN KEY (uploaded_by) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: notifications notifications_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: observations observations_crop_cycle_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.observations
    ADD CONSTRAINT observations_crop_cycle_id_fkey FOREIGN KEY (crop_cycle_id) REFERENCES public.crop_cycles(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: observations observations_farmer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.observations
    ADD CONSTRAINT observations_farmer_id_fkey FOREIGN KEY (farmer_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: observations observations_scan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.observations
    ADD CONSTRAINT observations_scan_id_fkey FOREIGN KEY (scan_id) REFERENCES public.plant_scans(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: plant_scans plant_scans_crop_cycle_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant_scans
    ADD CONSTRAINT plant_scans_crop_cycle_id_fkey FOREIGN KEY (crop_cycle_id) REFERENCES public.crop_cycles(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: plant_scans plant_scans_farmer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant_scans
    ADD CONSTRAINT plant_scans_farmer_id_fkey FOREIGN KEY (farmer_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: plant_scans plant_scans_reviewed_by_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plant_scans
    ADD CONSTRAINT plant_scans_reviewed_by_id_fkey FOREIGN KEY (reviewed_by_id) REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: announcements; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.announcements ENABLE ROW LEVEL SECURITY;

--
-- Name: case_events; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.case_events ENABLE ROW LEVEL SECURITY;

--
-- Name: case_messages; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.case_messages ENABLE ROW LEVEL SECURITY;

--
-- Name: chat_messages; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.chat_messages ENABLE ROW LEVEL SECURITY;

--
-- Name: knowledge_documents; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.knowledge_documents ENABLE ROW LEVEL SECURITY;

--
-- Name: notifications; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

--
-- PostgreSQL database dump complete
--

\unrestrict YSanvuyrgZ0PLZCkdjSjPjA2z7ztNT5hZR25nhke9G49zmy2xDB5ck3GuHzCKeG

