

\restrict bKW1bQ3pTUGI1zFFJXbUNFual02Fz3MP1ttXmnS8qyPwtQl8bK9rZ4R3XrVxube

-- Dumped from database version 18.7
-- Dumped by pg_dump version 18.7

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: activity_records; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.activity_records (
    activity_id bigint NOT NULL,
    device_id bigint,
    activity_type character varying(50),
    movement_value numeric(10,2),
    activity_duration_seconds integer,
    recorded_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.activity_records OWNER TO postgres;

--
-- Name: activity_records_activity_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.activity_records ALTER COLUMN activity_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.activity_records_activity_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: collar_devices; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.collar_devices (
    device_id bigint NOT NULL,
    pet_id bigint,
    device_name character varying(100) DEFAULT 'PawSense Smart Collar'::character varying,
    device_serial_number character varying(100),
    firmware_version character varying(50),
    device_status character varying(20) DEFAULT 'inactive'::character varying,
    assigned_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.collar_devices OWNER TO postgres;

--
-- Name: collar_devices_device_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.collar_devices ALTER COLUMN device_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.collar_devices_device_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: health_records; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.health_records (
    record_id bigint NOT NULL,
    device_id bigint,
    heart_rate integer,
    spo2 numeric(5,2),
    air_quality_value numeric(10,2),
    recorded_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.health_records OWNER TO postgres;

--
-- Name: health_records_record_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.health_records ALTER COLUMN record_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.health_records_record_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: pets; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.pets (
    pet_id bigint NOT NULL,
    owner_id bigint NOT NULL,
    name character varying(100) NOT NULL,
    species character varying(50) DEFAULT 'Dog'::character varying,
    breed character varying(100),
    sex character varying(20),
    date_of_birth date,
    weight_kg numeric(6,2),
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT check_pet_weight CHECK (((weight_kg IS NULL) OR (weight_kg > (0)::numeric)))
);


ALTER TABLE public.pets OWNER TO postgres;

--
-- Name: pets_pet_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.pets ALTER COLUMN pet_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.pets_pet_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    user_id bigint NOT NULL,
    full_name character varying(100) NOT NULL,
    email character varying(255) NOT NULL,
    password_hash text NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.users OWNER TO postgres;

--
-- Name: users_user_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.users ALTER COLUMN user_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.users_user_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: vaccinations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.vaccinations (
    vaccination_id bigint NOT NULL,
    pet_id bigint NOT NULL,
    vaccine_name character varying(150) NOT NULL,
    administered_on date,
    next_due_on date,
    veterinarian character varying(150),
    notes text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.vaccinations OWNER TO postgres;

--
-- Name: vaccinations_vaccination_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.vaccinations ALTER COLUMN vaccination_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.vaccinations_vaccination_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: activity_records activity_records_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.activity_records
    ADD CONSTRAINT activity_records_pkey PRIMARY KEY (activity_id);


--
-- Name: collar_devices collar_devices_pet_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.collar_devices
    ADD CONSTRAINT collar_devices_pet_id_key UNIQUE (pet_id);


--
-- Name: collar_devices collar_devices_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.collar_devices
    ADD CONSTRAINT collar_devices_pkey PRIMARY KEY (device_id);


--
-- Name: collar_devices collar_devices_serial_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.collar_devices
    ADD CONSTRAINT collar_devices_serial_key UNIQUE (device_serial_number);


--
-- Name: health_records health_records_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.health_records
    ADD CONSTRAINT health_records_pkey PRIMARY KEY (record_id);


--
-- Name: pets pets_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pets
    ADD CONSTRAINT pets_pkey PRIMARY KEY (pet_id);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);


--
-- Name: vaccinations vaccinations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vaccinations
    ADD CONSTRAINT vaccinations_pkey PRIMARY KEY (vaccination_id);


--
-- Name: idx_pets_owner_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_pets_owner_id ON public.pets USING btree (owner_id);


--
-- Name: idx_vaccinations_pet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_vaccinations_pet_id ON public.vaccinations USING btree (pet_id);


--
-- Name: activity_records fk_activity_device; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.activity_records
    ADD CONSTRAINT fk_activity_device FOREIGN KEY (device_id) REFERENCES public.collar_devices(device_id) ON DELETE CASCADE;


--
-- Name: collar_devices fk_collar_pet; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.collar_devices
    ADD CONSTRAINT fk_collar_pet FOREIGN KEY (pet_id) REFERENCES public.pets(pet_id) ON DELETE CASCADE;


--
-- Name: health_records fk_health_device; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.health_records
    ADD CONSTRAINT fk_health_device FOREIGN KEY (device_id) REFERENCES public.collar_devices(device_id) ON DELETE CASCADE;


--
-- Name: pets fk_pet_owner; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pets
    ADD CONSTRAINT fk_pet_owner FOREIGN KEY (owner_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: vaccinations fk_vaccination_pet; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vaccinations
    ADD CONSTRAINT fk_vaccination_pet FOREIGN KEY (pet_id) REFERENCES public.pets(pet_id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict bKW1bQ3pTUGI1zFFJXbUNFual02Fz3MP1ttXmnS8qyPwtQl8bK9rZ4R3XrVxube

