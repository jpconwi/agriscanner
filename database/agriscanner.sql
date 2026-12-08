--
-- PostgreSQL database dump
--

\restrict PlHw6RRSFiCIwB2VSHtsygxzeGmRhXoGkBJUhdOkFbiqKwPMleSweUDRicsuKUn

-- Dumped from database version 19.0
-- Dumped by pg_dump version 19.0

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
-- Name: pg_trgm; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pg_trgm WITH SCHEMA public;


--
-- Name: EXTENSION pg_trgm; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pg_trgm IS 'text similarity measurement and index searching based on trigrams';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: advisories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.advisories (
    id bigint NOT NULL,
    author_id bigint,
    title character varying(255) NOT NULL,
    category character varying(80),
    summary text,
    body text NOT NULL,
    is_published boolean DEFAULT false NOT NULL,
    published_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: advisories_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.advisories_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: advisories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.advisories_id_seq OWNED BY public.advisories.id;


--
-- Name: ai_provider_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ai_provider_logs (
    id bigint NOT NULL,
    user_id bigint,
    scan_id bigint,
    provider character varying(40) NOT NULL,
    model character varying(255),
    attempt smallint DEFAULT '1'::smallint NOT NULL,
    outcome character varying(20) NOT NULL,
    error_category character varying(60),
    http_status smallint,
    latency_ms integer,
    created_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: ai_provider_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.ai_provider_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: ai_provider_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.ai_provider_logs_id_seq OWNED BY public.ai_provider_logs.id;


--
-- Name: app_settings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.app_settings (
    key character varying(80) NOT NULL,
    value text NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: audit_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.audit_logs (
    id bigint NOT NULL,
    user_id bigint,
    action character varying(80) NOT NULL,
    target_type character varying(80),
    target_id character varying(80),
    metadata json,
    ip character varying(45),
    created_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: audit_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.audit_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: audit_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.audit_logs_id_seq OWNED BY public.audit_logs.id;


--
-- Name: cache; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cache (
    key character varying(255) NOT NULL,
    value text NOT NULL,
    expiration integer NOT NULL
);


--
-- Name: cache_locks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cache_locks (
    key character varying(255) NOT NULL,
    owner character varying(255) NOT NULL,
    expiration integer NOT NULL
);


--
-- Name: crops; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.crops (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    slug character varying(255) NOT NULL,
    scientific_name character varying(255),
    description text,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: crops_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.crops_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: crops_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.crops_id_seq OWNED BY public.crops.id;


--
-- Name: disease_symptoms; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.disease_symptoms (
    id bigint NOT NULL,
    disease_id bigint NOT NULL,
    kind character varying(20) DEFAULT 'symptom'::character varying NOT NULL,
    text text NOT NULL,
    "position" smallint DEFAULT '0'::smallint NOT NULL
);


--
-- Name: disease_symptoms_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.disease_symptoms_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: disease_symptoms_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.disease_symptoms_id_seq OWNED BY public.disease_symptoms.id;


--
-- Name: disease_treatments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.disease_treatments (
    id bigint NOT NULL,
    disease_id bigint NOT NULL,
    kind character varying(20) DEFAULT 'treatment'::character varying NOT NULL,
    text text NOT NULL,
    "position" smallint DEFAULT '0'::smallint NOT NULL
);


--
-- Name: disease_treatments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.disease_treatments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: disease_treatments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.disease_treatments_id_seq OWNED BY public.disease_treatments.id;


--
-- Name: diseases; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.diseases (
    id bigint NOT NULL,
    crop_id bigint,
    name character varying(255) NOT NULL,
    slug character varying(255) NOT NULL,
    description text,
    severity character varying(20) DEFAULT 'moderate'::character varying NOT NULL,
    follow_up text,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: diseases_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.diseases_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: diseases_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.diseases_id_seq OWNED BY public.diseases.id;


--
-- Name: failed_jobs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.failed_jobs (
    id bigint NOT NULL,
    uuid character varying(255) NOT NULL,
    connection text NOT NULL,
    queue text NOT NULL,
    payload text NOT NULL,
    exception text NOT NULL,
    failed_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: failed_jobs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.failed_jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: failed_jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.failed_jobs_id_seq OWNED BY public.failed_jobs.id;


--
-- Name: fpa_pesticides; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.fpa_pesticides (
    id bigint NOT NULL,
    company character varying(255),
    active_ingredient character varying(255) NOT NULL,
    product_name character varying(255) NOT NULL,
    concentration character varying(255),
    formulation_type character varying(255),
    use_type character varying(255),
    toxicity_category character varying(16),
    registration_no character varying(255),
    expiry_date character varying(255),
    mode_of_entry character varying(255),
    crops text NOT NULL,
    target_pests text NOT NULL,
    recommended_rate text,
    mrl character varying(255),
    phi text,
    re_entry_period text,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: fpa_pesticides_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.fpa_pesticides_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: fpa_pesticides_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.fpa_pesticides_id_seq OWNED BY public.fpa_pesticides.id;


--
-- Name: job_batches; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.job_batches (
    id character varying(255) NOT NULL,
    name character varying(255) NOT NULL,
    total_jobs integer NOT NULL,
    pending_jobs integer NOT NULL,
    failed_jobs integer NOT NULL,
    failed_job_ids text NOT NULL,
    options text,
    cancelled_at integer,
    created_at integer NOT NULL,
    finished_at integer
);


--
-- Name: jobs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.jobs (
    id bigint NOT NULL,
    queue character varying(255) NOT NULL,
    payload text NOT NULL,
    attempts smallint NOT NULL,
    reserved_at integer,
    available_at integer NOT NULL,
    created_at integer NOT NULL
);


--
-- Name: jobs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.jobs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: jobs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.jobs_id_seq OWNED BY public.jobs.id;


--
-- Name: migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.migrations (
    id integer NOT NULL,
    migration character varying(255) NOT NULL,
    batch integer NOT NULL
);


--
-- Name: migrations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.migrations_id_seq OWNED BY public.migrations.id;


--
-- Name: password_reset_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.password_reset_tokens (
    email character varying(255) NOT NULL,
    token character varying(255) NOT NULL,
    created_at timestamp(0) without time zone
);


--
-- Name: pending_operations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pending_operations (
    id bigint NOT NULL,
    uuid uuid NOT NULL,
    user_id bigint,
    type character varying(60) NOT NULL,
    idempotency_key character varying(120) NOT NULL,
    payload json NOT NULL,
    status character varying(20) DEFAULT 'pending'::character varying NOT NULL,
    attempts smallint DEFAULT '0'::smallint NOT NULL,
    last_error text,
    available_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: pending_operations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pending_operations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pending_operations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pending_operations_id_seq OWNED BY public.pending_operations.id;


--
-- Name: personal_access_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.personal_access_tokens (
    id bigint NOT NULL,
    tokenable_type character varying(255) NOT NULL,
    tokenable_id bigint NOT NULL,
    name text NOT NULL,
    token character varying(64) NOT NULL,
    abilities text,
    last_used_at timestamp(0) without time zone,
    expires_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: personal_access_tokens_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.personal_access_tokens_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: personal_access_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.personal_access_tokens_id_seq OWNED BY public.personal_access_tokens.id;


--
-- Name: scan_results; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.scan_results (
    id bigint NOT NULL,
    scan_id bigint NOT NULL,
    disease_id bigint,
    crop_id bigint,
    predicted_label character varying(255),
    crop_label character varying(255),
    is_healthy boolean DEFAULT false NOT NULL,
    confidence numeric(6,5),
    provider character varying(40) NOT NULL,
    model character varying(255) NOT NULL,
    latency_ms integer,
    recommendations json,
    alternatives json,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    fpa_treatments json
);


--
-- Name: scan_results_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.scan_results_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: scan_results_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.scan_results_id_seq OWNED BY public.scan_results.id;


--
-- Name: scans; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.scans (
    id bigint NOT NULL,
    uuid uuid NOT NULL,
    user_id bigint NOT NULL,
    crop_id bigint,
    stored_file_id bigint,
    idempotency_key character varying(100) NOT NULL,
    status character varying(20) DEFAULT 'pending'::character varying NOT NULL,
    failure_category character varying(60),
    failure_message character varying(255),
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: scans_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.scans_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: scans_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.scans_id_seq OWNED BY public.scans.id;


--
-- Name: storage_quotas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.storage_quotas (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    quota_bytes bigint NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: storage_quotas_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.storage_quotas_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: storage_quotas_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.storage_quotas_id_seq OWNED BY public.storage_quotas.id;


--
-- Name: storage_usage; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.storage_usage (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    used_bytes bigint DEFAULT '0'::bigint NOT NULL,
    reserved_bytes bigint DEFAULT '0'::bigint NOT NULL,
    file_count integer DEFAULT 0 NOT NULL,
    last_reconciled_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: storage_usage_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.storage_usage_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: storage_usage_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.storage_usage_id_seq OWNED BY public.storage_usage.id;


--
-- Name: stored_file_replicas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.stored_file_replicas (
    id bigint NOT NULL,
    stored_file_id bigint NOT NULL,
    provider character varying(40) NOT NULL,
    object_key character varying(255) NOT NULL,
    status character varying(20) DEFAULT 'available'::character varying NOT NULL,
    verified_at timestamp(0) without time zone,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: stored_file_replicas_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.stored_file_replicas_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: stored_file_replicas_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.stored_file_replicas_id_seq OWNED BY public.stored_file_replicas.id;


--
-- Name: stored_files; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.stored_files (
    id bigint NOT NULL,
    uuid uuid NOT NULL,
    user_id bigint NOT NULL,
    object_key character varying(255) NOT NULL,
    mime character varying(60) NOT NULL,
    size_bytes bigint NOT NULL,
    sha256 character(64) NOT NULL,
    width integer,
    height integer,
    status character varying(20) DEFAULT 'pending'::character varying NOT NULL,
    failure_reason character varying(255),
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: stored_files_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.stored_files_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: stored_files_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.stored_files_id_seq OWNED BY public.stored_files.id;


--
-- Name: system_health_checks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.system_health_checks (
    id bigint NOT NULL,
    service character varying(60) NOT NULL,
    status character varying(20) NOT NULL,
    latency_ms integer,
    message character varying(500),
    details json,
    checked_at timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: system_health_checks_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.system_health_checks_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: system_health_checks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.system_health_checks_id_seq OWNED BY public.system_health_checks.id;


--
-- Name: user_profiles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_profiles (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    phone character varying(40),
    farm_name character varying(255),
    location character varying(255),
    farm_size_ha numeric(10,2),
    main_crops character varying(255),
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: user_profiles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.user_profiles_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: user_profiles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.user_profiles_id_seq OWNED BY public.user_profiles.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    email character varying(255) NOT NULL,
    email_verified_at timestamp(0) without time zone,
    password character varying(255) NOT NULL,
    remember_token character varying(100),
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    role character varying(20) DEFAULT 'farmer'::character varying NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    google_id character varying(64)
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: advisories id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.advisories ALTER COLUMN id SET DEFAULT nextval('public.advisories_id_seq'::regclass);


--
-- Name: ai_provider_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_provider_logs ALTER COLUMN id SET DEFAULT nextval('public.ai_provider_logs_id_seq'::regclass);


--
-- Name: audit_logs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs ALTER COLUMN id SET DEFAULT nextval('public.audit_logs_id_seq'::regclass);


--
-- Name: crops id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.crops ALTER COLUMN id SET DEFAULT nextval('public.crops_id_seq'::regclass);


--
-- Name: disease_symptoms id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.disease_symptoms ALTER COLUMN id SET DEFAULT nextval('public.disease_symptoms_id_seq'::regclass);


--
-- Name: disease_treatments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.disease_treatments ALTER COLUMN id SET DEFAULT nextval('public.disease_treatments_id_seq'::regclass);


--
-- Name: diseases id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diseases ALTER COLUMN id SET DEFAULT nextval('public.diseases_id_seq'::regclass);


--
-- Name: failed_jobs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.failed_jobs ALTER COLUMN id SET DEFAULT nextval('public.failed_jobs_id_seq'::regclass);


--
-- Name: fpa_pesticides id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fpa_pesticides ALTER COLUMN id SET DEFAULT nextval('public.fpa_pesticides_id_seq'::regclass);


--
-- Name: jobs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jobs ALTER COLUMN id SET DEFAULT nextval('public.jobs_id_seq'::regclass);


--
-- Name: migrations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.migrations ALTER COLUMN id SET DEFAULT nextval('public.migrations_id_seq'::regclass);


--
-- Name: pending_operations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pending_operations ALTER COLUMN id SET DEFAULT nextval('public.pending_operations_id_seq'::regclass);


--
-- Name: personal_access_tokens id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.personal_access_tokens ALTER COLUMN id SET DEFAULT nextval('public.personal_access_tokens_id_seq'::regclass);


--
-- Name: scan_results id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scan_results ALTER COLUMN id SET DEFAULT nextval('public.scan_results_id_seq'::regclass);


--
-- Name: scans id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scans ALTER COLUMN id SET DEFAULT nextval('public.scans_id_seq'::regclass);


--
-- Name: storage_quotas id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.storage_quotas ALTER COLUMN id SET DEFAULT nextval('public.storage_quotas_id_seq'::regclass);


--
-- Name: storage_usage id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.storage_usage ALTER COLUMN id SET DEFAULT nextval('public.storage_usage_id_seq'::regclass);


--
-- Name: stored_file_replicas id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stored_file_replicas ALTER COLUMN id SET DEFAULT nextval('public.stored_file_replicas_id_seq'::regclass);


--
-- Name: stored_files id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stored_files ALTER COLUMN id SET DEFAULT nextval('public.stored_files_id_seq'::regclass);


--
-- Name: system_health_checks id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_health_checks ALTER COLUMN id SET DEFAULT nextval('public.system_health_checks_id_seq'::regclass);


--
-- Name: user_profiles id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_profiles ALTER COLUMN id SET DEFAULT nextval('public.user_profiles_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: advisories; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.advisories (id, author_id, title, category, summary, body, is_published, published_at, created_at, updated_at) FROM stdin;
1	\N	How to take a photo the AI can read	Scanning	Good photos make better results. Learn the simple habits that matter most.	Shoot in natural daylight, early morning or late afternoon, and avoid harsh midday shadows.\n\nFill the frame with the affected leaf, fruit or stem. Keep the camera steady so the image is sharp.\n\nPhotograph one plant part at a time and include both healthy and affected tissue so differences are visible.\n\nTake a second photo from the underside of the leaf if you see spots or growth there.	t	2026-12-08 14:19:41	2026-12-08 14:19:41	2026-12-08 14:19:41
2	\N	Field hygiene: the cheapest disease control	Prevention	Clean tools, clean debris and clean hands prevent many outbreaks.	Remove and dispose of infected plant material instead of leaving it in the field.\n\nClean tools and stakes between plots, especially after working on plants you suspect are diseased.\n\nAvoid working among wet plants, because many diseases spread on wet leaves and hands.\n\nRotate crops so the same disease does not build up year after year.	t	2026-12-08 14:19:41	2026-12-08 14:19:41	2026-12-08 14:19:41
3	\N	Watering without wetting the leaves	Water management	Leaf wetness is the main driver of many fungal and bacterial diseases.	Water at the base of plants, in the morning, so foliage dries quickly.\n\nSpace plants and prune where appropriate so air can move through the canopy.\n\nMulch to stop soil from splashing onto leaves during rain or irrigation.	t	2026-12-08 14:19:41	2026-12-08 14:19:41	2026-12-08 14:19:41
4	\N	When to ask an expert	Guidance	AI results are a starting point, not a diagnosis.	If a disease is spreading quickly, affects many plants, or you are unsure of the result, contact your local agricultural extension office.\n\nThey can confirm the problem and advise on approved products and rates for your crop and area. Always follow the product label.	t	2026-12-08 14:19:41	2026-12-08 14:19:41	2026-12-08 14:19:41
\.


--
-- Data for Name: ai_provider_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.ai_provider_logs (id, user_id, scan_id, provider, model, attempt, outcome, error_category, http_status, latency_ms, created_at) FROM stdin;
\.


--
-- Data for Name: app_settings; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.app_settings (key, value, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: audit_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.audit_logs (id, user_id, action, target_type, target_id, metadata, ip, created_at) FROM stdin;
\.


--
-- Data for Name: cache; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.cache (key, value, expiration) FROM stdin;
\.


--
-- Data for Name: cache_locks; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.cache_locks (key, owner, expiration) FROM stdin;
\.


--
-- Data for Name: crops; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.crops (id, name, slug, scientific_name, description, created_at, updated_at) FROM stdin;
1	Tomato	tomato	Solanum lycopersicum	Warm-season fruiting vegetable.	2026-12-08 14:19:40	2026-12-08 14:19:40
2	Potato	potato	Solanum tuberosum	Cool-season tuber crop.	2026-12-08 14:19:40	2026-12-08 14:19:40
3	Corn	corn	Zea mays	Maize / corn.	2026-12-08 14:19:40	2026-12-08 14:19:40
4	Rice	rice	Oryza sativa	Staple cereal grown in paddy or upland systems.	2026-12-08 14:19:40	2026-12-08 14:19:40
5	Mango	mango	Mangifera indica	Tropical fruit tree, including Carabao mango.	2026-12-08 14:19:40	2026-12-08 14:19:40
6	Banana	banana	Musa spp.	Banana and plantain crops.	2026-12-08 14:19:40	2026-12-08 14:19:40
7	Pineapple	pineapple	Ananas comosus	Tropical fruit crop.	2026-12-08 14:19:40	2026-12-08 14:19:40
8	Papaya	papaya	Carica papaya	Tropical fruit crop.	2026-12-08 14:19:40	2026-12-08 14:19:40
9	Citrus	citrus	Citrus spp.	Citrus fruits including oranges, pomelo and related crops.	2026-12-08 14:19:40	2026-12-08 14:19:40
10	Calamansi	calamansi	Citrus × microcarpa	Philippine lime and citrus crop.	2026-12-08 14:19:40	2026-12-08 14:19:40
11	Cacao	cacao	Theobroma cacao	Tropical tree crop.	2026-12-08 14:19:40	2026-12-08 14:19:40
12	Coffee	coffee	Coffea spp.	Coffee crop including Arabica and Robusta.	2026-12-08 14:19:40	2026-12-08 14:19:40
13	Eggplant	eggplant	Solanum melongena	Warm-season fruiting vegetable.	2026-12-08 14:19:40	2026-12-08 14:19:40
14	Cabbage	cabbage	Brassica oleracea var. capitata	Cool-season leafy vegetable.	2026-12-08 14:19:41	2026-12-08 14:19:41
15	Onion	onion	Allium cepa	Bulb vegetable.	2026-12-08 14:19:41	2026-12-08 14:19:41
16	Ampalaya	ampalaya	Momordica charantia	Bitter gourd, a tropical cucurbit vegetable.	2026-12-08 14:19:41	2026-12-08 14:19:41
17	Stringbeans	stringbeans	Vigna unguiculata subsp. sesquipedalis	Yardlong bean / sitaw.	2026-12-08 14:19:41	2026-12-08 14:19:41
18	Cucumber	cucumber	Cucumis sativus	Cucurbit vegetable.	2026-12-08 14:19:41	2026-12-08 14:19:41
19	Watermelon	watermelon	Citrullus lanatus	Cucurbit fruit crop.	2026-12-08 14:19:41	2026-12-08 14:19:41
20	Pepper	pepper	Capsicum annuum	Sweet and hot pepper crop.	2026-12-08 14:19:41	2026-12-08 14:19:41
21	Okra	okra	Abelmoschus esculentus	Warm-season vegetable crop.	2026-12-08 14:19:41	2026-12-08 14:19:41
22	Avocado	avocado	Persea americana	Tropical fruit tree.	2026-12-08 14:19:41	2026-12-08 14:19:41
23	Grapes	grapes	Vitis vinifera	Fruit vine crop.	2026-12-08 14:19:41	2026-12-08 14:19:41
24	Coconut	coconut	Cocos nucifera	Tropical palm and perennial crop.	2026-12-08 14:19:41	2026-12-08 14:19:41
25	Durian	durian	Durio zibethinus	Tropical fruit tree.	2026-12-08 14:19:41	2026-12-08 14:19:41
26	Jackfruit	jackfruit	Artocarpus heterophyllus	Tropical fruit tree.	2026-12-08 14:19:41	2026-12-08 14:19:41
27	Cassava	cassava	Manihot esculenta	Tropical root crop.	2026-12-08 14:19:41	2026-12-08 14:19:41
28	Ginger	ginger	Zingiber officinale	Tropical rhizome spice crop.	2026-12-08 14:19:41	2026-12-08 14:19:41
29	Garlic	garlic	Allium sativum	Bulb crop and culinary spice.	2026-12-08 14:19:41	2026-12-08 14:19:41
30	Carrot	carrot	Daucus carota subsp. sativus	Cool-season root vegetable.	2026-12-08 14:19:41	2026-12-08 14:19:41
31	Lettuce	lettuce	Lactuca sativa	Cool-season leafy vegetable.	2026-12-08 14:19:41	2026-12-08 14:19:41
\.


--
-- Data for Name: disease_symptoms; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.disease_symptoms (id, disease_id, kind, text, "position") FROM stdin;
1	1	symptom	Brown spots with concentric rings (a "target" look) on older leaves	0
2	1	symptom	Yellowing around the spots	1
3	1	symptom	Dark, sunken lesions near the fruit stem	2
4	1	factor	Warm, humid weather and frequent leaf wetness	0
5	1	factor	Plant stress or low nitrogen	1
6	1	factor	Infected debris left from a previous crop	2
7	2	symptom	Large, water-soaked, greasy-looking patches on leaves that turn brown	0
8	2	symptom	White fuzzy growth on the underside in humid conditions	1
9	2	symptom	Firm, brown blotches on fruit	2
10	2	factor	Cool nights with prolonged leaf wetness or fog	0
11	2	factor	Nearby infected tomato or potato plants	1
12	3	symptom	Pale green or yellow spots on the upper leaf surface	0
13	3	symptom	Olive-green to grey-brown velvety growth on the underside	1
14	3	factor	High humidity and poor ventilation	0
15	4	symptom	Many small, round spots with grey-white centres and dark edges	0
16	4	symptom	Tiny dark dots (fruiting bodies) in the spot centres	1
17	4	symptom	Lower leaves yellow and drop first	2
18	4	factor	Splashing rain or irrigation	0
19	4	factor	Warm, wet weather	1
20	5	symptom	Small, dark, greasy-looking spots on leaves, sometimes with a yellow halo	0
21	5	symptom	Raised, scabby spots on fruit	1
22	5	factor	Warm, wet, windy weather	0
23	5	factor	Contaminated seed or transplants	1
24	5	factor	Working among wet plants	2
25	6	symptom	Dark brown spots with concentric rings on older leaves	0
26	6	symptom	Yellowing of tissue around the spots	1
27	6	factor	Warm days with alternating wet and dry periods	0
28	6	factor	Nutrient-stressed plants	1
29	7	symptom	Water-soaked, dark patches on leaves and stems	0
30	7	symptom	White growth on leaf undersides in humid weather	1
31	7	symptom	Brown, dry rot in tubers	2
32	7	factor	Cool, wet and humid conditions	0
33	7	factor	Infected seed tubers or cull piles	1
34	8	symptom	Long, cigar-shaped grey-green to tan lesions on leaves	0
35	8	symptom	Lesions can merge and blight large areas of leaf	1
36	8	factor	Moderate temperatures with heavy dew or rain	0
37	8	factor	Corn residue left on the field	1
38	9	symptom	Small, round to elongated, brick-red to brown pustules on both leaf surfaces	0
39	9	symptom	Pustules release a powdery rust-coloured dust	1
40	9	factor	Cool, humid weather	0
41	10	symptom	Narrow, rectangular tan to grey lesions running parallel to the leaf veins	0
42	10	factor	Warm, humid weather and corn-after-corn planting	0
48	12	symptom	Diamond-shaped lesions with grey centres and brown margins on leaves	0
49	12	symptom	Broken or blackened nodes and neck, causing empty panicles	1
50	12	factor	Excess nitrogen fertiliser	0
51	12	factor	Long periods of leaf wetness and cool nights	1
52	12	factor	Susceptible varieties	2
53	13	symptom	Oval brown spots with a yellow halo on leaves	0
54	13	symptom	Dark spots on grains	1
55	13	factor	Nutrient-deficient soil	0
56	13	factor	Drought stress	1
57	14	symptom	Water-soaked to yellow stripes along leaf edges that turn white-grey	0
58	14	symptom	Wilting of seedlings in severe cases	1
59	14	factor	Typhoons, heavy rain and flooding	0
60	14	factor	Excess nitrogen	1
61	14	factor	Wounded leaves	2
62	15	symptom	Slender green-brown bugs on panicles, especially from flowering to the milky grain stage	0
63	15	symptom	Pecky, discoloured or chalky grains and many empty or half-filled grains	1
64	15	symptom	A noticeable foul smell when walking through an infested field	2
65	15	factor	Grassy weeds on bunds and nearby fields that host the bugs before flowering	0
66	15	factor	Staggered planting, so some fields flower while neighbours are at the milky stage	1
67	15	factor	Fields next to harvested or late-planted rice	2
68	16	symptom	"Deadhearts": the central shoot of young tillers turns brown and dies and pulls out easily	0
69	16	symptom	"Whiteheads": empty, whitish panicles at the booting to heading stage	1
70	16	symptom	Egg masses covered in buff-coloured hairs near leaf tips, and small entry holes in stems	2
71	16	factor	Continuous rice cropping and staggered planting	0
72	16	factor	Stubble left in the field after harvest	1
73	16	factor	Excess nitrogen fertiliser that produces soft, lush growth	2
74	17	symptom	Small brown to tan insects clustered at the base of tillers just above the water line	0
75	17	symptom	Circular patches of yellowing then drying plants ("hopperburn")	1
76	17	symptom	Sticky honeydew and black sooty mould on lower leaves and stems	2
77	17	symptom	Stunted plants with fewer tillers	3
78	17	factor	Excess nitrogen and very dense planting	0
79	17	factor	Continuous rice cropping with overlapping crops	1
80	17	factor	Frequent use of broad-spectrum sprays that kill natural enemies	2
81	17	factor	Warm, humid weather	3
82	18	symptom	Leaves folded lengthwise and held together by silk, with a caterpillar inside	0
83	18	symptom	White, transparent streaks where the green tissue has been scraped away	1
84	18	symptom	Badly damaged fields take on a scorched, whitish look	2
85	18	factor	Heavy nitrogen fertiliser and dense, lush growth	0
86	18	factor	Shaded or humid field conditions	1
87	18	factor	Grassy weeds on bunds that host the moths	2
88	18	factor	Loss of natural enemies from unnecessary spraying	3
89	11	symptom	Holes and tunnels in stalks, leaf sheaths, tassels or ears	0
90	11	symptom	Sawdust-like frass around stalk entry holes	1
91	11	symptom	Wilting or drying above a tunnel, or weakened and broken stalks	2
92	11	factor	Warm growing conditions and overlapping or staggered corn crops can support continued pest generations	0
93	11	factor	Infested stalk residues can shelter larvae between crops	1
94	19	symptom	Ragged, window-pane feeding and holes in whorl leaves	0
95	19	symptom	Fresh sawdust-like frass in the whorl	1
96	19	symptom	Larvae may be visible deep in the whorl	2
97	19	factor	Warm weather and overlapping corn crops can support repeated generations	0
98	20	symptom	Pale yellow stripes parallel to leaf veins	0
99	20	symptom	White downy growth on leaf undersides in humid mornings	1
100	20	symptom	Stunted plants or malformed tassels in severe cases	2
101	20	factor	Warm humid weather and infected volunteer or ratoon corn	0
102	21	symptom	Swollen galls on ears, tassels, leaves or stalks that later darken and release black spores	0
103	21	factor	Wounds, plant stress and warm growing conditions	0
104	22	symptom	Chewed silks and kernels near the ear tip	0
105	22	symptom	Frass at the ear opening	1
106	22	symptom	Larvae may be present inside the ear	2
107	22	factor	Warm weather and continuous host crops	0
108	23	symptom	Oval green-grey lesions on lower sheaths that enlarge with brown margins	0
109	23	symptom	Lesions may join and move upward in a dense canopy	1
110	23	factor	Warm humid weather, dense planting and excessive nitrogen	0
111	24	symptom	Yellow to orange leaves	0
112	24	symptom	Stunted plants and reduced tillering	1
113	24	symptom	Uneven growth in patches of the field	2
114	24	factor	Presence of viruliferous leafhoppers and overlapping rice crops	0
115	25	symptom	Velvety green to orange balls replacing individual grains in the panicle	0
116	25	factor	Wet, humid weather around heading and excess nitrogen	0
117	26	symptom	Dark bugs clustered near the base of tillers	0
118	26	symptom	Yellowing, wilting or deadheart symptoms in patches	1
119	26	factor	Dense crop growth, grassy field margins and overlapping crops	0
120	27	symptom	White parallel streaks or scraped patches on leaves	0
121	27	symptom	Adults are small, dark and spiny beetles	1
122	27	factor	Warm humid conditions and grassy hosts near fields	0
123	28	symptom	Dark irregular spots on leaves and flowers	0
124	28	symptom	Black sunken lesions on fruit, often enlarging during ripening	1
125	28	factor	Warm rainy weather, high humidity and prolonged surface wetness	0
126	29	symptom	Raised, corky brown lesions on fruit, leaves or young shoots	0
127	29	symptom	Fruit lesions may crack as fruit grows	1
128	29	factor	Frequent rain and prolonged wetness on young growth	0
129	30	symptom	Dark rot beginning around the stem end and spreading through ripe fruit	0
130	30	factor	Latent infections, warm humid conditions and harvest wounds	0
131	31	symptom	Puncture marks or soft spots on fruit	0
132	31	symptom	Maggots and internal decay may appear when fruit is cut	1
133	31	factor	Warm weather, fallen fruit and unmanaged host plants	0
134	32	symptom	Small hoppers on panicles	0
135	32	symptom	Sticky honeydew or sooty mould and poor flower set	1
136	32	factor	Dry spells during flowering followed by humid weather can favor buildup	0
137	33	symptom	Small reddish-brown streaks that lengthen and darken	0
138	33	symptom	Spots develop grey centres and may merge into large dead areas	1
139	33	factor	Warm humid weather, frequent rain and long leaf wetness	0
140	34	symptom	Dark green streaks on leaf midribs and petioles	0
141	34	symptom	Narrow, upright leaves bunch at the crown	1
142	34	symptom	Stunted plants and small or malformed bunches	2
143	34	factor	Infected suckers and movement of aphid vectors	0
144	35	symptom	Older leaves yellow and collapse around the pseudostem	0
145	35	symptom	Brown to reddish vascular discoloration inside the corm or pseudostem	1
146	35	factor	Infested soil, contaminated tools and movement of infected planting material	0
147	36	symptom	Dark adult weevils near the plant base	0
148	36	symptom	Tunnels and galleries in the corm	1
149	36	symptom	Weak plants, poor bunch development or toppling	2
150	36	factor	Old corm residues and continuous banana cropping	0
151	37	symptom	Water-soaked discoloration and soft rot at the plant heart	0
152	37	symptom	Leaves loosen or pull out easily and may have a foul smell	1
153	37	factor	Waterlogged soil, poor drainage and infected planting material	0
154	38	symptom	Leaves turn reddish or yellow, curl and wilt from the tips	0
155	38	symptom	Plants become stunted and fruit growth is poor	1
156	38	symptom	Mealybugs may be present at leaf bases or roots	2
157	38	factor	Mealybugs, ants and infected planting material	0
158	39	symptom	Mosaic and distortion on young leaves	0
159	39	symptom	Dark green oily streaks on petioles or stems	1
160	39	symptom	C-shaped rings or spots on fruit	2
161	39	factor	Aphid vectors and infected papaya plants nearby	0
162	40	symptom	Small water-soaked spots that become sunken dark lesions on fruit	0
163	40	symptom	Lesions may merge as fruit ripens	1
164	40	factor	Warm humid weather, rain and fruit wounds	0
165	41	symptom	Puncture marks on fruit	0
166	41	symptom	Internal softening, decay or larvae in cut fruit	1
167	41	factor	Warm weather and infested fallen fruit	0
168	42	symptom	Blotchy yellowing that is not symmetrical across the leaf midrib	0
169	42	symptom	Small, misshapen fruit with bitter taste	1
170	42	symptom	Twig dieback and uneven canopy decline	2
171	42	factor	Infected planting material and psyllid vectors	0
172	43	symptom	Raised corky lesions with yellow halos on leaves, twigs or fruit	0
173	43	symptom	Lesions may appear on both sides of leaves	1
174	43	factor	Wind-driven rain, typhoons and movement of infected plants	0
175	44	symptom	Tiny mottled psyllids on new shoots	0
176	44	symptom	Curled or distorted young leaves and waxy nymph secretions	1
177	44	factor	Repeated tender flush and warm conditions	0
178	45	symptom	Blotchy yellowing that is not symmetrical across the leaf midrib	0
179	45	symptom	Small, misshapen fruit and twig dieback	1
180	45	factor	Infected planting material and psyllid vectors	0
181	46	symptom	Raised corky lesions with yellow halos on leaves, twigs or fruit	0
182	46	factor	Wind-driven rain, typhoons and movement of infected plants	0
183	47	symptom	Colonies of soft-bodied insects on tender shoots	0
184	47	symptom	Curled leaves and sticky honeydew	1
185	47	factor	Tender flush and warm weather	0
186	48	symptom	Brown water-soaked lesions on pods that expand rapidly	0
187	48	symptom	White growth may appear on the pod surface in humid weather	1
188	48	factor	Frequent rain, high humidity and poor airflow	0
189	49	symptom	Yellowing leaves with green islands	0
190	49	symptom	Leaf fall and dieback of branches	1
191	49	symptom	Brown streaks in vascular tissue	2
192	49	factor	Wet humid weather and infected planting material	0
193	50	symptom	Uneven pod ripening and hard, mottled pods	0
194	50	symptom	Seeds stick together and are difficult to separate	1
195	50	factor	Unharvested pods and continuous pod availability	0
196	51	symptom	Pale yellow spots on upper leaf surfaces	0
197	51	symptom	Orange powdery pustules on leaf undersides	1
198	51	symptom	Premature leaf fall in severe cases	2
199	51	factor	Humid weather, leaf wetness and dense shade	0
200	52	symptom	Small entry holes near the berry tip	0
201	52	symptom	Damaged or hollow beans and premature berry drop	1
202	52	factor	Unharvested berries and continuous fruit availability	0
203	53	symptom	Wilted shoots with entry holes and frass	0
204	53	symptom	Small holes and internal tunneling in fruits	1
205	53	factor	Warm humid conditions and infested crop residues	0
206	54	symptom	Sudden wilting while leaves remain green	0
207	54	symptom	Brown vascular tissue; bacterial streaming may be visible in water	1
208	54	factor	Warm wet soil and contaminated water, tools or transplants	0
209	55	symptom	Sunken dark spots on fruit that may enlarge and develop orange-pink spore masses	0
210	55	factor	Warm humid weather, rain and fruit injury	0
211	56	symptom	Yellow V-shaped lesions from leaf margins	0
212	56	symptom	Blackened veins and wilting leaves	1
213	56	factor	Warm wet weather, contaminated seed and splashing water	0
214	57	symptom	Swollen or club-shaped roots	0
215	57	symptom	Plants wilt in daytime and remain stunted	1
216	57	factor	Acidic wet soil and repeated brassica cropping	0
217	58	symptom	Small green larvae on leaf undersides	0
218	58	symptom	Window-pane patches and irregular holes	1
219	58	factor	Warm weather, continuous brassica crops and repeated use of broad-spectrum sprays	0
220	59	symptom	Small water-soaked spots that enlarge into purple lesions with yellow halos	0
221	59	symptom	Leaf tips may dry back	1
222	59	factor	Warm humid weather, prolonged leaf wetness and dense planting	0
223	60	symptom	Pale elongated patches on leaves	0
224	60	symptom	Grey-violet growth on lesions in humid mornings	1
225	60	symptom	Leaves yellow and collapse	2
226	60	factor	Cool humid nights, dew and prolonged leaf wetness	0
227	61	symptom	Silvery streaks and scarring on leaves	0
228	61	symptom	Tiny slender insects between leaf folds	1
229	61	symptom	Leaf tips may dry	2
230	61	factor	Hot dry weather and dusty field conditions	0
231	62	symptom	Angular yellow patches limited by leaf veins	0
232	62	symptom	Grey-purple growth on leaf undersides in humid weather	1
233	62	factor	Warm humid weather, rain and long leaf wetness	0
234	63	symptom	White powdery patches on upper or lower leaf surfaces	0
235	63	symptom	Leaves yellow and dry as infection spreads	1
236	63	factor	Warm days, humid nights and crowded vines	0
237	64	symptom	Small punctures or soft spots on fruit	0
238	64	symptom	Internal tunnels and decay; larvae may be present	1
239	64	factor	Warm rainy periods, fallen fruit and nearby cucurbit hosts	0
240	65	symptom	Small reddish-brown pustules on leaf undersides	0
241	65	symptom	Yellowing and leaf drop in severe cases	1
242	65	factor	Warm humid weather and prolonged leaf wetness	0
243	66	symptom	Dark sunken lesions on pods and stems	0
244	66	symptom	Brown spots with dark margins on leaves	1
245	66	factor	Wet weather, contaminated seed and splashing rain	0
246	67	symptom	Webbed flowers and buds	0
247	67	symptom	Small holes and frass on pods; seeds may be eaten	1
248	67	factor	Warm humid weather, flowering weeds and overlapping legume crops	0
249	68	symptom	Angular yellow lesions bounded by veins	0
250	68	symptom	Grey-purple growth on leaf undersides during humid weather	1
251	68	factor	Wet humid weather and prolonged leaf wetness	0
252	69	symptom	White powdery patches on leaves and stems	0
253	69	symptom	Leaves yellow, curl and dry as disease advances	1
254	69	factor	Warm days, humid nights and dense canopy	0
255	70	symptom	Puncture marks and soft spots on young fruit	0
256	70	symptom	Internal decay and larvae in cut fruit	1
257	70	factor	Warm humid conditions and infested fruit left in the field	0
258	71	symptom	Dark angular leaf spots that may merge	0
259	71	symptom	Sunken dark lesions on fruit, sometimes with pink spore masses	1
260	71	factor	Warm rainy weather, infected residues and contaminated seed	0
261	72	symptom	Angular yellow patches bounded by veins	0
262	72	symptom	Grey-purple growth on leaf undersides in humid conditions	1
263	72	factor	Warm wet weather and prolonged leaf wetness	0
264	73	symptom	Small punctures or soft spots on fruit	0
265	73	symptom	Internal tunnels and decay; larvae may be present	1
266	73	factor	Warm weather and infested fallen fruit	0
267	74	symptom	Sunken circular lesions on ripe or ripening fruit	0
268	74	symptom	Dark lesions may have concentric rings or salmon-colored spores	1
269	74	factor	Warm wet weather, infected seed and fruit wounds	0
270	75	symptom	Sudden wilting while leaves may remain green	0
271	75	symptom	Brown vascular tissue inside lower stem	1
272	75	factor	Warm wet soil and contaminated water or transplants	0
273	76	symptom	Silvery scarring and bronzing on leaves	0
274	76	symptom	Distorted young leaves or scarred fruit	1
275	76	symptom	Tiny slender insects in flowers	2
276	76	factor	Hot dry weather and nearby host weeds	0
277	77	symptom	Yellowing of veins that forms a network pattern	0
278	77	symptom	Leaves become smaller and plants are stunted	1
279	77	symptom	Fruits may be small and malformed	2
280	77	factor	Whitefly vectors and nearby infected host plants	0
281	78	symptom	Drooping or wilted shoots with entry holes	0
282	78	symptom	Holes, frass and internal damage in pods	1
283	78	factor	Warm humid weather and infested crop residues	0
284	79	symptom	Colonies of small soft-bodied insects on shoot tips and leaf undersides	0
285	79	symptom	Curled leaves and sticky honeydew	1
286	79	factor	Tender flush, warm weather and excessive nitrogen	0
287	80	symptom	Dark sunken spots on ripening fruit	0
288	80	symptom	Lesions may coalesce and develop orange-pink spore masses	1
289	80	factor	Warm humid weather, fruit injury and poor postharvest sanitation	0
290	81	symptom	Sparse canopy and small pale leaves	0
291	81	symptom	Branch dieback and poor growth	1
292	81	symptom	Fine roots are dark and decayed	2
293	81	factor	Poor drainage, waterlogged soil and movement of infested soil	0
294	82	symptom	Yellow oil spots on upper leaf surfaces	0
295	82	symptom	White downy growth on leaf undersides in humid weather	1
296	82	symptom	Berries may brown and shrivel	2
297	82	factor	Warm rainy weather and prolonged leaf wetness	0
298	83	symptom	White-grey powdery growth on leaves and berries	0
299	83	symptom	Infected berries may crack	1
300	83	factor	Warm humid weather and shaded dense canopies	0
301	84	symptom	Soft or leaking berries and small puncture marks	0
302	84	symptom	Larvae may be visible in fruit	1
303	84	factor	Ripe fruit left on vines and poor sanitation	0
304	85	symptom	V-shaped cuts in newly opened fronds	0
305	85	symptom	Holes and chewed fiber at the crown	1
306	85	symptom	Severely damaged crowns may die	2
307	85	factor	Breeding in decaying logs, manure and unmanaged organic piles	0
308	86	symptom	Water-soaked brown tissue in the crown	0
309	86	symptom	Young spear leaves collapse or pull out easily	1
310	86	symptom	Foul smell may occur in advanced rot	2
311	86	factor	Prolonged rain, high humidity and poor drainage	0
312	87	symptom	Bleeding dark lesions on trunk or branches	0
313	87	symptom	Yellowing canopy and dieback above lesions	1
314	87	symptom	Fruit may develop brown rot	2
315	87	factor	Warm wet weather, waterlogging and wounds	0
316	88	symptom	Entry holes and frass on fruit	0
317	88	symptom	Internal feeding damage and premature fruit drop	1
318	88	factor	Warm weather and continuous fruiting hosts	0
319	89	symptom	Webbing and frass on young fruit	0
320	89	symptom	Bore holes and internal feeding damage	1
321	89	factor	Warm humid weather and uncollected infested fruit	0
322	90	symptom	Soft, water-soaked brown areas that spread on the fruit	0
323	90	symptom	White or grey fungal growth may develop in humid storage	1
324	90	factor	Fruit wounds, warm humid storage and poor sanitation	0
325	91	symptom	Mosaic yellow-green patterns on leaves	0
326	91	symptom	Leaf distortion and reduced plant growth	1
327	91	factor	Infected planting stems and whitefly vectors	0
328	92	symptom	Angular water-soaked leaf spots that turn brown	0
329	92	symptom	Leaf blight, wilting and stem cankers	1
330	92	factor	Warm wet weather, infected cuttings and wounds	0
331	93	symptom	Leaves yellow and wilt from lower leaves upward	0
332	93	symptom	Water-soaked stem base and soft discolored rhizome	1
333	93	symptom	Bacterial streaming may appear from cut tissue in water	2
334	93	factor	Warm wet soil, poor drainage and infected seed rhizomes	0
335	94	symptom	Yellowing and wilting shoots	0
336	94	symptom	Soft, water-soaked rhizomes with brown tissue	1
337	94	factor	Waterlogging, infected seed rhizomes and contaminated soil	0
338	95	symptom	Small water-soaked lesions that enlarge with purple centers and yellow halos	0
339	95	symptom	Leaf tips may dry and die back	1
340	95	factor	Warm humid weather and prolonged leaf wetness	0
341	96	symptom	Silvery streaks and scarring on leaves	0
342	96	symptom	Tiny slender insects hidden between leaves	1
343	96	symptom	Leaf tips may dry	2
344	96	factor	Hot dry weather and dusty field conditions	0
345	97	symptom	Brown or black leaf spots that enlarge	0
346	97	symptom	Leaf edges yellow and foliage may collapse	1
347	97	factor	Humid weather, prolonged leaf wetness and infected residues	0
348	98	symptom	Forked, knotted or galled roots	0
349	98	symptom	Patchy stunting and yellowing above ground	1
350	98	factor	Infested soil and continuous susceptible crops	0
351	99	symptom	Pale yellow angular spots on upper leaf surface	0
352	99	symptom	White downy growth on undersides in humid conditions	1
353	99	factor	Cool humid nights, dense planting and prolonged leaf wetness	0
354	100	symptom	Brown, soft lesions on lower leaves near the soil line	0
355	100	symptom	Rot may spread into the head	1
356	100	factor	Warm wet soil, poor airflow and leaves resting on soil	0
\.


--
-- Data for Name: disease_treatments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.disease_treatments (id, disease_id, kind, text, "position") FROM stdin;
1	1	treatment	Remove and bag badly affected lower leaves	0
2	1	treatment	Water at the base of the plant, not over the leaves	1
3	1	treatment	Improve airflow by staking and spacing plants	2
4	1	treatment	If you are considering a registered fungicide or bactericide, ask your local agricultural extension office which product is approved for this crop and follow the label exactly.	3
5	1	prevention	Rotate away from tomato, potato and eggplant for 2–3 seasons	0
6	1	prevention	Clear crop residue after harvest	1
7	1	prevention	Mulch to reduce soil splash onto leaves	2
8	2	treatment	Act quickly: remove and bag infected plants or plant parts (do not compost)	0
9	2	treatment	Avoid working in the field while foliage is wet	1
10	2	treatment	If you are considering a registered fungicide or bactericide, ask your local agricultural extension office which product is approved for this crop and follow the label exactly.	2
11	2	prevention	Use healthy seedlings and avoid overhead irrigation	0
12	2	prevention	Destroy volunteer potato and tomato plants	1
13	2	prevention	Scout fields often in cool, wet spells	2
14	3	treatment	Increase ventilation and reduce humidity	0
15	3	treatment	Remove heavily affected leaves	1
16	3	treatment	If you are considering a registered fungicide or bactericide, ask your local agricultural extension office which product is approved for this crop and follow the label exactly.	2
17	3	prevention	Space plants for airflow	0
18	3	prevention	Avoid wetting foliage	1
19	3	prevention	Sanitise stakes and tools between seasons	2
20	4	treatment	Remove infected lower leaves	0
21	4	treatment	Keep foliage dry and mulch the soil	1
22	4	treatment	If you are considering a registered fungicide or bactericide, ask your local agricultural extension office which product is approved for this crop and follow the label exactly.	2
23	4	prevention	Rotate crops	0
24	4	prevention	Remove plant debris at season end	1
25	5	treatment	Remove severely affected plants	0
26	5	treatment	Avoid handling plants when they are wet	1
27	5	treatment	If you are considering a registered fungicide or bactericide, ask your local agricultural extension office which product is approved for this crop and follow the label exactly.	2
28	5	prevention	Use certified disease-free seed or seedlings	0
29	5	prevention	Rotate crops and clean tools	1
30	6	treatment	Remove infected leaves where practical	0
31	6	treatment	Maintain balanced fertility and adequate water	1
32	6	treatment	If you are considering a registered fungicide or bactericide, ask your local agricultural extension office which product is approved for this crop and follow the label exactly.	2
33	6	prevention	Rotate crops	0
34	6	prevention	Plant certified seed tubers	1
35	6	prevention	Remove volunteer plants	2
36	7	treatment	Remove and destroy infected plants promptly	0
37	7	treatment	Delay harvest after vine death so tubers cure, and do not store visibly affected tubers	1
38	7	treatment	If you are considering a registered fungicide or bactericide, ask your local agricultural extension office which product is approved for this crop and follow the label exactly.	2
39	7	prevention	Use healthy certified seed	0
40	7	prevention	Destroy cull piles and volunteers	1
41	7	prevention	Hill soil well to protect tubers	2
42	8	treatment	Manage residue after harvest	0
43	8	treatment	Consult local extension about resistant varieties for next season	1
44	8	treatment	If you are considering a registered fungicide or bactericide, ask your local agricultural extension office which product is approved for this crop and follow the label exactly.	2
45	8	prevention	Plant resistant varieties	0
46	8	prevention	Rotate with non-host crops	1
47	8	prevention	Till or manage residue	2
48	9	treatment	Monitor spread; mild cases often need no action	0
49	9	treatment	If you are considering a registered fungicide or bactericide, ask your local agricultural extension office which product is approved for this crop and follow the label exactly.	1
50	9	prevention	Plant resistant hybrids	0
51	9	prevention	Avoid very late planting	1
52	10	treatment	Manage crop residue after harvest	0
53	10	treatment	If you are considering a registered fungicide or bactericide, ask your local agricultural extension office which product is approved for this crop and follow the label exactly.	1
54	10	prevention	Rotate crops	0
55	10	prevention	Choose tolerant hybrids	1
62	12	treatment	Avoid excess nitrogen and split applications	0
63	12	treatment	Maintain proper water management	1
121	22	treatment	Inspect ears and remove infested plant parts where practical; conserve natural enemies	0
64	12	treatment	If you are considering a registered fungicide or bactericide, ask your local agricultural extension office which product is approved for this crop and follow the label exactly.	2
65	12	prevention	Plant resistant varieties recommended locally	0
66	12	prevention	Use clean seed	1
67	12	prevention	Remove infected straw and stubble	2
68	13	treatment	Correct soil nutrient deficiencies	0
69	13	treatment	Keep fields adequately watered	1
70	13	treatment	If you are considering a registered fungicide or bactericide, ask your local agricultural extension office which product is approved for this crop and follow the label exactly.	2
71	13	prevention	Use healthy seed	0
72	13	prevention	Apply balanced fertiliser based on soil tests	1
73	14	treatment	Drain affected fields where possible	0
74	14	treatment	Avoid excess nitrogen	1
75	14	treatment	If you are considering a registered fungicide or bactericide, ask your local agricultural extension office which product is approved for this crop and follow the label exactly.	2
76	14	prevention	Plant resistant varieties	0
77	14	prevention	Use clean seed	1
78	14	prevention	Avoid clipping seedling leaves at transplanting	2
79	15	treatment	Catch adult bugs with a sweep net in the early morning or late afternoon	0
80	15	treatment	Check panicles regularly from flowering to the milky stage	1
81	15	treatment	Keep bunds and field edges free of grassy weeds	2
82	15	treatment	Treat only if your agricultural technician confirms the pest is above the local action level. If an insecticide is advised, use only a product registered for rice in your area and follow the label exactly. Early or unnecessary spraying often worsens pest problems by killing natural enemies.	3
83	15	prevention	Plant at the same time as neighbouring farmers so fields flower together	0
84	15	prevention	Control weeds on bunds before flowering	1
85	15	prevention	Conserve natural enemies such as spiders and parasitic wasps	2
86	16	treatment	Remove and destroy egg masses where practical, for example by clipping seedling tips before transplanting	0
87	16	treatment	Pull out and destroy deadhearts early	1
88	16	treatment	Keep field edges clean and conserve natural enemies	2
89	16	treatment	Treat only if your agricultural technician confirms the pest is above the local action level. If an insecticide is advised, use only a product registered for rice in your area and follow the label exactly. Early or unnecessary spraying often worsens pest problems by killing natural enemies.	3
90	16	prevention	Plough and flood stubble after harvest to destroy hiding larvae	0
91	16	prevention	Synchronise planting with neighbouring fields	1
92	16	prevention	Use balanced fertiliser and avoid excess nitrogen	2
93	16	prevention	Plant varieties recommended locally for borer tolerance	3
94	17	treatment	Inspect the base of plants (not just leaves) several times a week	0
95	17	treatment	Drain the field briefly or use alternate wetting and drying where your technician advises it	1
96	17	treatment	Reduce nitrogen and open up dense stands	2
97	17	treatment	Avoid unnecessary spraying so spiders and other predators survive	3
98	17	treatment	Treat only if your agricultural technician confirms the pest is above the local action level. If an insecticide is advised, use only a product registered for rice in your area and follow the label exactly. Early or unnecessary spraying often worsens pest problems by killing natural enemies.	4
99	17	prevention	Plant resistant varieties recommended locally	0
100	17	prevention	Synchronise planting and leave fallow gaps between crops	1
101	17	prevention	Use balanced fertiliser and wider spacing or alleyways	2
102	17	prevention	Scout fields weekly during the vulnerable stages	3
103	18	treatment	Where practical, remove or crush folded leaves containing larvae	0
104	18	treatment	Reduce nitrogen if growth is very lush	1
105	18	treatment	Keep bunds weed-free and conserve natural enemies	2
106	18	treatment	Treat only if your agricultural technician confirms the pest is above the local action level. If an insecticide is advised, use only a product registered for rice in your area and follow the label exactly. Early or unnecessary spraying often worsens pest problems by killing natural enemies.	3
107	18	prevention	Use balanced fertiliser, split into several applications	0
108	18	prevention	Avoid early-season insecticide sprays, since rice often recovers from early leaf damage	1
109	18	prevention	Maintain weed-free bunds	2
110	11	treatment	Inspect stalks and leaf sheaths; where practical, remove and destroy egg masses and young larvae before they enter stalks	0
111	11	treatment	After harvest, remove or incorporate infested stalk residues and conserve natural enemies such as Trichogramma wasps	1
112	11	prevention	Coordinate planting dates with nearby farms where practical	0
113	11	prevention	Use locally recommended resistant varieties and rotate crops	1
114	11	prevention	Remove volunteer corn and infested residues after harvest	2
115	19	treatment	Scout whorls early; hand-pick egg masses and small larvae where practical; conserve natural enemies	0
116	19	prevention	Plant on a coordinated schedule where possible, remove volunteer corn, and use locally recommended resistant hybrids	0
117	20	treatment	Remove and destroy severely affected plants; ask the MAO to confirm the pathogen	0
118	20	prevention	Use certified seed and locally recommended resistant hybrids; remove volunteer corn	0
119	21	treatment	Remove galls before they rupture and dispose of them away from the field	0
120	21	prevention	Avoid injuring plants during field work and remove infected residue after harvest	0
122	22	prevention	Synchronize planting where possible and destroy crop residues after harvest	0
123	23	treatment	Reduce excessive nitrogen and manage water and canopy density with local advice	0
124	23	prevention	Use balanced fertilizer, suitable spacing and clean field edges	0
125	24	treatment	Remove infected plants early where practical and ask the MAO to confirm the disease	0
126	24	prevention	Plant resistant varieties recommended locally and coordinate planting dates	0
127	25	treatment	Remove infected panicles before harvest and avoid spreading spores	0
128	25	prevention	Use clean seed, balanced nitrogen and varieties recommended for the area	0
129	26	treatment	Check plant bases at dusk and conserve natural enemies; seek local action-threshold advice	0
130	26	prevention	Keep bunds and field margins managed and synchronize planting where possible	0
131	27	treatment	Hand-pick adults or clip heavily damaged leaves when practical	0
132	27	prevention	Remove grassy hosts and avoid excessive nitrogen	0
133	28	treatment	Prune for airflow, remove infected fallen material and avoid handling wet plants	0
134	28	prevention	Maintain an open canopy and harvest carefully to prevent fruit wounds	0
135	29	treatment	Remove affected fallen fruit and prune to improve airflow	0
136	29	prevention	Use clean planting material and keep the canopy open	0
137	30	treatment	Use clean harvest tools and remove rotting fruit from storage	0
138	30	prevention	Harvest gently and keep containers and storage areas clean	0
139	31	treatment	Collect and destroy fallen and infested fruit; use orchard sanitation	0
140	31	prevention	Bag developing fruit where practical and harvest ripe fruit promptly	0
141	32	treatment	Monitor panicles during flowering and conserve predators and parasitoids	0
142	32	prevention	Prune crowded canopies and remove alternate weed hosts	0
143	33	treatment	Remove heavily infected leaves where practical and improve airflow	0
144	33	prevention	Use clean planting material, maintain spacing and remove infected leaf debris	0
145	34	treatment	Isolate and report suspect plants; remove infected mats following MAO guidance	0
146	34	prevention	Use certified disease-free planting material and control movement of suckers	0
147	35	treatment	Do not move soil or suckers from suspect mats; contact the MAO for confirmation	0
148	35	prevention	Use clean planting material, disinfect tools and avoid moving contaminated soil	0
149	36	treatment	Remove old corms and inspect planting material before replanting	0
150	36	prevention	Use clean suckers and field sanitation; rotate out of heavily infested plots	0
151	37	treatment	Remove rotting plants and improve drainage; confirm with the MAO	0
152	37	prevention	Plant healthy slips or suckers on well-drained beds and avoid waterlogging	0
153	38	treatment	Remove severely affected plants and manage ants and mealybugs with local IPM advice	0
154	38	prevention	Use clean planting material and control weeds and ant movement	0
155	39	treatment	Remove confirmed infected plants promptly and avoid moving them through healthy plots	0
156	39	prevention	Use clean seedlings, remove volunteer papaya and manage weeds that host aphids	0
157	40	treatment	Remove infected fruit and handle harvest carefully	0
158	40	prevention	Keep orchard sanitation and avoid bruising fruit	0
159	41	treatment	Collect and destroy infested and fallen fruit	0
160	41	prevention	Bag fruit where practical and maintain sanitation	0
161	42	treatment	Report suspect trees to the MAO or plant quarantine office for confirmation	0
162	42	prevention	Use certified disease-free seedlings and monitor psyllids	0
163	43	treatment	Avoid handling wet trees and seek local confirmation before pruning or removal	0
164	43	prevention	Use clean planting material, disinfect tools and maintain windbreaks where suitable	0
165	44	treatment	Inspect new flush and conserve natural enemies; report possible greening symptoms	0
166	44	prevention	Use clean seedlings and remove unmanaged citrus hosts near orchards	0
167	45	treatment	Report suspect trees to the MAO for confirmation	0
168	45	prevention	Use certified seedlings and monitor psyllids on new flush	0
169	46	treatment	Avoid handling wet trees and seek local advice before pruning	0
170	46	prevention	Use clean seedlings, disinfect tools and reduce wind injury	0
171	47	treatment	Prune only heavily infested shoots where practical and conserve natural enemies	0
172	47	prevention	Avoid excess nitrogen and monitor new growth	0
173	48	treatment	Remove infected pods and keep them off the soil; prune for airflow	0
174	48	prevention	Harvest regularly, maintain shade and drainage, and remove diseased pods	0
175	49	treatment	Prune affected branches well below visible symptoms and destroy them	0
176	49	prevention	Use clean planting material, prune for airflow and sanitize tools	0
177	50	treatment	Harvest pods frequently and destroy infested pods after opening	0
178	50	prevention	Bag pods where locally practiced and maintain frequent harvest sanitation	0
179	51	treatment	Remove fallen infected leaves and prune for airflow	0
180	51	prevention	Use locally recommended resistant varieties and balanced shade	0
181	52	treatment	Harvest ripe berries completely and collect fallen or leftover berries	0
182	52	prevention	Maintain frequent harvesting and sanitation between seasons	0
183	53	treatment	Remove and destroy bored shoots and fruits during scouting	0
184	53	prevention	Use crop rotation, field sanitation and pheromone or biological control advice from the MAO	0
185	54	treatment	Remove wilted plants with roots and avoid moving contaminated soil	0
186	54	prevention	Use clean seedlings, rotate with non-host crops and improve drainage	0
187	55	treatment	Remove affected fruit and avoid harvesting wet plants	0
188	55	prevention	Use clean seedlings, rotate crops and handle fruit gently	0
189	56	treatment	Remove affected plants and avoid working among wet plants	0
190	56	prevention	Use clean seed, rotate crops and sanitize tools	0
191	57	treatment	Remove affected roots and avoid moving contaminated soil	0
192	57	prevention	Rotate away from brassicas, improve drainage and use tolerant varieties where available	0
193	58	treatment	Hand-pick larvae and conserve parasitoids; ask the MAO about local thresholds	0
194	58	prevention	Rotate crops, remove residues and use insect-proof nursery netting	0
195	59	treatment	Remove infected leaves and avoid overhead irrigation	0
196	59	prevention	Use crop rotation, clean seed and spacing that improves airflow	0
197	60	treatment	Remove severely affected leaves and improve airflow	0
198	60	prevention	Use healthy planting material and avoid wetting foliage late in the day	0
199	61	treatment	Use water sprays or reflective mulch where practical and conserve predators	0
200	61	prevention	Keep plants adequately watered and remove volunteer alliums	0
201	62	treatment	Remove badly affected leaves and improve trellis airflow	0
202	62	prevention	Use wider spacing, avoid overhead irrigation and rotate cucurbit crops	0
203	63	treatment	Remove severely affected leaves and maintain airflow	0
204	63	prevention	Train vines on trellises, rotate crops and avoid excess nitrogen	0
205	64	treatment	Collect and destroy infested and fallen fruit; use bait-trap advice from the MAO	0
206	64	prevention	Bag young fruits where practical and maintain field sanitation	0
207	65	treatment	Remove badly infected leaves and avoid handling wet vines	0
208	65	prevention	Use resistant varieties where available, rotate crops and improve airflow	0
209	66	treatment	Remove infected pods and avoid saving seed from affected plants	0
210	66	prevention	Use clean seed, rotate crops and avoid overhead watering	0
211	67	treatment	Hand-pick webbed flowers and damaged pods; conserve parasitoids	0
212	67	prevention	Rotate crops and remove crop residues after harvest	0
213	68	treatment	Remove affected leaves and improve airflow	0
214	68	prevention	Use trellising, crop rotation and morning irrigation at the base	0
215	69	treatment	Remove badly infected leaves and maintain airflow	0
216	69	prevention	Train vines, avoid excess nitrogen and rotate cucurbits	0
217	70	treatment	Collect and destroy infested fruit promptly	0
218	70	prevention	Bag fruit where practical and maintain field sanitation	0
219	71	treatment	Remove infected fruit and crop residues; avoid working among wet vines	0
220	71	prevention	Rotate crops, use clean seed and avoid overhead irrigation	0
221	72	treatment	Remove affected leaves and improve air movement	0
222	72	prevention	Use crop rotation and water at the base of plants	0
223	73	treatment	Collect and destroy infested fruit	0
224	73	prevention	Bag developing fruit where practical and keep the field clean	0
225	74	treatment	Remove infected fruit and avoid overhead watering	0
226	74	prevention	Use clean seed, rotate crops and harvest carefully	0
227	75	treatment	Remove affected plants and avoid moving soil from the patch	0
228	75	prevention	Use clean transplants, rotate with non-host crops and improve drainage	0
229	76	treatment	Remove heavily infested plant parts and conserve predatory insects	0
230	76	prevention	Use clean transplants, manage weeds and monitor flowers regularly	0
231	77	treatment	Remove severely infected plants and manage whiteflies with local IPM advice	0
232	77	prevention	Use healthy seed, remove volunteer hosts and control weeds	0
233	78	treatment	Remove and destroy bored shoots and pods during scouting	0
234	78	prevention	Rotate crops, remove residues and monitor plants from early growth	0
235	79	treatment	Wash small colonies off plants and conserve lady beetles and other predators	0
236	79	prevention	Avoid excess nitrogen and remove weed hosts	0
237	80	treatment	Remove infected fruit and handle harvest carefully	0
238	80	prevention	Prune for airflow and keep harvest containers clean	0
239	81	treatment	Improve drainage and avoid moving soil from affected trees; seek local diagnosis	0
240	81	prevention	Plant on well-drained sites and use clean nursery stock	0
241	82	treatment	Remove affected leaves and improve canopy airflow	0
242	82	prevention	Train and prune vines for airflow and avoid overhead irrigation	0
243	83	treatment	Remove badly infected plant parts and improve airflow	0
244	83	prevention	Prune and train vines to reduce dense shade	0
245	84	treatment	Remove damaged clusters and fallen berries	0
246	84	prevention	Harvest promptly and keep the vineyard floor clean	0
247	85	treatment	Inspect and destroy beetles and breeding sites where safe and practical	0
248	85	prevention	Remove or properly manage decaying breeding material and monitor young palms	0
249	86	treatment	Keep tools clean and seek MAO confirmation before removing a palm	0
250	86	prevention	Maintain drainage and avoid injuring the crown	0
251	87	treatment	Improve drainage and seek local confirmation before pruning large branches	0
252	87	prevention	Use clean planting material, avoid trunk injury and keep water from ponding around trees	0
253	88	treatment	Remove and destroy bored fruits during regular scouting	0
254	88	prevention	Bag developing fruit where practical and maintain orchard sanitation	0
255	89	treatment	Remove and destroy infested fruits and webbed plant parts	0
256	89	prevention	Bag fruits where practical and keep the tree canopy and orchard floor clean	0
257	90	treatment	Remove rotting fruit and clean harvest tools and storage containers	0
258	90	prevention	Harvest carefully and keep fruit dry, shaded and well ventilated	0
259	91	treatment	Remove severely affected plants and do not use their stems for propagation	0
260	91	prevention	Plant clean cuttings and control volunteer cassava and weed hosts	0
261	92	treatment	Remove infected plants and sanitize tools	0
262	92	prevention	Use clean planting stems and rotate crops	0
263	93	treatment	Remove affected clumps and avoid moving soil or water from the patch	0
264	93	prevention	Plant healthy seed rhizomes, rotate crops and improve drainage	0
265	94	treatment	Remove rotting clumps and improve drainage	0
266	94	prevention	Use clean seed rhizomes and plant on raised, well-drained beds	0
267	95	treatment	Remove infected leaves and crop debris	0
268	95	prevention	Use clean cloves, rotate crops and avoid overhead irrigation	0
269	96	treatment	Monitor leaf folds and conserve predatory insects	0
270	96	prevention	Keep plants adequately watered and remove volunteer alliums	0
271	97	treatment	Remove heavily infected foliage and avoid wetting leaves late in the day	0
272	97	prevention	Use clean seed, rotate crops and maintain airflow	0
273	98	treatment	Remove severely damaged roots and avoid moving infested soil	0
274	98	prevention	Rotate with non-host crops and use clean planting areas	0
275	99	treatment	Remove affected leaves and improve ventilation	0
276	99	prevention	Use healthy seed and seedlings, provide spacing and water early in the day	0
277	100	treatment	Remove rotting leaves and improve drainage	0
278	100	prevention	Use raised beds, spacing and mulch to reduce soil contact	0
\.


--
-- Data for Name: diseases; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.diseases (id, crop_id, name, slug, description, severity, follow_up, created_at, updated_at) FROM stdin;
1	1	Early blight	early-blight	A fungal leaf disease (Alternaria) that starts on older leaves.	moderate	Re-scan the same plants in 5–7 days, compare with this photo and note whether lesions are spreading to new leaves.	2026-12-08 14:19:40	2026-12-08 14:19:40
2	1	Late blight	late-blight	A fast-moving disease (Phytophthora infestans) favoured by cool, wet conditions.	high	Re-scan the same plants in 5–7 days, compare with this photo and note whether lesions are spreading to new leaves.	2026-12-08 14:19:40	2026-12-08 14:19:40
3	1	Leaf mold	leaf-mold	A fungal disease common in humid greenhouses and dense plantings.	low	Re-scan the same plants in 5–7 days, compare with this photo and note whether lesions are spreading to new leaves.	2026-12-08 14:19:40	2026-12-08 14:19:40
4	1	Septoria leaf spot	septoria-leaf-spot	A fungal disease causing many small leaf spots.	moderate	Re-scan the same plants in 5–7 days, compare with this photo and note whether lesions are spreading to new leaves.	2026-12-08 14:19:40	2026-12-08 14:19:40
5	1	Bacterial spot	bacterial-spot	A bacterial disease spread by splashing water and contaminated seed.	moderate	Re-scan the same plants in 5–7 days, compare with this photo and note whether lesions are spreading to new leaves.	2026-12-08 14:19:40	2026-12-08 14:19:40
6	2	Early blight	early-blight	A fungal leaf disease that affects stressed or ageing plants.	moderate	Re-scan the same plants in 5–7 days, compare with this photo and note whether lesions are spreading to new leaves.	2026-12-08 14:19:40	2026-12-08 14:19:40
7	2	Late blight	late-blight	A destructive disease that can destroy a field within days in cool, wet weather.	high	Re-scan the same plants in 5–7 days, compare with this photo and note whether lesions are spreading to new leaves.	2026-12-08 14:19:40	2026-12-08 14:19:40
8	3	Northern leaf blight	northern-leaf-blight	A fungal disease producing long lesions on leaves.	moderate	Re-scan the same plants in 5–7 days, compare with this photo and note whether lesions are spreading to new leaves.	2026-12-08 14:19:40	2026-12-08 14:19:40
9	3	Common rust	common-rust	A fungal disease that forms rust-coloured pustules.	low	Re-scan the same plants in 5–7 days, compare with this photo and note whether lesions are spreading to new leaves.	2026-12-08 14:19:40	2026-12-08 14:19:40
10	3	Gray leaf spot	gray-leaf-spot	A fungal disease causing rectangular leaf lesions.	moderate	Re-scan the same plants in 5–7 days, compare with this photo and note whether lesions are spreading to new leaves.	2026-12-08 14:19:40	2026-12-08 14:19:40
12	4	Rice blast	rice-blast	A fungal disease (Magnaporthe oryzae) that can affect leaves, nodes and panicles.	high	Re-scan the same plants in 5–7 days, compare with this photo and note whether lesions are spreading to new leaves.	2026-12-08 14:19:40	2026-12-08 14:19:40
13	4	Brown spot	brown-spot	A fungal disease linked to poor soil fertility and stress.	moderate	Re-scan the same plants in 5–7 days, compare with this photo and note whether lesions are spreading to new leaves.	2026-12-08 14:19:40	2026-12-08 14:19:40
14	4	Bacterial leaf blight	bacterial-leaf-blight	A bacterial disease (Xanthomonas oryzae) spread by water and wounds.	high	Re-scan the same plants in 5–7 days, compare with this photo and note whether lesions are spreading to new leaves.	2026-12-08 14:19:40	2026-12-08 14:19:40
15	4	Rice bug	rice-bug	A slender, greenish-brown sucking bug (Leptocorisa, also called earhead bug) with a strong odour that feeds on developing grains.	moderate	Check several spots across the field (not just the edge), note how many plants show damage or insects, and re-scan in 5–7 days. Ask your local agricultural technician for the action threshold before deciding to treat.	2026-12-08 14:19:40	2026-12-08 14:19:40
16	4	Stem borer	stem-borer	Moth larvae (for example the yellow stem borer) that tunnel inside rice stems and cut off the flow of water and nutrients.	high	Check several spots across the field (not just the edge), note how many plants show damage or insects, and re-scan in 5–7 days. Ask your local agricultural technician for the action threshold before deciding to treat.	2026-12-08 14:19:40	2026-12-08 14:19:40
17	4	Brown planthopper	brown-planthopper	A small sap-sucking insect (Nilaparvata lugens) that can cause "hopperburn", where patches of plants dry out suddenly.	high	Check several spots across the field (not just the edge), note how many plants show damage or insects, and re-scan in 5–7 days. Ask your local agricultural technician for the action threshold before deciding to treat.	2026-12-08 14:19:40	2026-12-08 14:19:40
18	4	Leaf folder	leaf-folder	Moth larvae (Cnaphalocrocis) that fold rice leaves and scrape the green tissue from inside.	moderate	Check several spots across the field (not just the edge), note how many plants show damage or insects, and re-scan in 5–7 days. Ask your local agricultural technician for the action threshold before deciding to treat.	2026-12-08 14:19:40	2026-12-08 14:19:40
11	3	Corn borer	corn-borer	Asian corn borer (Ostrinia furnacalis) larvae tunnel into corn stalks and may leave frass at entry holes.	high	Inspect several areas of the field and check whether stalk holes, frass, wilting or broken stalks are increasing. Ask your Municipal Agriculture Office for local advice.	2026-12-08 14:19:40	2026-12-08 14:19:40
19	3	Fall armyworm	fall-armyworm	Spodoptera frugiperda larvae feed in the whorl and can damage leaves and growing points.	high	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
20	3	Corn downy mildew	corn-downy-mildew	Peronosclerospora species cause systemic infection, especially in young corn.	high	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
21	3	Corn smut	corn-smut	Ustilago maydis forms galls on corn tissues.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
22	3	Corn earworm	corn-earworm	Helicoverpa armigera larvae feed on silks and developing ears.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
23	4	Sheath blight	sheath-blight	Rhizoctonia solani infects leaf sheaths and can spread into the canopy.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
24	4	Rice tungro	rice-tungro	Rice tungro disease is caused by a virus complex spread mainly by green leafhoppers.	high	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
25	4	False smut	false-smut	Ustilaginoidea virens infects rice florets around flowering.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
26	4	Rice black bug	rice-black-bug	Scotinophara coarctata adults and nymphs feed on rice stems.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
27	4	Rice hispa	rice-hispa	Dicladispa armigera adults and larvae scrape rice leaves.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
28	5	Anthracnose	anthracnose	Colletotrichum species cause blossom, leaf and fruit lesions.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
29	5	Mango scab	mango-scab	Elsinoe mangiferae causes scabby lesions on young tissues.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
30	5	Mango stem-end rot	mango-stem-end-rot	Postharvest fungi can enter through the fruit stem end.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
31	5	Mango fruit fly	mango-fruit-fly	Bactrocera species larvae develop inside fruit.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
32	5	Mango leafhopper	mango-leafhopper	Idioscopus species feed on panicles and young shoots.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
33	6	Black sigatoka	black-sigatoka	Pseudocercospora fijiensis causes a damaging leaf spot disease.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
34	6	Banana bunchy top	banana-bunchy-top	Banana bunchy top virus is spread by banana aphids and infected planting material.	high	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
35	6	Fusarium wilt of banana	fusarium-wilt-of-banana	Fusarium oxysporum f. sp. cubense causes vascular wilt.	high	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
36	6	Banana corm weevil	banana-corm-weevil	Cosmopolites sordidus larvae tunnel through the corm.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
37	7	Pineapple heart and root rot	pineapple-heart-and-root-rot	Phytophthora species cause rot of the growing point and roots.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
38	7	Pineapple mealybug wilt	pineapple-mealybug-wilt	Pineapple mealybug wilt-associated viruses are spread by mealybugs.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
39	8	Papaya ringspot	papaya-ringspot	Papaya ringspot virus is transmitted by aphids.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
40	8	Papaya anthracnose	papaya-anthracnose	Colletotrichum species cause fruit infection, often evident during ripening.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
41	8	Papaya fruit fly	papaya-fruit-fly	Toxotrypana curvicauda and related fruit flies lay eggs in developing fruit.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
42	9	Citrus greening	citrus-greening	Candidatus Liberibacter species cause huanglongbing and are spread by Asian citrus psyllids.	high	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
43	9	Citrus canker	citrus-canker	Xanthomonas citri causes a contagious bacterial disease.	high	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
44	9	Citrus psyllid	citrus-psyllid	Diaphorina citri feeds on young citrus flush and vectors citrus greening.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
45	10	Citrus greening	citrus-greening	Candidatus Liberibacter species cause huanglongbing and are spread by Asian citrus psyllids.	high	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
46	10	Citrus canker	citrus-canker	Xanthomonas citri causes a contagious bacterial disease.	high	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
47	10	Citrus aphid	citrus-aphid	Aphis species feed on young citrus shoots and can transmit viruses.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
48	11	Cacao black pod	cacao-black-pod	Phytophthora species cause pod rot.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
49	11	Cacao vascular streak dieback	cacao-vascular-streak-dieback	Ceratobasidium theobromae causes vascular streak dieback.	high	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
50	11	Cacao pod borer	cacao-pod-borer	Conopomorpha cramerella larvae develop inside cacao pods.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
51	12	Coffee leaf rust	coffee-leaf-rust	Hemileia vastatrix causes rust disease on coffee leaves.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
52	12	Coffee berry borer	coffee-berry-borer	Hypothenemus hampei adults bore into coffee berries and seeds.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
53	13	Eggplant fruit and shoot borer	eggplant-fruit-and-shoot-borer	Leucinodes orbonalis larvae tunnel into shoots and fruits.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:40	2026-12-08 14:19:40
54	13	Bacterial wilt	bacterial-wilt	Ralstonia solanacearum causes vascular wilt in solanaceous crops.	high	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
55	13	Eggplant anthracnose	eggplant-anthracnose	Colletotrichum species cause fruit lesions.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
56	14	Black rot	black-rot	Xanthomonas campestris pv. campestris causes a bacterial disease of brassicas.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
57	14	Clubroot	clubroot	Plasmodiophora brassicae causes swollen roots and poor water uptake.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
58	14	Diamondback moth	diamondback-moth	Plutella xylostella larvae feed on cabbage leaves.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
59	15	Purple blotch	purple-blotch	Alternaria porri causes leaf and scape lesions.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
60	15	Onion downy mildew	onion-downy-mildew	Peronospora destructor infects onion leaves.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
61	15	Onion thrips	onion-thrips	Thrips tabaci rasp leaves and remove plant sap.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
62	16	Downy mildew	downy-mildew	Pseudoperonospora cubensis infects cucurbit leaves.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
63	16	Powdery mildew	powdery-mildew	Podosphaera and related fungi cause powdery mildew.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
64	16	Melon fruit fly	melon-fruit-fly	Zeugodacus species larvae develop inside cucurbit fruits.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
65	17	Bean rust	bean-rust	Uromyces appendiculatus causes rust pustules on beans.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
66	17	Bean anthracnose	bean-anthracnose	Colletotrichum lindemuthianum causes lesions on beans.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
67	17	Bean pod borer	bean-pod-borer	Maruca vitrata larvae feed on flowers and bore into pods.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
68	18	Cucumber downy mildew	cucumber-downy-mildew	Pseudoperonospora cubensis infects cucurbit leaves.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
69	18	Cucumber powdery mildew	cucumber-powdery-mildew	Podosphaera xanthii and related fungi cause powdery mildew.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
70	18	Cucumber fruit fly	cucumber-fruit-fly	Zeugodacus and Bactrocera species larvae tunnel inside fruit.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
71	19	Watermelon anthracnose	watermelon-anthracnose	Colletotrichum orbiculare causes leaf, stem and fruit lesions.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
72	19	Watermelon downy mildew	watermelon-downy-mildew	Pseudoperonospora cubensis infects leaves.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
73	19	Watermelon fruit fly	watermelon-fruit-fly	Zeugodacus species larvae feed inside fruit.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
74	20	Pepper anthracnose	pepper-anthracnose	Colletotrichum species cause fruit rot.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
75	20	Pepper bacterial wilt	pepper-bacterial-wilt	Ralstonia solanacearum causes vascular wilt.	high	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
76	20	Pepper thrips	pepper-thrips	Thrips species rasp leaves, flowers and fruit.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
77	21	Okra yellow vein mosaic	okra-yellow-vein-mosaic	Begomovirus infection is spread by whiteflies.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
78	21	Okra fruit and shoot borer	okra-fruit-and-shoot-borer	Earias species larvae bore into shoots and pods.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
79	21	Okra aphid	okra-aphid	Aphis gossypii and related aphids suck sap from tender growth.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
80	22	Avocado anthracnose	avocado-anthracnose	Colletotrichum species cause fruit decay.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
81	22	Avocado root rot	avocado-root-rot	Phytophthora cinnamomi damages feeder roots.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
82	23	Grape downy mildew	grape-downy-mildew	Plasmopara viticola infects grape leaves and clusters.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
83	23	Grape powdery mildew	grape-powdery-mildew	Erysiphe necator infects leaves, shoots and berries.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
84	23	Grape fruit fly	grape-fruit-fly	Fruit fly larvae can develop in damaged or ripening berries.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
85	24	Coconut rhinoceros beetle	coconut-rhinoceros-beetle	Oryctes rhinoceros adults bore into the crown and feed on unopened fronds.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
86	24	Coconut bud rot	coconut-bud-rot	Phytophthora palmivora can rot the growing bud.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
87	25	Durian Phytophthora canker	durian-phytophthora-canker	Phytophthora palmivora causes trunk, branch and fruit infections.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
88	25	Durian fruit borer	durian-fruit-borer	Conogethes punctiferalis larvae bore into flowers and fruits.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
89	26	Jackfruit fruit borer	jackfruit-fruit-borer	Glyphodes caesalis larvae feed on flowers and developing fruits.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
90	26	Jackfruit fruit rot	jackfruit-fruit-rot	Several fungi can cause postharvest fruit rot.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
91	27	Cassava mosaic disease	cassava-mosaic-disease	Cassava mosaic begomoviruses are spread by whiteflies and infected cuttings.	high	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
92	27	Cassava bacterial blight	cassava-bacterial-blight	Xanthomonas phaseoli pv. manihotis causes bacterial leaf and stem infection.	high	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
93	28	Ginger bacterial wilt	ginger-bacterial-wilt	Ralstonia solanacearum causes bacterial wilt and rhizome decay.	high	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
94	28	Ginger rhizome rot	ginger-rhizome-rot	Pythium and related soilborne pathogens rot ginger rhizomes.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
95	29	Garlic purple blotch	garlic-purple-blotch	Alternaria porri causes leaf lesions on garlic and other Allium crops.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
96	29	Garlic thrips	garlic-thrips	Thrips tabaci rasp leaves and suck plant sap.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
97	30	Carrot leaf blight	carrot-leaf-blight	Alternaria and Cercospora species cause leaf blight.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
98	30	Carrot root-knot nematode	carrot-root-knot-nematode	Meloidogyne species damage roots and reduce water and nutrient uptake.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
99	31	Lettuce downy mildew	lettuce-downy-mildew	Bremia lactucae infects lettuce leaves.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
100	31	Lettuce bottom rot	lettuce-bottom-rot	Rhizoctonia solani infects lower leaves touching moist soil.	moderate	Inspect several plants across the field and contact your Municipal Agriculture Office if symptoms spread or the cause is uncertain.	2026-12-08 14:19:41	2026-12-08 14:19:41
\.


--
-- Data for Name: failed_jobs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.failed_jobs (id, uuid, connection, queue, payload, exception, failed_at) FROM stdin;
\.


--
-- Data for Name: fpa_pesticides; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.fpa_pesticides (id, company, active_ingredient, product_name, concentration, formulation_type, use_type, toxicity_category, registration_no, expiry_date, mode_of_entry, crops, target_pests, recommended_rate, mrl, phi, re_entry_period, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: job_batches; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.job_batches (id, name, total_jobs, pending_jobs, failed_jobs, failed_job_ids, options, cancelled_at, created_at, finished_at) FROM stdin;
\.


--
-- Data for Name: jobs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.jobs (id, queue, payload, attempts, reserved_at, available_at, created_at) FROM stdin;
\.


--
-- Data for Name: migrations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.migrations (id, migration, batch) FROM stdin;
1	0001_01_01_000000_create_users_table	1
2	0001_01_01_000001_create_cache_table	1
3	0001_01_01_000002_create_jobs_table	1
4	0001_01_01_000003_create_personal_access_tokens_table	1
5	2026_10_25_000001_add_role_to_users_table	1
6	2026_10_25_000002_create_user_profiles_table	1
7	2026_10_25_000003_create_crops_and_diseases_tables	1
8	2026_10_25_000004_create_storage_tables	1
9	2026_10_25_000005_create_scans_tables	1
10	2026_10_25_000006_create_advisories_table	1
11	2026_10_25_000007_create_operations_tables	1
12	2026_11_02_000001_add_google_id_to_users_table	1
13	2026_11_30_144142_create_fpa_pesticides_table	1
14	2026_11_30_150000_add_fpa_treatments_to_scan_results_table	1
15	2026_12_01_000001_add_fpa_search_indexes	1
\.


--
-- Data for Name: password_reset_tokens; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.password_reset_tokens (email, token, created_at) FROM stdin;
\.


--
-- Data for Name: pending_operations; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pending_operations (id, uuid, user_id, type, idempotency_key, payload, status, attempts, last_error, available_at, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: personal_access_tokens; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.personal_access_tokens (id, tokenable_type, tokenable_id, name, token, abilities, last_used_at, expires_at, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: scan_results; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.scan_results (id, scan_id, disease_id, crop_id, predicted_label, crop_label, is_healthy, confidence, provider, model, latency_ms, recommendations, alternatives, created_at, updated_at, fpa_treatments) FROM stdin;
\.


--
-- Data for Name: scans; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.scans (id, uuid, user_id, crop_id, stored_file_id, idempotency_key, status, failure_category, failure_message, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: storage_quotas; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.storage_quotas (id, user_id, quota_bytes, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: storage_usage; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.storage_usage (id, user_id, used_bytes, reserved_bytes, file_count, last_reconciled_at, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: stored_file_replicas; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.stored_file_replicas (id, stored_file_id, provider, object_key, status, verified_at, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: stored_files; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.stored_files (id, uuid, user_id, object_key, mime, size_bytes, sha256, width, height, status, failure_reason, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: system_health_checks; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.system_health_checks (id, service, status, latency_ms, message, details, checked_at) FROM stdin;
\.


--
-- Data for Name: user_profiles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_profiles (id, user_id, phone, farm_name, location, farm_size_ha, main_crops, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, name, email, email_verified_at, password, remember_token, created_at, updated_at, role, is_active, google_id) FROM stdin;
\.


--
-- Name: advisories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.advisories_id_seq', 4, true);


--
-- Name: ai_provider_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.ai_provider_logs_id_seq', 1, false);


--
-- Name: audit_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.audit_logs_id_seq', 1, false);


--
-- Name: crops_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.crops_id_seq', 31, true);


--
-- Name: disease_symptoms_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.disease_symptoms_id_seq', 356, true);


--
-- Name: disease_treatments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.disease_treatments_id_seq', 278, true);


--
-- Name: diseases_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.diseases_id_seq', 100, true);


--
-- Name: failed_jobs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.failed_jobs_id_seq', 1, false);


--
-- Name: fpa_pesticides_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.fpa_pesticides_id_seq', 1, false);


--
-- Name: jobs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.jobs_id_seq', 1, false);


--
-- Name: migrations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.migrations_id_seq', 15, true);


--
-- Name: pending_operations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pending_operations_id_seq', 1, false);


--
-- Name: personal_access_tokens_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.personal_access_tokens_id_seq', 1, false);


--
-- Name: scan_results_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.scan_results_id_seq', 1, false);


--
-- Name: scans_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.scans_id_seq', 1, false);


--
-- Name: storage_quotas_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.storage_quotas_id_seq', 1, false);


--
-- Name: storage_usage_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.storage_usage_id_seq', 1, false);


--
-- Name: stored_file_replicas_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.stored_file_replicas_id_seq', 1, false);


--
-- Name: stored_files_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.stored_files_id_seq', 1, false);


--
-- Name: system_health_checks_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.system_health_checks_id_seq', 1, false);


--
-- Name: user_profiles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.user_profiles_id_seq', 1, false);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 1, false);


--
-- Name: advisories advisories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.advisories
    ADD CONSTRAINT advisories_pkey PRIMARY KEY (id);


--
-- Name: ai_provider_logs ai_provider_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_provider_logs
    ADD CONSTRAINT ai_provider_logs_pkey PRIMARY KEY (id);


--
-- Name: app_settings app_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.app_settings
    ADD CONSTRAINT app_settings_pkey PRIMARY KEY (key);


--
-- Name: audit_logs audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_pkey PRIMARY KEY (id);


--
-- Name: cache_locks cache_locks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cache_locks
    ADD CONSTRAINT cache_locks_pkey PRIMARY KEY (key);


--
-- Name: cache cache_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cache
    ADD CONSTRAINT cache_pkey PRIMARY KEY (key);


--
-- Name: crops crops_name_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.crops
    ADD CONSTRAINT crops_name_unique UNIQUE (name);


--
-- Name: crops crops_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.crops
    ADD CONSTRAINT crops_pkey PRIMARY KEY (id);


--
-- Name: crops crops_slug_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.crops
    ADD CONSTRAINT crops_slug_unique UNIQUE (slug);


--
-- Name: disease_symptoms disease_symptoms_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.disease_symptoms
    ADD CONSTRAINT disease_symptoms_pkey PRIMARY KEY (id);


--
-- Name: disease_treatments disease_treatments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.disease_treatments
    ADD CONSTRAINT disease_treatments_pkey PRIMARY KEY (id);


--
-- Name: diseases diseases_crop_id_slug_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diseases
    ADD CONSTRAINT diseases_crop_id_slug_unique UNIQUE (crop_id, slug);


--
-- Name: diseases diseases_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diseases
    ADD CONSTRAINT diseases_pkey PRIMARY KEY (id);


--
-- Name: failed_jobs failed_jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.failed_jobs
    ADD CONSTRAINT failed_jobs_pkey PRIMARY KEY (id);


--
-- Name: failed_jobs failed_jobs_uuid_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.failed_jobs
    ADD CONSTRAINT failed_jobs_uuid_unique UNIQUE (uuid);


--
-- Name: fpa_pesticides fpa_pesticides_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fpa_pesticides
    ADD CONSTRAINT fpa_pesticides_pkey PRIMARY KEY (id);


--
-- Name: job_batches job_batches_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_batches
    ADD CONSTRAINT job_batches_pkey PRIMARY KEY (id);


--
-- Name: jobs jobs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jobs
    ADD CONSTRAINT jobs_pkey PRIMARY KEY (id);


--
-- Name: migrations migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.migrations
    ADD CONSTRAINT migrations_pkey PRIMARY KEY (id);


--
-- Name: password_reset_tokens password_reset_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.password_reset_tokens
    ADD CONSTRAINT password_reset_tokens_pkey PRIMARY KEY (email);


--
-- Name: pending_operations pending_operations_idempotency_key_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pending_operations
    ADD CONSTRAINT pending_operations_idempotency_key_unique UNIQUE (idempotency_key);


--
-- Name: pending_operations pending_operations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pending_operations
    ADD CONSTRAINT pending_operations_pkey PRIMARY KEY (id);


--
-- Name: pending_operations pending_operations_uuid_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pending_operations
    ADD CONSTRAINT pending_operations_uuid_unique UNIQUE (uuid);


--
-- Name: personal_access_tokens personal_access_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.personal_access_tokens
    ADD CONSTRAINT personal_access_tokens_pkey PRIMARY KEY (id);


--
-- Name: personal_access_tokens personal_access_tokens_token_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.personal_access_tokens
    ADD CONSTRAINT personal_access_tokens_token_unique UNIQUE (token);


--
-- Name: scan_results scan_results_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scan_results
    ADD CONSTRAINT scan_results_pkey PRIMARY KEY (id);


--
-- Name: scan_results scan_results_scan_id_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scan_results
    ADD CONSTRAINT scan_results_scan_id_unique UNIQUE (scan_id);


--
-- Name: scans scans_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scans
    ADD CONSTRAINT scans_pkey PRIMARY KEY (id);


--
-- Name: scans scans_user_id_idempotency_key_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scans
    ADD CONSTRAINT scans_user_id_idempotency_key_unique UNIQUE (user_id, idempotency_key);


--
-- Name: scans scans_uuid_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scans
    ADD CONSTRAINT scans_uuid_unique UNIQUE (uuid);


--
-- Name: storage_quotas storage_quotas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.storage_quotas
    ADD CONSTRAINT storage_quotas_pkey PRIMARY KEY (id);


--
-- Name: storage_quotas storage_quotas_user_id_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.storage_quotas
    ADD CONSTRAINT storage_quotas_user_id_unique UNIQUE (user_id);


--
-- Name: storage_usage storage_usage_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.storage_usage
    ADD CONSTRAINT storage_usage_pkey PRIMARY KEY (id);


--
-- Name: storage_usage storage_usage_user_id_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.storage_usage
    ADD CONSTRAINT storage_usage_user_id_unique UNIQUE (user_id);


--
-- Name: stored_file_replicas stored_file_replicas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stored_file_replicas
    ADD CONSTRAINT stored_file_replicas_pkey PRIMARY KEY (id);


--
-- Name: stored_file_replicas stored_file_replicas_stored_file_id_provider_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stored_file_replicas
    ADD CONSTRAINT stored_file_replicas_stored_file_id_provider_unique UNIQUE (stored_file_id, provider);


--
-- Name: stored_files stored_files_object_key_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stored_files
    ADD CONSTRAINT stored_files_object_key_unique UNIQUE (object_key);


--
-- Name: stored_files stored_files_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stored_files
    ADD CONSTRAINT stored_files_pkey PRIMARY KEY (id);


--
-- Name: stored_files stored_files_uuid_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stored_files
    ADD CONSTRAINT stored_files_uuid_unique UNIQUE (uuid);


--
-- Name: system_health_checks system_health_checks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_health_checks
    ADD CONSTRAINT system_health_checks_pkey PRIMARY KEY (id);


--
-- Name: user_profiles user_profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_profiles
    ADD CONSTRAINT user_profiles_pkey PRIMARY KEY (id);


--
-- Name: user_profiles user_profiles_user_id_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_profiles
    ADD CONSTRAINT user_profiles_user_id_unique UNIQUE (user_id);


--
-- Name: users users_email_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_unique UNIQUE (email);


--
-- Name: users users_google_id_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_google_id_unique UNIQUE (google_id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: advisories_category_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX advisories_category_index ON public.advisories USING btree (category);


--
-- Name: advisories_is_published_published_at_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX advisories_is_published_published_at_index ON public.advisories USING btree (is_published, published_at);


--
-- Name: ai_provider_logs_created_at_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ai_provider_logs_created_at_index ON public.ai_provider_logs USING btree (created_at);


--
-- Name: ai_provider_logs_provider_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ai_provider_logs_provider_index ON public.ai_provider_logs USING btree (provider);


--
-- Name: audit_logs_action_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_logs_action_index ON public.audit_logs USING btree (action);


--
-- Name: audit_logs_created_at_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_logs_created_at_index ON public.audit_logs USING btree (created_at);


--
-- Name: disease_symptoms_disease_id_kind_position_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX disease_symptoms_disease_id_kind_position_index ON public.disease_symptoms USING btree (disease_id, kind, "position");


--
-- Name: disease_treatments_disease_id_kind_position_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX disease_treatments_disease_id_kind_position_index ON public.disease_treatments USING btree (disease_id, kind, "position");


--
-- Name: diseases_slug_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX diseases_slug_index ON public.diseases USING btree (slug);


--
-- Name: fpa_pesticides_active_ingredient_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX fpa_pesticides_active_ingredient_index ON public.fpa_pesticides USING btree (active_ingredient);


--
-- Name: fpa_pesticides_crops_trgm_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX fpa_pesticides_crops_trgm_idx ON public.fpa_pesticides USING gin (crops public.gin_trgm_ops);


--
-- Name: fpa_pesticides_product_name_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX fpa_pesticides_product_name_index ON public.fpa_pesticides USING btree (product_name);


--
-- Name: fpa_pesticides_target_pests_trgm_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX fpa_pesticides_target_pests_trgm_idx ON public.fpa_pesticides USING gin (target_pests public.gin_trgm_ops);


--
-- Name: fpa_pesticides_use_type_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX fpa_pesticides_use_type_index ON public.fpa_pesticides USING btree (use_type);


--
-- Name: jobs_queue_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX jobs_queue_index ON public.jobs USING btree (queue);


--
-- Name: pending_operations_status_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pending_operations_status_index ON public.pending_operations USING btree (status);


--
-- Name: pending_operations_type_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX pending_operations_type_index ON public.pending_operations USING btree (type);


--
-- Name: personal_access_tokens_expires_at_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX personal_access_tokens_expires_at_index ON public.personal_access_tokens USING btree (expires_at);


--
-- Name: personal_access_tokens_tokenable_type_tokenable_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX personal_access_tokens_tokenable_type_tokenable_id_index ON public.personal_access_tokens USING btree (tokenable_type, tokenable_id);


--
-- Name: scan_results_disease_id_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX scan_results_disease_id_index ON public.scan_results USING btree (disease_id);


--
-- Name: scans_status_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX scans_status_index ON public.scans USING btree (status);


--
-- Name: scans_user_id_created_at_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX scans_user_id_created_at_index ON public.scans USING btree (user_id, created_at);


--
-- Name: stored_file_replicas_provider_status_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX stored_file_replicas_provider_status_index ON public.stored_file_replicas USING btree (provider, status);


--
-- Name: stored_files_status_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX stored_files_status_index ON public.stored_files USING btree (status);


--
-- Name: stored_files_user_id_status_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX stored_files_user_id_status_index ON public.stored_files USING btree (user_id, status);


--
-- Name: system_health_checks_checked_at_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX system_health_checks_checked_at_index ON public.system_health_checks USING btree (checked_at);


--
-- Name: system_health_checks_service_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX system_health_checks_service_index ON public.system_health_checks USING btree (service);


--
-- Name: users_role_index; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX users_role_index ON public.users USING btree (role);


--
-- Name: advisories advisories_author_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.advisories
    ADD CONSTRAINT advisories_author_id_foreign FOREIGN KEY (author_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: ai_provider_logs ai_provider_logs_scan_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_provider_logs
    ADD CONSTRAINT ai_provider_logs_scan_id_foreign FOREIGN KEY (scan_id) REFERENCES public.scans(id) ON DELETE SET NULL;


--
-- Name: ai_provider_logs ai_provider_logs_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_provider_logs
    ADD CONSTRAINT ai_provider_logs_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: audit_logs audit_logs_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: disease_symptoms disease_symptoms_disease_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.disease_symptoms
    ADD CONSTRAINT disease_symptoms_disease_id_foreign FOREIGN KEY (disease_id) REFERENCES public.diseases(id) ON DELETE CASCADE;


--
-- Name: disease_treatments disease_treatments_disease_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.disease_treatments
    ADD CONSTRAINT disease_treatments_disease_id_foreign FOREIGN KEY (disease_id) REFERENCES public.diseases(id) ON DELETE CASCADE;


--
-- Name: diseases diseases_crop_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.diseases
    ADD CONSTRAINT diseases_crop_id_foreign FOREIGN KEY (crop_id) REFERENCES public.crops(id) ON DELETE RESTRICT;


--
-- Name: pending_operations pending_operations_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pending_operations
    ADD CONSTRAINT pending_operations_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: scan_results scan_results_crop_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scan_results
    ADD CONSTRAINT scan_results_crop_id_foreign FOREIGN KEY (crop_id) REFERENCES public.crops(id) ON DELETE SET NULL;


--
-- Name: scan_results scan_results_disease_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scan_results
    ADD CONSTRAINT scan_results_disease_id_foreign FOREIGN KEY (disease_id) REFERENCES public.diseases(id) ON DELETE SET NULL;


--
-- Name: scan_results scan_results_scan_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scan_results
    ADD CONSTRAINT scan_results_scan_id_foreign FOREIGN KEY (scan_id) REFERENCES public.scans(id) ON DELETE CASCADE;


--
-- Name: scans scans_crop_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scans
    ADD CONSTRAINT scans_crop_id_foreign FOREIGN KEY (crop_id) REFERENCES public.crops(id) ON DELETE SET NULL;


--
-- Name: scans scans_stored_file_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scans
    ADD CONSTRAINT scans_stored_file_id_foreign FOREIGN KEY (stored_file_id) REFERENCES public.stored_files(id) ON DELETE SET NULL;


--
-- Name: scans scans_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scans
    ADD CONSTRAINT scans_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: storage_quotas storage_quotas_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.storage_quotas
    ADD CONSTRAINT storage_quotas_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: storage_usage storage_usage_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.storage_usage
    ADD CONSTRAINT storage_usage_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: stored_file_replicas stored_file_replicas_stored_file_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stored_file_replicas
    ADD CONSTRAINT stored_file_replicas_stored_file_id_foreign FOREIGN KEY (stored_file_id) REFERENCES public.stored_files(id) ON DELETE CASCADE;


--
-- Name: stored_files stored_files_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stored_files
    ADD CONSTRAINT stored_files_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_profiles user_profiles_user_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_profiles
    ADD CONSTRAINT user_profiles_user_id_foreign FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict PlHw6RRSFiCIwB2VSHtsygxzeGmRhXoGkBJUhdOkFbiqKwPMleSweUDRicsuKUn

