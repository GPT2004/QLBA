--
-- PostgreSQL database dump
--

-- Dumped from database version 17.5
-- Dumped by pg_dump version 17.5

-- Started on 2025-11-21 15:00:52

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
-- TOC entry 911 (class 1247 OID 56858)
-- Name: enum_activities_type; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.enum_activities_type AS ENUM (
    'login',
    'logout',
    'create',
    'update',
    'delete',
    'export',
    'import',
    'report',
    'settings',
    'view'
);


ALTER TYPE public.enum_activities_type OWNER TO postgres;

--
-- TOC entry 905 (class 1247 OID 56812)
-- Name: enum_appointments_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.enum_appointments_status AS ENUM (
    'pending',
    'confirmed',
    'completed',
    'cancelled'
);


ALTER TYPE public.enum_appointments_status OWNER TO postgres;

--
-- TOC entry 902 (class 1247 OID 56768)
-- Name: enum_lab_tests_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.enum_lab_tests_status AS ENUM (
    'pending',
    'completed',
    'abnormal'
);


ALTER TYPE public.enum_lab_tests_status OWNER TO postgres;

--
-- TOC entry 896 (class 1247 OID 56716)
-- Name: enum_medical_records_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.enum_medical_records_status AS ENUM (
    'draft',
    'completed',
    'archived'
);


ALTER TYPE public.enum_medical_records_status OWNER TO postgres;

--
-- TOC entry 893 (class 1247 OID 56695)
-- Name: enum_patients_gender; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.enum_patients_gender AS ENUM (
    'male',
    'female',
    'other'
);


ALTER TYPE public.enum_patients_gender OWNER TO postgres;

--
-- TOC entry 899 (class 1247 OID 56742)
-- Name: enum_prescriptions_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.enum_prescriptions_status AS ENUM (
    'active',
    'completed',
    'cancelled'
);


ALTER TYPE public.enum_prescriptions_status OWNER TO postgres;

--
-- TOC entry 908 (class 1247 OID 56840)
-- Name: enum_system_logs_type; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.enum_system_logs_type AS ENUM (
    'INFO',
    'WARNING',
    'ERROR',
    'DEBUG'
);


ALTER TYPE public.enum_system_logs_type OWNER TO postgres;

--
-- TOC entry 914 (class 1247 OID 56887)
-- Name: enum_system_settings_backupFrequency; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."enum_system_settings_backupFrequency" AS ENUM (
    'hourly',
    'daily',
    'weekly',
    'monthly'
);


ALTER TYPE public."enum_system_settings_backupFrequency" OWNER TO postgres;

--
-- TOC entry 920 (class 1247 OID 56902)
-- Name: enum_system_settings_language; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.enum_system_settings_language AS ENUM (
    'vi',
    'en'
);


ALTER TYPE public.enum_system_settings_language OWNER TO postgres;

--
-- TOC entry 917 (class 1247 OID 56896)
-- Name: enum_system_settings_theme; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.enum_system_settings_theme AS ENUM (
    'light',
    'dark'
);


ALTER TYPE public.enum_system_settings_theme OWNER TO postgres;

--
-- TOC entry 890 (class 1247 OID 56677)
-- Name: enum_users_role; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.enum_users_role AS ENUM (
    'patient',
    'doctor',
    'admin'
);


ALTER TYPE public.enum_users_role OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 225 (class 1259 OID 65995)
-- Name: activities; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.activities (
    id uuid NOT NULL,
    type public.enum_activities_type NOT NULL,
    description character varying(255) NOT NULL,
    "user" character varying(255) NOT NULL,
    details text,
    "ipAddress" character varying(255),
    "timestamp" timestamp with time zone
);


ALTER TABLE public.activities OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 65969)
-- Name: appointments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.appointments (
    id uuid NOT NULL,
    "appointmentDate" timestamp with time zone NOT NULL,
    status public.enum_appointments_status DEFAULT 'pending'::public.enum_appointments_status,
    reason text,
    notes text,
    "doctorId" uuid NOT NULL,
    "patientId" uuid NOT NULL,
    "createdAt" timestamp with time zone,
    "updatedAt" timestamp with time zone
);


ALTER TABLE public.appointments OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 65949)
-- Name: doctors; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.doctors (
    id uuid NOT NULL,
    "userId" uuid NOT NULL,
    specialization character varying(255) DEFAULT 'General'::character varying NOT NULL,
    "licenseNumber" character varying(255) DEFAULT 'LIC-x589kikfh'::character varying NOT NULL,
    "yearsOfExperience" integer DEFAULT 0,
    "availableSlots" integer DEFAULT 0,
    bio text,
    "imageUrl" character varying(255),
    "createdAt" timestamp with time zone,
    "updatedAt" timestamp with time zone
);


ALTER TABLE public.doctors OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 65931)
-- Name: lab_tests; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.lab_tests (
    id uuid NOT NULL,
    "medicalRecordId" uuid NOT NULL,
    "patientId" uuid NOT NULL,
    "testName" character varying(255) NOT NULL,
    "testCode" character varying(255),
    "orderedDate" timestamp with time zone,
    "resultDate" timestamp with time zone,
    "resultValue" text,
    "normalRange" character varying(255),
    unit character varying(255),
    status public.enum_lab_tests_status DEFAULT 'pending'::public.enum_lab_tests_status,
    notes text,
    "createdAt" timestamp with time zone,
    "updatedAt" timestamp with time zone
);


ALTER TABLE public.lab_tests OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 65895)
-- Name: medical_records; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.medical_records (
    id uuid NOT NULL,
    "patientId" uuid NOT NULL,
    "doctorId" uuid,
    "visitDate" timestamp with time zone,
    department character varying(255),
    reason text,
    symptoms text,
    "clinicalExamination" text,
    diagnosis text,
    "primaryDiagnosis" character varying(255),
    treatment text,
    "examResult" text,
    notes text,
    status public.enum_medical_records_status DEFAULT 'draft'::public.enum_medical_records_status,
    "createdAt" timestamp with time zone,
    "updatedAt" timestamp with time zone
);


ALTER TABLE public.medical_records OWNER TO postgres;

--
-- TOC entry 218 (class 1259 OID 65881)
-- Name: patients; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.patients (
    id uuid NOT NULL,
    "userId" uuid NOT NULL,
    "medicalRecordNumber" character varying(255) NOT NULL,
    "dateOfBirth" timestamp with time zone,
    gender public.enum_patients_gender,
    "bloodType" character varying(255),
    allergies text,
    "medicalHistory" text,
    insurance character varying(255),
    "emergencyContact" character varying(255),
    "emergencyPhone" character varying(255),
    "createdAt" timestamp with time zone,
    "updatedAt" timestamp with time zone
);


ALTER TABLE public.patients OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 65913)
-- Name: prescriptions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.prescriptions (
    id uuid NOT NULL,
    "medicalRecordId" uuid NOT NULL,
    "patientId" uuid NOT NULL,
    "medicationName" character varying(255) NOT NULL,
    dosage character varying(255),
    quantity integer,
    unit character varying(255),
    frequency character varying(255),
    duration character varying(255),
    route character varying(255),
    instructions text,
    "prescribedDate" timestamp with time zone,
    "expiryDate" timestamp with time zone,
    status public.enum_prescriptions_status DEFAULT 'active'::public.enum_prescriptions_status,
    "createdAt" timestamp with time zone,
    "updatedAt" timestamp with time zone
);


ALTER TABLE public.prescriptions OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 65987)
-- Name: system_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_logs (
    id uuid NOT NULL,
    type public.enum_system_logs_type DEFAULT 'INFO'::public.enum_system_logs_type,
    "user" character varying(255),
    action character varying(255) NOT NULL,
    details text,
    "ipAddress" character varying(255),
    "timestamp" timestamp with time zone
);


ALTER TABLE public.system_logs OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 66002)
-- Name: system_settings; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.system_settings (
    id uuid NOT NULL,
    "appName" character varying(255) DEFAULT 'QLBA - Electronic Health Record System'::character varying,
    "appVersion" character varying(255) DEFAULT '1.0.0'::character varying,
    "maintenanceMode" boolean DEFAULT false,
    "maxUploadSize" integer DEFAULT 10,
    "sessionTimeout" integer DEFAULT 30,
    "emailNotifications" boolean DEFAULT true,
    "smsNotifications" boolean DEFAULT true,
    "backupEnabled" boolean DEFAULT true,
    "backupFrequency" public."enum_system_settings_backupFrequency" DEFAULT 'daily'::public."enum_system_settings_backupFrequency",
    theme public.enum_system_settings_theme DEFAULT 'light'::public.enum_system_settings_theme,
    language public.enum_system_settings_language DEFAULT 'vi'::public.enum_system_settings_language,
    "createdAt" timestamp with time zone NOT NULL,
    "updatedAt" timestamp with time zone NOT NULL
);


ALTER TABLE public.system_settings OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 66021)
-- Name: user_preferences; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.user_preferences (
    id integer NOT NULL,
    "userId" uuid NOT NULL,
    theme character varying(255) DEFAULT 'light'::character varying,
    language character varying(255) DEFAULT 'vi'::character varying,
    notifications boolean DEFAULT true,
    "emailNotifications" boolean DEFAULT true,
    "smsNotifications" boolean DEFAULT true,
    "autoBackup" boolean DEFAULT true,
    "backupFrequency" character varying(255) DEFAULT 'daily'::character varying,
    "createdAt" timestamp with time zone,
    "updatedAt" timestamp with time zone
);


ALTER TABLE public.user_preferences OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 66020)
-- Name: user_preferences_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.user_preferences_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.user_preferences_id_seq OWNER TO postgres;

--
-- TOC entry 5104 (class 0 OID 0)
-- Dependencies: 227
-- Name: user_preferences_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.user_preferences_id_seq OWNED BY public.user_preferences.id;


--
-- TOC entry 217 (class 1259 OID 65870)
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id uuid NOT NULL,
    email character varying(255) NOT NULL,
    password character varying(255) NOT NULL,
    "firstName" character varying(255) NOT NULL,
    "lastName" character varying(255) NOT NULL,
    role public.enum_users_role DEFAULT 'patient'::public.enum_users_role,
    phone character varying(255),
    address text,
    avatar character varying(255),
    "isActive" boolean DEFAULT true,
    "createdAt" timestamp with time zone,
    "updatedAt" timestamp with time zone
);


ALTER TABLE public.users OWNER TO postgres;

--
-- TOC entry 4837 (class 2604 OID 66024)
-- Name: user_preferences id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_preferences ALTER COLUMN id SET DEFAULT nextval('public.user_preferences_id_seq'::regclass);


--
-- TOC entry 4936 (class 2606 OID 66001)
-- Name: activities activities_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.activities
    ADD CONSTRAINT activities_pkey PRIMARY KEY (id);


--
-- TOC entry 4932 (class 2606 OID 65976)
-- Name: appointments appointments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_pkey PRIMARY KEY (id);


--
-- TOC entry 4926 (class 2606 OID 65963)
-- Name: doctors doctors_licenseNumber_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.doctors
    ADD CONSTRAINT "doctors_licenseNumber_key" UNIQUE ("licenseNumber");


--
-- TOC entry 4928 (class 2606 OID 65959)
-- Name: doctors doctors_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.doctors
    ADD CONSTRAINT doctors_pkey PRIMARY KEY (id);


--
-- TOC entry 4930 (class 2606 OID 65961)
-- Name: doctors doctors_userId_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.doctors
    ADD CONSTRAINT "doctors_userId_key" UNIQUE ("userId");


--
-- TOC entry 4924 (class 2606 OID 65938)
-- Name: lab_tests lab_tests_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_tests
    ADD CONSTRAINT lab_tests_pkey PRIMARY KEY (id);


--
-- TOC entry 4920 (class 2606 OID 65902)
-- Name: medical_records medical_records_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medical_records
    ADD CONSTRAINT medical_records_pkey PRIMARY KEY (id);


--
-- TOC entry 4884 (class 2606 OID 67505)
-- Name: patients patients_medicalRecordNumber_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT "patients_medicalRecordNumber_key" UNIQUE ("medicalRecordNumber");


--
-- TOC entry 4886 (class 2606 OID 67507)
-- Name: patients patients_medicalRecordNumber_key1; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT "patients_medicalRecordNumber_key1" UNIQUE ("medicalRecordNumber");


--
-- TOC entry 4888 (class 2606 OID 67521)
-- Name: patients patients_medicalRecordNumber_key10; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT "patients_medicalRecordNumber_key10" UNIQUE ("medicalRecordNumber");


--
-- TOC entry 4890 (class 2606 OID 67523)
-- Name: patients patients_medicalRecordNumber_key11; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT "patients_medicalRecordNumber_key11" UNIQUE ("medicalRecordNumber");


--
-- TOC entry 4892 (class 2606 OID 67525)
-- Name: patients patients_medicalRecordNumber_key12; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT "patients_medicalRecordNumber_key12" UNIQUE ("medicalRecordNumber");


--
-- TOC entry 4894 (class 2606 OID 67499)
-- Name: patients patients_medicalRecordNumber_key13; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT "patients_medicalRecordNumber_key13" UNIQUE ("medicalRecordNumber");


--
-- TOC entry 4896 (class 2606 OID 67527)
-- Name: patients patients_medicalRecordNumber_key14; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT "patients_medicalRecordNumber_key14" UNIQUE ("medicalRecordNumber");


--
-- TOC entry 4898 (class 2606 OID 67529)
-- Name: patients patients_medicalRecordNumber_key15; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT "patients_medicalRecordNumber_key15" UNIQUE ("medicalRecordNumber");


--
-- TOC entry 4900 (class 2606 OID 67497)
-- Name: patients patients_medicalRecordNumber_key16; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT "patients_medicalRecordNumber_key16" UNIQUE ("medicalRecordNumber");


--
-- TOC entry 4902 (class 2606 OID 67509)
-- Name: patients patients_medicalRecordNumber_key2; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT "patients_medicalRecordNumber_key2" UNIQUE ("medicalRecordNumber");


--
-- TOC entry 4904 (class 2606 OID 67511)
-- Name: patients patients_medicalRecordNumber_key3; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT "patients_medicalRecordNumber_key3" UNIQUE ("medicalRecordNumber");


--
-- TOC entry 4906 (class 2606 OID 67503)
-- Name: patients patients_medicalRecordNumber_key4; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT "patients_medicalRecordNumber_key4" UNIQUE ("medicalRecordNumber");


--
-- TOC entry 4908 (class 2606 OID 67513)
-- Name: patients patients_medicalRecordNumber_key5; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT "patients_medicalRecordNumber_key5" UNIQUE ("medicalRecordNumber");


--
-- TOC entry 4910 (class 2606 OID 67515)
-- Name: patients patients_medicalRecordNumber_key6; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT "patients_medicalRecordNumber_key6" UNIQUE ("medicalRecordNumber");


--
-- TOC entry 4912 (class 2606 OID 67517)
-- Name: patients patients_medicalRecordNumber_key7; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT "patients_medicalRecordNumber_key7" UNIQUE ("medicalRecordNumber");


--
-- TOC entry 4914 (class 2606 OID 67519)
-- Name: patients patients_medicalRecordNumber_key8; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT "patients_medicalRecordNumber_key8" UNIQUE ("medicalRecordNumber");


--
-- TOC entry 4916 (class 2606 OID 67501)
-- Name: patients patients_medicalRecordNumber_key9; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT "patients_medicalRecordNumber_key9" UNIQUE ("medicalRecordNumber");


--
-- TOC entry 4918 (class 2606 OID 65887)
-- Name: patients patients_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT patients_pkey PRIMARY KEY (id);


--
-- TOC entry 4922 (class 2606 OID 65920)
-- Name: prescriptions prescriptions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.prescriptions
    ADD CONSTRAINT prescriptions_pkey PRIMARY KEY (id);


--
-- TOC entry 4934 (class 2606 OID 65994)
-- Name: system_logs system_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_logs
    ADD CONSTRAINT system_logs_pkey PRIMARY KEY (id);


--
-- TOC entry 4938 (class 2606 OID 66019)
-- Name: system_settings system_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_settings
    ADD CONSTRAINT system_settings_pkey PRIMARY KEY (id);


--
-- TOC entry 4940 (class 2606 OID 66035)
-- Name: user_preferences user_preferences_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_preferences
    ADD CONSTRAINT user_preferences_pkey PRIMARY KEY (id);


--
-- TOC entry 4942 (class 2606 OID 66037)
-- Name: user_preferences user_preferences_userId_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_preferences
    ADD CONSTRAINT "user_preferences_userId_key" UNIQUE ("userId");


--
-- TOC entry 4846 (class 2606 OID 67458)
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- TOC entry 4848 (class 2606 OID 67460)
-- Name: users users_email_key1; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key1 UNIQUE (email);


--
-- TOC entry 4850 (class 2606 OID 67454)
-- Name: users users_email_key10; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key10 UNIQUE (email);


--
-- TOC entry 4852 (class 2606 OID 67476)
-- Name: users users_email_key11; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key11 UNIQUE (email);


--
-- TOC entry 4854 (class 2606 OID 67478)
-- Name: users users_email_key12; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key12 UNIQUE (email);


--
-- TOC entry 4856 (class 2606 OID 67480)
-- Name: users users_email_key13; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key13 UNIQUE (email);


--
-- TOC entry 4858 (class 2606 OID 67452)
-- Name: users users_email_key14; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key14 UNIQUE (email);


--
-- TOC entry 4860 (class 2606 OID 67482)
-- Name: users users_email_key15; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key15 UNIQUE (email);


--
-- TOC entry 4862 (class 2606 OID 67484)
-- Name: users users_email_key16; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key16 UNIQUE (email);


--
-- TOC entry 4864 (class 2606 OID 67450)
-- Name: users users_email_key17; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key17 UNIQUE (email);


--
-- TOC entry 4866 (class 2606 OID 67462)
-- Name: users users_email_key2; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key2 UNIQUE (email);


--
-- TOC entry 4868 (class 2606 OID 67464)
-- Name: users users_email_key3; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key3 UNIQUE (email);


--
-- TOC entry 4870 (class 2606 OID 67466)
-- Name: users users_email_key4; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key4 UNIQUE (email);


--
-- TOC entry 4872 (class 2606 OID 67456)
-- Name: users users_email_key5; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key5 UNIQUE (email);


--
-- TOC entry 4874 (class 2606 OID 67468)
-- Name: users users_email_key6; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key6 UNIQUE (email);


--
-- TOC entry 4876 (class 2606 OID 67470)
-- Name: users users_email_key7; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key7 UNIQUE (email);


--
-- TOC entry 4878 (class 2606 OID 67472)
-- Name: users users_email_key8; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key8 UNIQUE (email);


--
-- TOC entry 4880 (class 2606 OID 67474)
-- Name: users users_email_key9; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key9 UNIQUE (email);


--
-- TOC entry 4882 (class 2606 OID 65878)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- TOC entry 4951 (class 2606 OID 65977)
-- Name: appointments appointments_doctorId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT "appointments_doctorId_fkey" FOREIGN KEY ("doctorId") REFERENCES public.doctors(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4952 (class 2606 OID 65982)
-- Name: appointments appointments_patientId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT "appointments_patientId_fkey" FOREIGN KEY ("patientId") REFERENCES public.patients(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4950 (class 2606 OID 67566)
-- Name: doctors doctors_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.doctors
    ADD CONSTRAINT "doctors_userId_fkey" FOREIGN KEY ("userId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4948 (class 2606 OID 67554)
-- Name: lab_tests lab_tests_medicalRecordId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_tests
    ADD CONSTRAINT "lab_tests_medicalRecordId_fkey" FOREIGN KEY ("medicalRecordId") REFERENCES public.medical_records(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4949 (class 2606 OID 67559)
-- Name: lab_tests lab_tests_patientId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lab_tests
    ADD CONSTRAINT "lab_tests_patientId_fkey" FOREIGN KEY ("patientId") REFERENCES public.patients(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4944 (class 2606 OID 67535)
-- Name: medical_records medical_records_doctorId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medical_records
    ADD CONSTRAINT "medical_records_doctorId_fkey" FOREIGN KEY ("doctorId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4945 (class 2606 OID 67530)
-- Name: medical_records medical_records_patientId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medical_records
    ADD CONSTRAINT "medical_records_patientId_fkey" FOREIGN KEY ("patientId") REFERENCES public.patients(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4943 (class 2606 OID 67489)
-- Name: patients patients_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT "patients_userId_fkey" FOREIGN KEY ("userId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4946 (class 2606 OID 67542)
-- Name: prescriptions prescriptions_medicalRecordId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.prescriptions
    ADD CONSTRAINT "prescriptions_medicalRecordId_fkey" FOREIGN KEY ("medicalRecordId") REFERENCES public.medical_records(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4947 (class 2606 OID 67547)
-- Name: prescriptions prescriptions_patientId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.prescriptions
    ADD CONSTRAINT "prescriptions_patientId_fkey" FOREIGN KEY ("patientId") REFERENCES public.patients(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 4953 (class 2606 OID 66038)
-- Name: user_preferences user_preferences_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_preferences
    ADD CONSTRAINT "user_preferences_userId_fkey" FOREIGN KEY ("userId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


-- Completed on 2025-11-21 15:00:53

--
-- PostgreSQL database dump complete
--

