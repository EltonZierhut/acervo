SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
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


--
-- Name: immutable_array_to_string(text[], text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.immutable_array_to_string(text[], text) RETURNS text
    LANGUAGE sql IMMUTABLE PARALLEL SAFE
    AS $_$ SELECT array_to_string($1, $2) $_$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: ar_internal_metadata; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ar_internal_metadata (
    key character varying NOT NULL,
    value character varying,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: brag_entries; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.brag_entries (
    id bigint NOT NULL,
    title character varying NOT NULL,
    achieved_on date NOT NULL,
    description text,
    category character varying,
    tags character varying[] DEFAULT '{}'::character varying[] NOT NULL,
    impact text,
    metrics text,
    evidence_links character varying[] DEFAULT '{}'::character varying[] NOT NULL,
    project character varying,
    tags_text text GENERATED ALWAYS AS (public.immutable_array_to_string((tags)::text[], ' '::text)) STORED,
    searchable tsvector GENERATED ALWAYS AS (((((((setweight(to_tsvector('simple'::regconfig, (COALESCE(title, ''::character varying))::text), 'A'::"char") || setweight(to_tsvector('simple'::regconfig, public.immutable_array_to_string((tags)::text[], ' '::text)), 'A'::"char")) || setweight(to_tsvector('simple'::regconfig, (COALESCE(category, ''::character varying))::text), 'B'::"char")) || setweight(to_tsvector('simple'::regconfig, (COALESCE(project, ''::character varying))::text), 'B'::"char")) || setweight(to_tsvector('simple'::regconfig, COALESCE(description, ''::text)), 'C'::"char")) || setweight(to_tsvector('simple'::regconfig, COALESCE(impact, ''::text)), 'C'::"char")) || setweight(to_tsvector('simple'::regconfig, COALESCE(metrics, ''::text)), 'C'::"char"))) STORED,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: brag_entries_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.brag_entries_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: brag_entries_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.brag_entries_id_seq OWNED BY public.brag_entries.id;


--
-- Name: codes_snippets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.codes_snippets (
    id bigint NOT NULL,
    title character varying,
    description text,
    language character varying,
    content text NOT NULL,
    tags character varying[] DEFAULT '{}'::character varying[] NOT NULL,
    searchable tsvector GENERATED ALWAYS AS (((((setweight(to_tsvector('simple'::regconfig, (COALESCE(title, ''::character varying))::text), 'A'::"char") || setweight(to_tsvector('simple'::regconfig, public.immutable_array_to_string((tags)::text[], ' '::text)), 'A'::"char")) || setweight(to_tsvector('simple'::regconfig, (COALESCE(language, ''::character varying))::text), 'B'::"char")) || setweight(to_tsvector('simple'::regconfig, COALESCE(description, ''::text)), 'B'::"char")) || setweight(to_tsvector('simple'::regconfig, COALESCE(content, ''::text)), 'C'::"char"))) STORED,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    tags_text text GENERATED ALWAYS AS (public.immutable_array_to_string((tags)::text[], ' '::text)) STORED
);


--
-- Name: codes_snippets_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.codes_snippets_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: codes_snippets_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.codes_snippets_id_seq OWNED BY public.codes_snippets.id;


--
-- Name: flashcards_cards; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.flashcards_cards (
    id bigint NOT NULL,
    note_id bigint NOT NULL,
    ordinal integer DEFAULT 0 NOT NULL,
    state character varying DEFAULT 'new'::character varying NOT NULL,
    due_at timestamp(6) without time zone,
    interval_days integer DEFAULT 0 NOT NULL,
    ease integer DEFAULT 2500 NOT NULL,
    step_index integer DEFAULT 0 NOT NULL,
    reps integer DEFAULT 0 NOT NULL,
    lapses integer DEFAULT 0 NOT NULL,
    last_reviewed_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    CONSTRAINT flashcards_cards_ordinal_valid CHECK ((ordinal = ANY (ARRAY[0, 1]))),
    CONSTRAINT flashcards_cards_state_valid CHECK (((state)::text = ANY ((ARRAY['new'::character varying, 'learning'::character varying, 'review'::character varying, 'relearning'::character varying])::text[])))
);


--
-- Name: flashcards_cards_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.flashcards_cards_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: flashcards_cards_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.flashcards_cards_id_seq OWNED BY public.flashcards_cards.id;


--
-- Name: flashcards_decks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.flashcards_decks (
    id bigint NOT NULL,
    name character varying NOT NULL,
    description text,
    new_per_day integer DEFAULT 20 NOT NULL,
    reviews_per_day integer DEFAULT 200 NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    CONSTRAINT flashcards_decks_new_per_day_range CHECK (((new_per_day >= 0) AND (new_per_day <= 9999))),
    CONSTRAINT flashcards_decks_reviews_per_day_range CHECK (((reviews_per_day >= 0) AND (reviews_per_day <= 9999)))
);


--
-- Name: flashcards_decks_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.flashcards_decks_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: flashcards_decks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.flashcards_decks_id_seq OWNED BY public.flashcards_decks.id;


--
-- Name: flashcards_notes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.flashcards_notes (
    id bigint NOT NULL,
    deck_id bigint NOT NULL,
    note_type character varying DEFAULT 'basic'::character varying NOT NULL,
    front text NOT NULL,
    back text NOT NULL,
    tags character varying[] DEFAULT '{}'::character varying[] NOT NULL,
    suspended boolean DEFAULT false NOT NULL,
    tags_text text GENERATED ALWAYS AS (public.immutable_array_to_string((tags)::text[], ' '::text)) STORED,
    searchable tsvector GENERATED ALWAYS AS (((setweight(to_tsvector('simple'::regconfig, COALESCE(front, ''::text)), 'A'::"char") || setweight(to_tsvector('simple'::regconfig, public.immutable_array_to_string((tags)::text[], ' '::text)), 'A'::"char")) || setweight(to_tsvector('simple'::regconfig, COALESCE(back, ''::text)), 'B'::"char"))) STORED,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    CONSTRAINT flashcards_notes_note_type_valid CHECK (((note_type)::text = ANY ((ARRAY['basic'::character varying, 'basic_reversed'::character varying])::text[])))
);


--
-- Name: flashcards_notes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.flashcards_notes_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: flashcards_notes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.flashcards_notes_id_seq OWNED BY public.flashcards_notes.id;


--
-- Name: flashcards_reviews; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.flashcards_reviews (
    id bigint NOT NULL,
    card_id bigint NOT NULL,
    rating integer NOT NULL,
    state_before character varying NOT NULL,
    interval_before integer DEFAULT 0 NOT NULL,
    interval_after integer DEFAULT 0 NOT NULL,
    ease_after integer NOT NULL,
    duration_ms integer,
    reviewed_at timestamp(6) without time zone NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    CONSTRAINT flashcards_reviews_rating_range CHECK (((rating >= 1) AND (rating <= 4)))
);


--
-- Name: flashcards_reviews_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.flashcards_reviews_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: flashcards_reviews_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.flashcards_reviews_id_seq OWNED BY public.flashcards_reviews.id;


--
-- Name: initiatives_contexts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.initiatives_contexts (
    id bigint NOT NULL,
    name character varying NOT NULL,
    color character varying DEFAULT '#6b7380'::character varying NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: initiatives_contexts_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.initiatives_contexts_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: initiatives_contexts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.initiatives_contexts_id_seq OWNED BY public.initiatives_contexts.id;


--
-- Name: initiatives_executors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.initiatives_executors (
    id bigint NOT NULL,
    token_digest character varying NOT NULL,
    last_seen_at timestamp(6) without time zone,
    version character varying,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: initiatives_executors_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.initiatives_executors_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: initiatives_executors_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.initiatives_executors_id_seq OWNED BY public.initiatives_executors.id;


--
-- Name: initiatives_initiatives; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.initiatives_initiatives (
    id bigint NOT NULL,
    context_id bigint,
    name character varying NOT NULL,
    description text,
    status character varying DEFAULT 'planned'::character varying NOT NULL,
    priority character varying DEFAULT 'medium'::character varying NOT NULL,
    starts_on date,
    due_on date,
    tags character varying[] DEFAULT '{}'::character varying[] NOT NULL,
    sections character varying[] DEFAULT '{tasks,milestones}'::character varying[] NOT NULL,
    tags_text text GENERATED ALWAYS AS (public.immutable_array_to_string((tags)::text[], ' '::text)) STORED,
    searchable tsvector GENERATED ALWAYS AS (((setweight(to_tsvector('simple'::regconfig, (COALESCE(name, ''::character varying))::text), 'A'::"char") || setweight(to_tsvector('simple'::regconfig, public.immutable_array_to_string((tags)::text[], ' '::text)), 'A'::"char")) || setweight(to_tsvector('simple'::regconfig, COALESCE(description, ''::text)), 'B'::"char"))) STORED,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    github_repository character varying,
    repository_status character varying DEFAULT 'unverified'::character varying NOT NULL,
    repository_error text,
    repository_checked_at timestamp(6) without time zone,
    last_task_number integer DEFAULT 0 NOT NULL,
    CONSTRAINT initiatives_dates_check CHECK (((due_on IS NULL) OR (starts_on IS NULL) OR (due_on >= starts_on))),
    CONSTRAINT initiatives_initiatives_repository_status_check CHECK (((repository_status)::text = ANY (ARRAY[('unverified'::character varying)::text, ('valid'::character varying)::text, ('invalid'::character varying)::text]))),
    CONSTRAINT initiatives_priority_check CHECK (((priority)::text = ANY (ARRAY[('low'::character varying)::text, ('medium'::character varying)::text, ('high'::character varying)::text]))),
    CONSTRAINT initiatives_status_check CHECK (((status)::text = ANY (ARRAY[('idea'::character varying)::text, ('planned'::character varying)::text, ('active'::character varying)::text, ('paused'::character varying)::text, ('done'::character varying)::text])))
);


--
-- Name: initiatives_initiatives_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.initiatives_initiatives_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: initiatives_initiatives_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.initiatives_initiatives_id_seq OWNED BY public.initiatives_initiatives.id;


--
-- Name: initiatives_milestones; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.initiatives_milestones (
    id bigint NOT NULL,
    initiative_id bigint NOT NULL,
    title character varying NOT NULL,
    description text,
    due_on date,
    completed_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: initiatives_milestones_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.initiatives_milestones_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: initiatives_milestones_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.initiatives_milestones_id_seq OWNED BY public.initiatives_milestones.id;


--
-- Name: initiatives_run_questions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.initiatives_run_questions (
    id bigint NOT NULL,
    run_id bigint NOT NULL,
    body text NOT NULL,
    answer text,
    answered_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: initiatives_run_questions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.initiatives_run_questions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: initiatives_run_questions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.initiatives_run_questions_id_seq OWNED BY public.initiatives_run_questions.id;


--
-- Name: initiatives_runs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.initiatives_runs (
    id bigint NOT NULL,
    task_id bigint NOT NULL,
    repository character varying NOT NULL,
    status character varying DEFAULT 'queued'::character varying NOT NULL,
    enqueued_at timestamp(6) without time zone NOT NULL,
    started_at timestamp(6) without time zone,
    finished_at timestamp(6) without time zone,
    last_heartbeat_at timestamp(6) without time zone,
    failure_kind character varying,
    failure_reason text,
    summary text,
    pull_request_url character varying,
    branch character varying,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    CONSTRAINT initiatives_runs_status_check CHECK (((status)::text = ANY (ARRAY[('queued'::character varying)::text, ('running'::character varying)::text, ('waiting'::character varying)::text, ('pr_open'::character varying)::text, ('no_changes'::character varying)::text, ('failed'::character varying)::text, ('canceled'::character varying)::text])))
);


--
-- Name: initiatives_runs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.initiatives_runs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: initiatives_runs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.initiatives_runs_id_seq OWNED BY public.initiatives_runs.id;


--
-- Name: initiatives_task_images; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.initiatives_task_images (
    id bigint NOT NULL,
    task_id bigint NOT NULL,
    filename character varying NOT NULL,
    content_type character varying NOT NULL,
    byte_size integer NOT NULL,
    "position" integer DEFAULT 0 NOT NULL,
    data bytea NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: initiatives_task_images_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.initiatives_task_images_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: initiatives_task_images_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.initiatives_task_images_id_seq OWNED BY public.initiatives_task_images.id;


--
-- Name: initiatives_task_links; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.initiatives_task_links (
    id bigint NOT NULL,
    task_id bigint NOT NULL,
    url text NOT NULL,
    title character varying,
    "position" integer DEFAULT 0 NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: initiatives_task_links_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.initiatives_task_links_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: initiatives_task_links_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.initiatives_task_links_id_seq OWNED BY public.initiatives_task_links.id;


--
-- Name: initiatives_tasks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.initiatives_tasks (
    id bigint NOT NULL,
    initiative_id bigint NOT NULL,
    milestone_id bigint,
    title character varying NOT NULL,
    description text,
    status character varying DEFAULT 'todo'::character varying NOT NULL,
    priority character varying DEFAULT 'medium'::character varying NOT NULL,
    due_on date,
    completed_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    number integer,
    "position" integer DEFAULT 0 NOT NULL,
    description_text text,
    searchable tsvector GENERATED ALWAYS AS ((setweight(to_tsvector('simple'::regconfig, (COALESCE(title, ''::character varying))::text), 'A'::"char") || setweight(to_tsvector('simple'::regconfig, COALESCE(description_text, ''::text)), 'B'::"char"))) STORED,
    CONSTRAINT initiatives_tasks_priority_check CHECK (((priority)::text = ANY (ARRAY[('low'::character varying)::text, ('medium'::character varying)::text, ('high'::character varying)::text]))),
    CONSTRAINT initiatives_tasks_status_check CHECK (((status)::text = ANY (ARRAY[('todo'::character varying)::text, ('doing'::character varying)::text, ('done'::character varying)::text])))
);


--
-- Name: initiatives_tasks_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.initiatives_tasks_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: initiatives_tasks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.initiatives_tasks_id_seq OWNED BY public.initiatives_tasks.id;


--
-- Name: mentoring_action_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mentoring_action_items (
    id bigint NOT NULL,
    mentorship_id bigint NOT NULL,
    meeting_id bigint,
    goal_id bigint,
    title character varying NOT NULL,
    due_on date,
    completed_at timestamp(6) without time zone,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: mentoring_action_items_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.mentoring_action_items_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: mentoring_action_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.mentoring_action_items_id_seq OWNED BY public.mentoring_action_items.id;


--
-- Name: mentoring_competencies; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mentoring_competencies (
    id bigint NOT NULL,
    mentorship_id bigint NOT NULL,
    name character varying NOT NULL,
    "position" integer NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: mentoring_competencies_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.mentoring_competencies_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: mentoring_competencies_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.mentoring_competencies_id_seq OWNED BY public.mentoring_competencies.id;


--
-- Name: mentoring_goals; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mentoring_goals (
    id bigint NOT NULL,
    mentorship_id bigint NOT NULL,
    title character varying NOT NULL,
    success_criteria text,
    description text,
    target_on date,
    status character varying DEFAULT 'not_started'::character varying NOT NULL,
    progress integer DEFAULT 0 NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    CONSTRAINT mentoring_goals_progress_range CHECK (((progress >= 0) AND (progress <= 100))),
    CONSTRAINT mentoring_goals_status_valid CHECK (((status)::text = ANY ((ARRAY['not_started'::character varying, 'in_progress'::character varying, 'achieved'::character varying, 'dropped'::character varying])::text[])))
);


--
-- Name: mentoring_goals_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.mentoring_goals_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: mentoring_goals_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.mentoring_goals_id_seq OWNED BY public.mentoring_goals.id;


--
-- Name: mentoring_meetings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mentoring_meetings (
    id bigint NOT NULL,
    mentorship_id bigint NOT NULL,
    held_on date NOT NULL,
    agenda text,
    notes text,
    takeaways text,
    rating integer,
    tags character varying[] DEFAULT '{}'::character varying[] NOT NULL,
    tags_text text GENERATED ALWAYS AS (public.immutable_array_to_string((tags)::text[], ' '::text)) STORED,
    searchable tsvector GENERATED ALWAYS AS ((((setweight(to_tsvector('simple'::regconfig, COALESCE(agenda, ''::text)), 'A'::"char") || setweight(to_tsvector('simple'::regconfig, public.immutable_array_to_string((tags)::text[], ' '::text)), 'A'::"char")) || setweight(to_tsvector('simple'::regconfig, COALESCE(takeaways, ''::text)), 'B'::"char")) || setweight(to_tsvector('simple'::regconfig, COALESCE(notes, ''::text)), 'C'::"char"))) STORED,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    CONSTRAINT mentoring_meetings_rating_range CHECK (((rating >= 1) AND (rating <= 5)))
);


--
-- Name: mentoring_meetings_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.mentoring_meetings_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: mentoring_meetings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.mentoring_meetings_id_seq OWNED BY public.mentoring_meetings.id;


--
-- Name: mentoring_mentorships; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mentoring_mentorships (
    id bigint NOT NULL,
    mentor_name character varying NOT NULL,
    topic character varying,
    description text,
    started_on date NOT NULL,
    ended_on date,
    cadence character varying,
    status character varying DEFAULT 'active'::character varying NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    CONSTRAINT mentoring_mentorships_status_valid CHECK (((status)::text = ANY ((ARRAY['active'::character varying, 'paused'::character varying, 'finished'::character varying])::text[])))
);


--
-- Name: mentoring_mentorships_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.mentoring_mentorships_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: mentoring_mentorships_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.mentoring_mentorships_id_seq OWNED BY public.mentoring_mentorships.id;


--
-- Name: mentoring_questions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mentoring_questions (
    id bigint NOT NULL,
    mentorship_id bigint NOT NULL,
    "position" integer NOT NULL,
    prompt text NOT NULL,
    answer text,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: mentoring_questions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.mentoring_questions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: mentoring_questions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.mentoring_questions_id_seq OWNED BY public.mentoring_questions.id;


--
-- Name: mentoring_ratings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mentoring_ratings (
    id bigint NOT NULL,
    competency_id bigint NOT NULL,
    rated_on date NOT NULL,
    score integer NOT NULL,
    comment text,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    CONSTRAINT mentoring_ratings_score_range CHECK (((score >= 1) AND (score <= 5)))
);


--
-- Name: mentoring_ratings_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.mentoring_ratings_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: mentoring_ratings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.mentoring_ratings_id_seq OWNED BY public.mentoring_ratings.id;


--
-- Name: schema_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.schema_migrations (
    version character varying NOT NULL
);


--
-- Name: sessions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sessions (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    token character varying NOT NULL,
    ip_address character varying,
    user_agent character varying,
    last_active_at timestamp(6) without time zone NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
);


--
-- Name: sessions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.sessions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: sessions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.sessions_id_seq OWNED BY public.sessions.id;


--
-- Name: study_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.study_items (
    id bigint NOT NULL,
    topic_id bigint NOT NULL,
    kind character varying DEFAULT 'article'::character varying NOT NULL,
    title character varying NOT NULL,
    url character varying,
    exercise text,
    closing_question text,
    "position" integer NOT NULL,
    done_at timestamp(6) without time zone,
    searchable tsvector GENERATED ALWAYS AS (((setweight(to_tsvector('simple'::regconfig, (COALESCE(title, ''::character varying))::text), 'A'::"char") || setweight(to_tsvector('simple'::regconfig, COALESCE(exercise, ''::text)), 'B'::"char")) || setweight(to_tsvector('simple'::regconfig, COALESCE(closing_question, ''::text)), 'B'::"char"))) STORED,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    CONSTRAINT study_items_kind_valid CHECK (((kind)::text = ANY ((ARRAY['book'::character varying, 'article'::character varying, 'video'::character varying, 'course'::character varying, 'exercise'::character varying, 'real_case'::character varying, 'other'::character varying])::text[])))
);


--
-- Name: study_items_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.study_items_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: study_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.study_items_id_seq OWNED BY public.study_items.id;


--
-- Name: study_sessions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.study_sessions (
    id bigint NOT NULL,
    study_date date NOT NULL,
    topic_id bigint,
    item_id bigint,
    topic_name character varying,
    item_title character varying,
    status character varying DEFAULT 'in_progress'::character varying NOT NULL,
    elapsed_seconds integer DEFAULT 0 NOT NULL,
    running_since timestamp(6) without time zone,
    finished_at timestamp(6) without time zone,
    learning text,
    rating integer,
    free_day boolean DEFAULT false NOT NULL,
    searchable tsvector GENERATED ALWAYS AS (((setweight(to_tsvector('simple'::regconfig, COALESCE(learning, ''::text)), 'A'::"char") || setweight(to_tsvector('simple'::regconfig, (COALESCE(topic_name, ''::character varying))::text), 'B'::"char")) || setweight(to_tsvector('simple'::regconfig, (COALESCE(item_title, ''::character varying))::text), 'B'::"char"))) STORED,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    CONSTRAINT study_sessions_elapsed_seconds_positive CHECK ((elapsed_seconds >= 0)),
    CONSTRAINT study_sessions_rating_range CHECK (((rating IS NULL) OR ((rating >= 1) AND (rating <= 5)))),
    CONSTRAINT study_sessions_status_valid CHECK (((status)::text = ANY ((ARRAY['in_progress'::character varying, 'done'::character varying, 'skipped'::character varying])::text[])))
);


--
-- Name: study_sessions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.study_sessions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: study_sessions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.study_sessions_id_seq OWNED BY public.study_sessions.id;


--
-- Name: study_settings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.study_settings (
    id bigint NOT NULL,
    daily_minutes integer DEFAULT 30 NOT NULL,
    weekly_goal integer DEFAULT 5 NOT NULL,
    count_weekends boolean DEFAULT false NOT NULL,
    free_days_per_month integer DEFAULT 2 NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    CONSTRAINT study_settings_daily_minutes_range CHECK (((daily_minutes >= 5) AND (daily_minutes <= 240))),
    CONSTRAINT study_settings_free_days_range CHECK (((free_days_per_month >= 0) AND (free_days_per_month <= 10))),
    CONSTRAINT study_settings_weekly_goal_range CHECK (((weekly_goal >= 1) AND (weekly_goal <= 7)))
);


--
-- Name: study_settings_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.study_settings_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: study_settings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.study_settings_id_seq OWNED BY public.study_settings.id;


--
-- Name: study_topics; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.study_topics (
    id bigint NOT NULL,
    name character varying NOT NULL,
    focus text,
    weekdays integer[] DEFAULT '{}'::integer[] NOT NULL,
    "position" integer NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL,
    CONSTRAINT study_topics_weekdays_valid CHECK ((weekdays <@ ARRAY[0, 1, 2, 3, 4, 5, 6]))
);


--
-- Name: study_topics_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.study_topics_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: study_topics_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.study_topics_id_seq OWNED BY public.study_topics.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    email_address character varying NOT NULL,
    password_digest character varying NOT NULL,
    created_at timestamp(6) without time zone NOT NULL,
    updated_at timestamp(6) without time zone NOT NULL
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
-- Name: brag_entries id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brag_entries ALTER COLUMN id SET DEFAULT nextval('public.brag_entries_id_seq'::regclass);


--
-- Name: codes_snippets id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.codes_snippets ALTER COLUMN id SET DEFAULT nextval('public.codes_snippets_id_seq'::regclass);


--
-- Name: flashcards_cards id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flashcards_cards ALTER COLUMN id SET DEFAULT nextval('public.flashcards_cards_id_seq'::regclass);


--
-- Name: flashcards_decks id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flashcards_decks ALTER COLUMN id SET DEFAULT nextval('public.flashcards_decks_id_seq'::regclass);


--
-- Name: flashcards_notes id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flashcards_notes ALTER COLUMN id SET DEFAULT nextval('public.flashcards_notes_id_seq'::regclass);


--
-- Name: flashcards_reviews id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flashcards_reviews ALTER COLUMN id SET DEFAULT nextval('public.flashcards_reviews_id_seq'::regclass);


--
-- Name: initiatives_contexts id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_contexts ALTER COLUMN id SET DEFAULT nextval('public.initiatives_contexts_id_seq'::regclass);


--
-- Name: initiatives_executors id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_executors ALTER COLUMN id SET DEFAULT nextval('public.initiatives_executors_id_seq'::regclass);


--
-- Name: initiatives_initiatives id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_initiatives ALTER COLUMN id SET DEFAULT nextval('public.initiatives_initiatives_id_seq'::regclass);


--
-- Name: initiatives_milestones id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_milestones ALTER COLUMN id SET DEFAULT nextval('public.initiatives_milestones_id_seq'::regclass);


--
-- Name: initiatives_run_questions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_run_questions ALTER COLUMN id SET DEFAULT nextval('public.initiatives_run_questions_id_seq'::regclass);


--
-- Name: initiatives_runs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_runs ALTER COLUMN id SET DEFAULT nextval('public.initiatives_runs_id_seq'::regclass);


--
-- Name: initiatives_task_images id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_task_images ALTER COLUMN id SET DEFAULT nextval('public.initiatives_task_images_id_seq'::regclass);


--
-- Name: initiatives_task_links id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_task_links ALTER COLUMN id SET DEFAULT nextval('public.initiatives_task_links_id_seq'::regclass);


--
-- Name: initiatives_tasks id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_tasks ALTER COLUMN id SET DEFAULT nextval('public.initiatives_tasks_id_seq'::regclass);


--
-- Name: mentoring_action_items id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentoring_action_items ALTER COLUMN id SET DEFAULT nextval('public.mentoring_action_items_id_seq'::regclass);


--
-- Name: mentoring_competencies id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentoring_competencies ALTER COLUMN id SET DEFAULT nextval('public.mentoring_competencies_id_seq'::regclass);


--
-- Name: mentoring_goals id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentoring_goals ALTER COLUMN id SET DEFAULT nextval('public.mentoring_goals_id_seq'::regclass);


--
-- Name: mentoring_meetings id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentoring_meetings ALTER COLUMN id SET DEFAULT nextval('public.mentoring_meetings_id_seq'::regclass);


--
-- Name: mentoring_mentorships id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentoring_mentorships ALTER COLUMN id SET DEFAULT nextval('public.mentoring_mentorships_id_seq'::regclass);


--
-- Name: mentoring_questions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentoring_questions ALTER COLUMN id SET DEFAULT nextval('public.mentoring_questions_id_seq'::regclass);


--
-- Name: mentoring_ratings id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentoring_ratings ALTER COLUMN id SET DEFAULT nextval('public.mentoring_ratings_id_seq'::regclass);


--
-- Name: sessions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sessions ALTER COLUMN id SET DEFAULT nextval('public.sessions_id_seq'::regclass);


--
-- Name: study_items id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.study_items ALTER COLUMN id SET DEFAULT nextval('public.study_items_id_seq'::regclass);


--
-- Name: study_sessions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.study_sessions ALTER COLUMN id SET DEFAULT nextval('public.study_sessions_id_seq'::regclass);


--
-- Name: study_settings id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.study_settings ALTER COLUMN id SET DEFAULT nextval('public.study_settings_id_seq'::regclass);


--
-- Name: study_topics id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.study_topics ALTER COLUMN id SET DEFAULT nextval('public.study_topics_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Name: ar_internal_metadata ar_internal_metadata_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ar_internal_metadata
    ADD CONSTRAINT ar_internal_metadata_pkey PRIMARY KEY (key);


--
-- Name: brag_entries brag_entries_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.brag_entries
    ADD CONSTRAINT brag_entries_pkey PRIMARY KEY (id);


--
-- Name: codes_snippets codes_snippets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.codes_snippets
    ADD CONSTRAINT codes_snippets_pkey PRIMARY KEY (id);


--
-- Name: flashcards_cards flashcards_cards_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flashcards_cards
    ADD CONSTRAINT flashcards_cards_pkey PRIMARY KEY (id);


--
-- Name: flashcards_decks flashcards_decks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flashcards_decks
    ADD CONSTRAINT flashcards_decks_pkey PRIMARY KEY (id);


--
-- Name: flashcards_notes flashcards_notes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flashcards_notes
    ADD CONSTRAINT flashcards_notes_pkey PRIMARY KEY (id);


--
-- Name: flashcards_reviews flashcards_reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flashcards_reviews
    ADD CONSTRAINT flashcards_reviews_pkey PRIMARY KEY (id);


--
-- Name: initiatives_contexts initiatives_contexts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_contexts
    ADD CONSTRAINT initiatives_contexts_pkey PRIMARY KEY (id);


--
-- Name: initiatives_executors initiatives_executors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_executors
    ADD CONSTRAINT initiatives_executors_pkey PRIMARY KEY (id);


--
-- Name: initiatives_initiatives initiatives_initiatives_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_initiatives
    ADD CONSTRAINT initiatives_initiatives_pkey PRIMARY KEY (id);


--
-- Name: initiatives_milestones initiatives_milestones_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_milestones
    ADD CONSTRAINT initiatives_milestones_pkey PRIMARY KEY (id);


--
-- Name: initiatives_run_questions initiatives_run_questions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_run_questions
    ADD CONSTRAINT initiatives_run_questions_pkey PRIMARY KEY (id);


--
-- Name: initiatives_runs initiatives_runs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_runs
    ADD CONSTRAINT initiatives_runs_pkey PRIMARY KEY (id);


--
-- Name: initiatives_task_images initiatives_task_images_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_task_images
    ADD CONSTRAINT initiatives_task_images_pkey PRIMARY KEY (id);


--
-- Name: initiatives_task_links initiatives_task_links_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_task_links
    ADD CONSTRAINT initiatives_task_links_pkey PRIMARY KEY (id);


--
-- Name: initiatives_tasks initiatives_tasks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_tasks
    ADD CONSTRAINT initiatives_tasks_pkey PRIMARY KEY (id);


--
-- Name: mentoring_action_items mentoring_action_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentoring_action_items
    ADD CONSTRAINT mentoring_action_items_pkey PRIMARY KEY (id);


--
-- Name: mentoring_competencies mentoring_competencies_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentoring_competencies
    ADD CONSTRAINT mentoring_competencies_pkey PRIMARY KEY (id);


--
-- Name: mentoring_goals mentoring_goals_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentoring_goals
    ADD CONSTRAINT mentoring_goals_pkey PRIMARY KEY (id);


--
-- Name: mentoring_meetings mentoring_meetings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentoring_meetings
    ADD CONSTRAINT mentoring_meetings_pkey PRIMARY KEY (id);


--
-- Name: mentoring_mentorships mentoring_mentorships_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentoring_mentorships
    ADD CONSTRAINT mentoring_mentorships_pkey PRIMARY KEY (id);


--
-- Name: mentoring_questions mentoring_questions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentoring_questions
    ADD CONSTRAINT mentoring_questions_pkey PRIMARY KEY (id);


--
-- Name: mentoring_ratings mentoring_ratings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentoring_ratings
    ADD CONSTRAINT mentoring_ratings_pkey PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: sessions sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (id);


--
-- Name: study_items study_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.study_items
    ADD CONSTRAINT study_items_pkey PRIMARY KEY (id);


--
-- Name: study_sessions study_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.study_sessions
    ADD CONSTRAINT study_sessions_pkey PRIMARY KEY (id);


--
-- Name: study_settings study_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.study_settings
    ADD CONSTRAINT study_settings_pkey PRIMARY KEY (id);


--
-- Name: study_topics study_topics_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.study_topics
    ADD CONSTRAINT study_topics_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: index_brag_entries_on_achieved_on; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_brag_entries_on_achieved_on ON public.brag_entries USING btree (achieved_on);


--
-- Name: index_brag_entries_on_searchable; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_brag_entries_on_searchable ON public.brag_entries USING gin (searchable);


--
-- Name: index_codes_snippets_on_content; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_codes_snippets_on_content ON public.codes_snippets USING gin (content public.gin_trgm_ops);


--
-- Name: index_codes_snippets_on_searchable; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_codes_snippets_on_searchable ON public.codes_snippets USING gin (searchable);


--
-- Name: index_codes_snippets_on_tags; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_codes_snippets_on_tags ON public.codes_snippets USING gin (tags);


--
-- Name: index_codes_snippets_on_title; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_codes_snippets_on_title ON public.codes_snippets USING gin (title public.gin_trgm_ops);


--
-- Name: index_flashcards_cards_on_note_id_and_ordinal; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_flashcards_cards_on_note_id_and_ordinal ON public.flashcards_cards USING btree (note_id, ordinal);


--
-- Name: index_flashcards_cards_on_state_and_due_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_flashcards_cards_on_state_and_due_at ON public.flashcards_cards USING btree (state, due_at);


--
-- Name: index_flashcards_decks_on_lower_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_flashcards_decks_on_lower_name ON public.flashcards_decks USING btree (lower((name)::text));


--
-- Name: index_flashcards_notes_on_deck_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_flashcards_notes_on_deck_id ON public.flashcards_notes USING btree (deck_id);


--
-- Name: index_flashcards_notes_on_searchable; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_flashcards_notes_on_searchable ON public.flashcards_notes USING gin (searchable);


--
-- Name: index_flashcards_reviews_on_card_id_and_reviewed_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_flashcards_reviews_on_card_id_and_reviewed_at ON public.flashcards_reviews USING btree (card_id, reviewed_at);


--
-- Name: index_flashcards_reviews_on_reviewed_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_flashcards_reviews_on_reviewed_at ON public.flashcards_reviews USING btree (reviewed_at);


--
-- Name: index_initiatives_contexts_on_lower_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_initiatives_contexts_on_lower_name ON public.initiatives_contexts USING btree (lower((name)::text));


--
-- Name: index_initiatives_executors_on_token_digest; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_initiatives_executors_on_token_digest ON public.initiatives_executors USING btree (token_digest);


--
-- Name: index_initiatives_initiatives_on_context_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_initiatives_initiatives_on_context_id ON public.initiatives_initiatives USING btree (context_id);


--
-- Name: index_initiatives_initiatives_on_name_trgm; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_initiatives_initiatives_on_name_trgm ON public.initiatives_initiatives USING gin (name public.gin_trgm_ops);


--
-- Name: index_initiatives_initiatives_on_searchable; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_initiatives_initiatives_on_searchable ON public.initiatives_initiatives USING gin (searchable);


--
-- Name: index_initiatives_initiatives_on_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_initiatives_initiatives_on_status ON public.initiatives_initiatives USING btree (status);


--
-- Name: index_initiatives_initiatives_on_tags; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_initiatives_initiatives_on_tags ON public.initiatives_initiatives USING gin (tags);


--
-- Name: index_initiatives_milestones_on_initiative_id_and_due_on; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_initiatives_milestones_on_initiative_id_and_due_on ON public.initiatives_milestones USING btree (initiative_id, due_on);


--
-- Name: index_initiatives_run_questions_on_run_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_initiatives_run_questions_on_run_id ON public.initiatives_run_questions USING btree (run_id);


--
-- Name: index_initiatives_runs_on_status_and_enqueued_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_initiatives_runs_on_status_and_enqueued_at ON public.initiatives_runs USING btree (status, enqueued_at);


--
-- Name: index_initiatives_runs_on_task_id_and_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_initiatives_runs_on_task_id_and_id ON public.initiatives_runs USING btree (task_id, id);


--
-- Name: index_initiatives_runs_one_active_per_task; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_initiatives_runs_one_active_per_task ON public.initiatives_runs USING btree (task_id) WHERE ((status)::text = ANY (ARRAY[('queued'::character varying)::text, ('running'::character varying)::text, ('waiting'::character varying)::text]));


--
-- Name: index_initiatives_runs_one_running; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_initiatives_runs_one_running ON public.initiatives_runs USING btree (status) WHERE ((status)::text = 'running'::text);


--
-- Name: index_initiatives_task_images_on_task_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_initiatives_task_images_on_task_id ON public.initiatives_task_images USING btree (task_id);


--
-- Name: index_initiatives_task_links_on_task_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_initiatives_task_links_on_task_id ON public.initiatives_task_links USING btree (task_id);


--
-- Name: index_initiatives_tasks_on_board_order; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_initiatives_tasks_on_board_order ON public.initiatives_tasks USING btree (initiative_id, status, "position");


--
-- Name: index_initiatives_tasks_on_initiative_id_and_number; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_initiatives_tasks_on_initiative_id_and_number ON public.initiatives_tasks USING btree (initiative_id, number);


--
-- Name: index_initiatives_tasks_on_initiative_id_and_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_initiatives_tasks_on_initiative_id_and_status ON public.initiatives_tasks USING btree (initiative_id, status);


--
-- Name: index_initiatives_tasks_on_milestone_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_initiatives_tasks_on_milestone_id ON public.initiatives_tasks USING btree (milestone_id);


--
-- Name: index_initiatives_tasks_on_searchable; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_initiatives_tasks_on_searchable ON public.initiatives_tasks USING gin (searchable);


--
-- Name: index_initiatives_tasks_on_title_trgm; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_initiatives_tasks_on_title_trgm ON public.initiatives_tasks USING gin (title public.gin_trgm_ops);


--
-- Name: index_mentoring_action_items_on_goal_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_mentoring_action_items_on_goal_id ON public.mentoring_action_items USING btree (goal_id);


--
-- Name: index_mentoring_action_items_on_meeting_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_mentoring_action_items_on_meeting_id ON public.mentoring_action_items USING btree (meeting_id);


--
-- Name: index_mentoring_action_items_on_mentorship_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_mentoring_action_items_on_mentorship_id ON public.mentoring_action_items USING btree (mentorship_id);


--
-- Name: index_mentoring_competencies_on_mentorship_and_lower_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_mentoring_competencies_on_mentorship_and_lower_name ON public.mentoring_competencies USING btree (mentorship_id, lower((name)::text));


--
-- Name: index_mentoring_goals_on_mentorship_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_mentoring_goals_on_mentorship_id ON public.mentoring_goals USING btree (mentorship_id);


--
-- Name: index_mentoring_meetings_on_mentorship_id_and_held_on; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_mentoring_meetings_on_mentorship_id_and_held_on ON public.mentoring_meetings USING btree (mentorship_id, held_on);


--
-- Name: index_mentoring_meetings_on_searchable; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_mentoring_meetings_on_searchable ON public.mentoring_meetings USING gin (searchable);


--
-- Name: index_mentoring_questions_on_mentorship_id_and_position; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_mentoring_questions_on_mentorship_id_and_position ON public.mentoring_questions USING btree (mentorship_id, "position");


--
-- Name: index_mentoring_ratings_on_competency_id_and_rated_on; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_mentoring_ratings_on_competency_id_and_rated_on ON public.mentoring_ratings USING btree (competency_id, rated_on);


--
-- Name: index_sessions_on_token; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_sessions_on_token ON public.sessions USING btree (token);


--
-- Name: index_sessions_on_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_sessions_on_user_id ON public.sessions USING btree (user_id);


--
-- Name: index_study_items_on_searchable; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_study_items_on_searchable ON public.study_items USING gin (searchable);


--
-- Name: index_study_items_on_topic_id_and_position; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_study_items_on_topic_id_and_position ON public.study_items USING btree (topic_id, "position");


--
-- Name: index_study_sessions_on_item_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_study_sessions_on_item_id ON public.study_sessions USING btree (item_id);


--
-- Name: index_study_sessions_on_searchable; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_study_sessions_on_searchable ON public.study_sessions USING gin (searchable);


--
-- Name: index_study_sessions_on_study_date; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_study_sessions_on_study_date ON public.study_sessions USING btree (study_date);


--
-- Name: index_study_sessions_on_topic_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX index_study_sessions_on_topic_id ON public.study_sessions USING btree (topic_id);


--
-- Name: index_study_topics_on_lower_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_study_topics_on_lower_name ON public.study_topics USING btree (lower((name)::text));


--
-- Name: index_users_on_email_address; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX index_users_on_email_address ON public.users USING btree (email_address);


--
-- Name: initiatives_tasks fk_rails_0957f09212; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_tasks
    ADD CONSTRAINT fk_rails_0957f09212 FOREIGN KEY (milestone_id) REFERENCES public.initiatives_milestones(id) ON DELETE SET NULL;


--
-- Name: mentoring_ratings fk_rails_09e1c1acca; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentoring_ratings
    ADD CONSTRAINT fk_rails_09e1c1acca FOREIGN KEY (competency_id) REFERENCES public.mentoring_competencies(id) ON DELETE CASCADE;


--
-- Name: flashcards_cards fk_rails_0d104d912c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flashcards_cards
    ADD CONSTRAINT fk_rails_0d104d912c FOREIGN KEY (note_id) REFERENCES public.flashcards_notes(id) ON DELETE CASCADE;


--
-- Name: initiatives_task_links fk_rails_0e007b284e; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_task_links
    ADD CONSTRAINT fk_rails_0e007b284e FOREIGN KEY (task_id) REFERENCES public.initiatives_tasks(id) ON DELETE CASCADE;


--
-- Name: study_items fk_rails_2c79ffb045; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.study_items
    ADD CONSTRAINT fk_rails_2c79ffb045 FOREIGN KEY (topic_id) REFERENCES public.study_topics(id) ON DELETE CASCADE;


--
-- Name: initiatives_milestones fk_rails_2efaed1aab; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_milestones
    ADD CONSTRAINT fk_rails_2efaed1aab FOREIGN KEY (initiative_id) REFERENCES public.initiatives_initiatives(id) ON DELETE CASCADE;


--
-- Name: mentoring_questions fk_rails_4a3e04caa7; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentoring_questions
    ADD CONSTRAINT fk_rails_4a3e04caa7 FOREIGN KEY (mentorship_id) REFERENCES public.mentoring_mentorships(id) ON DELETE CASCADE;


--
-- Name: mentoring_action_items fk_rails_5d0e628187; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentoring_action_items
    ADD CONSTRAINT fk_rails_5d0e628187 FOREIGN KEY (mentorship_id) REFERENCES public.mentoring_mentorships(id) ON DELETE CASCADE;


--
-- Name: mentoring_goals fk_rails_5dc3d70955; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentoring_goals
    ADD CONSTRAINT fk_rails_5dc3d70955 FOREIGN KEY (mentorship_id) REFERENCES public.mentoring_mentorships(id) ON DELETE CASCADE;


--
-- Name: flashcards_reviews fk_rails_62f003ae2b; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flashcards_reviews
    ADD CONSTRAINT fk_rails_62f003ae2b FOREIGN KEY (card_id) REFERENCES public.flashcards_cards(id) ON DELETE CASCADE;


--
-- Name: initiatives_runs fk_rails_68c1811403; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_runs
    ADD CONSTRAINT fk_rails_68c1811403 FOREIGN KEY (task_id) REFERENCES public.initiatives_tasks(id) ON DELETE CASCADE;


--
-- Name: sessions fk_rails_758836b4f0; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sessions
    ADD CONSTRAINT fk_rails_758836b4f0 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: study_sessions fk_rails_76d06a9081; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.study_sessions
    ADD CONSTRAINT fk_rails_76d06a9081 FOREIGN KEY (topic_id) REFERENCES public.study_topics(id) ON DELETE SET NULL;


--
-- Name: mentoring_competencies fk_rails_7c814dbdab; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentoring_competencies
    ADD CONSTRAINT fk_rails_7c814dbdab FOREIGN KEY (mentorship_id) REFERENCES public.mentoring_mentorships(id) ON DELETE CASCADE;


--
-- Name: initiatives_task_images fk_rails_a09ff71f8c; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_task_images
    ADD CONSTRAINT fk_rails_a09ff71f8c FOREIGN KEY (task_id) REFERENCES public.initiatives_tasks(id) ON DELETE CASCADE;


--
-- Name: mentoring_action_items fk_rails_ab41df4c34; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentoring_action_items
    ADD CONSTRAINT fk_rails_ab41df4c34 FOREIGN KEY (meeting_id) REFERENCES public.mentoring_meetings(id) ON DELETE SET NULL;


--
-- Name: initiatives_run_questions fk_rails_ababf71257; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_run_questions
    ADD CONSTRAINT fk_rails_ababf71257 FOREIGN KEY (run_id) REFERENCES public.initiatives_runs(id) ON DELETE CASCADE;


--
-- Name: mentoring_meetings fk_rails_b1afe29be3; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentoring_meetings
    ADD CONSTRAINT fk_rails_b1afe29be3 FOREIGN KEY (mentorship_id) REFERENCES public.mentoring_mentorships(id) ON DELETE CASCADE;


--
-- Name: initiatives_initiatives fk_rails_b76c736c28; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_initiatives
    ADD CONSTRAINT fk_rails_b76c736c28 FOREIGN KEY (context_id) REFERENCES public.initiatives_contexts(id) ON DELETE SET NULL;


--
-- Name: flashcards_notes fk_rails_bc098bba13; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flashcards_notes
    ADD CONSTRAINT fk_rails_bc098bba13 FOREIGN KEY (deck_id) REFERENCES public.flashcards_decks(id) ON DELETE CASCADE;


--
-- Name: mentoring_action_items fk_rails_d184ebd5fe; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mentoring_action_items
    ADD CONSTRAINT fk_rails_d184ebd5fe FOREIGN KEY (goal_id) REFERENCES public.mentoring_goals(id) ON DELETE SET NULL;


--
-- Name: initiatives_tasks fk_rails_e855c4fa67; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.initiatives_tasks
    ADD CONSTRAINT fk_rails_e855c4fa67 FOREIGN KEY (initiative_id) REFERENCES public.initiatives_initiatives(id) ON DELETE CASCADE;


--
-- Name: study_sessions fk_rails_e932b01d09; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.study_sessions
    ADD CONSTRAINT fk_rails_e932b01d09 FOREIGN KEY (item_id) REFERENCES public.study_items(id) ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--

SET search_path TO "$user", public;

INSERT INTO "schema_migrations" (version) VALUES
('20261210000001'),
('20261111000001'),
('20261107000001'),
('20261103000001'),
('20261102000001'),
('20261101000003'),
('20261101000002'),
('20261101000001'),
('20261031000001'),
('20261030000004'),
('20261030000003'),
('20261030000002'),
('20261030000001');

