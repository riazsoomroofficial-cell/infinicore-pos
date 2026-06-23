--
-- PostgreSQL database dump
--

\restrict 1DY3b3ejQ3aoE3EB1nyvRqfCVRRbSdazrlFhSVSOkSmuCyjzIdM0ZLzRnZwi9f4

-- Dumped from database version 18.4
-- Dumped by pg_dump version 18.4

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
-- Name: branches; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.branches (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    business_id uuid,
    name character varying(200) NOT NULL,
    address text,
    phone character varying(20),
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.branches OWNER TO postgres;

--
-- Name: businesses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.businesses (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    name character varying(255) NOT NULL,
    phone character varying(20),
    currency character varying(10) DEFAULT 'INR'::character varying,
    tax_rate numeric(5,2) DEFAULT 0.00,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.businesses OWNER TO postgres;

--
-- Name: categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.categories (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    business_id uuid,
    name character varying(100) NOT NULL,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.categories OWNER TO postgres;

--
-- Name: customers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.customers (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    business_id uuid,
    first_name character varying(100) NOT NULL,
    last_name character varying(100),
    phone character varying(20),
    email character varying(255),
    loyalty_points integer DEFAULT 0,
    total_purchases numeric(12,2) DEFAULT 0,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    address text,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.customers OWNER TO postgres;

--
-- Name: kitchen_orders; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.kitchen_orders (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    order_id uuid,
    business_id uuid,
    table_number character varying(20),
    waiter_id uuid,
    status character varying(20) DEFAULT 'pending'::character varying,
    notes text,
    printed_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    completed_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.kitchen_orders OWNER TO postgres;

--
-- Name: licenses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.licenses (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    business_id uuid,
    license_key character varying(100) NOT NULL,
    plan_type character varying(20) DEFAULT 'monthly'::character varying,
    start_date date DEFAULT CURRENT_DATE,
    end_date date,
    is_active boolean DEFAULT true,
    max_branches integer DEFAULT 1,
    max_users integer DEFAULT 5,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.licenses OWNER TO postgres;

--
-- Name: order_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_items (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    order_id uuid,
    product_id uuid,
    product_name character varying(255) NOT NULL,
    quantity integer DEFAULT 1 NOT NULL,
    unit_price numeric(12,2) NOT NULL,
    discount_amount numeric(12,2) DEFAULT 0,
    total_price numeric(12,2) NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.order_items OWNER TO postgres;

--
-- Name: orders; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.orders (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    business_id uuid,
    order_number character varying(50) NOT NULL,
    cashier_id uuid,
    customer_id uuid,
    subtotal numeric(12,2) DEFAULT 0 NOT NULL,
    discount_amount numeric(12,2) DEFAULT 0,
    tax_amount numeric(12,2) DEFAULT 0,
    grand_total numeric(12,2) NOT NULL,
    amount_paid numeric(12,2) DEFAULT 0,
    change_amount numeric(12,2) DEFAULT 0,
    payment_method character varying(50),
    payment_status character varying(20) DEFAULT 'paid'::character varying,
    status character varying(20) DEFAULT 'completed'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    order_type character varying(20) DEFAULT 'dine-in'::character varying
);


ALTER TABLE public.orders OWNER TO postgres;

--
-- Name: parked_orders; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.parked_orders (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    business_id uuid,
    cashier_id uuid,
    park_label character varying(50),
    order_data jsonb NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.parked_orders OWNER TO postgres;

--
-- Name: payments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.payments (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    order_id uuid,
    business_id uuid,
    payment_method character varying(50) NOT NULL,
    amount numeric(12,2) NOT NULL,
    reference_number character varying(100),
    status character varying(20) DEFAULT 'completed'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.payments OWNER TO postgres;

--
-- Name: products; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.products (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    business_id uuid,
    category_id uuid,
    sku character varying(100) NOT NULL,
    barcode character varying(100),
    name character varying(255) NOT NULL,
    cost_price numeric(10,2) DEFAULT 0,
    selling_price numeric(10,2) NOT NULL,
    stock_quantity integer DEFAULT 0,
    low_stock_alert integer DEFAULT 10,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    description text,
    tax_rate numeric(5,2) DEFAULT 0,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    image_url text
);


ALTER TABLE public.products OWNER TO postgres;

--
-- Name: restaurant_tables; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.restaurant_tables (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    business_id uuid,
    table_number character varying(20) NOT NULL,
    capacity integer DEFAULT 4,
    status character varying(20) DEFAULT 'available'::character varying,
    current_order_id uuid,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.restaurant_tables OWNER TO postgres;

--
-- Name: super_admins; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.super_admins (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    username character varying(100) NOT NULL,
    password_hash character varying(255) NOT NULL,
    full_name character varying(200),
    email character varying(255),
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.super_admins OWNER TO postgres;

--
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    business_id uuid,
    username character varying(100) NOT NULL,
    password_hash character varying(255) NOT NULL,
    full_name character varying(200),
    role character varying(20),
    is_active boolean DEFAULT true,
    last_login timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    permissions jsonb DEFAULT '[]'::jsonb,
    CONSTRAINT users_role_check CHECK (((role)::text = ANY ((ARRAY['admin'::character varying, 'manager'::character varying, 'cashier'::character varying])::text[])))
);


ALTER TABLE public.users OWNER TO postgres;

--
-- Data for Name: branches; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.branches (id, business_id, name, address, phone, is_active, created_at) FROM stdin;
7ba27d38-8d93-454a-b105-a79b1457d081	3b6e1888-6d06-419c-aab4-60e42d8261fa	Main Branch	Downtown	123456	t	2026-06-22 22:31:42.012011
\.


--
-- Data for Name: businesses; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.businesses (id, name, phone, currency, tax_rate, is_active, created_at) FROM stdin;
3b6e1888-6d06-419c-aab4-60e42d8261fa	My Store	\N	INR	0.00	t	2026-06-22 12:34:53.670251
91889946-38b8-4487-9974-f3d3e6011acf	My Store	\N	INR	0.00	t	2026-06-22 17:06:28.619278
a5defc17-8b29-487b-b998-13452fd546db	My Store	\N	INR	0.00	t	2026-06-22 17:06:54.542685
\.


--
-- Data for Name: categories; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.categories (id, business_id, name, is_active, created_at) FROM stdin;
a2e9c96f-f7c5-4469-87bf-3d1c43eec0c3	3b6e1888-6d06-419c-aab4-60e42d8261fa	STARTER	t	2026-06-22 14:04:43.017477
e9baabbe-8109-46bd-b6ee-578be61c0979	3b6e1888-6d06-419c-aab4-60e42d8261fa	SOUP	t	2026-06-22 14:04:43.030974
140cd99f-8ba6-4b01-acd1-4b54e1c9e6bd	3b6e1888-6d06-419c-aab4-60e42d8261fa	SALAD	t	2026-06-22 14:04:43.032176
70f26626-5956-4a20-bad4-605835d80382	3b6e1888-6d06-419c-aab4-60e42d8261fa	DIP	t	2026-06-22 14:04:43.033493
d4a75dc2-251e-4c6a-8a3d-1f5d41e66ebb	3b6e1888-6d06-419c-aab4-60e42d8261fa	BURGER	t	2026-06-22 14:04:43.034793
5052cf40-bcfc-4147-a251-53134e306107	3b6e1888-6d06-419c-aab4-60e42d8261fa	WRAP	t	2026-06-22 14:04:43.036173
45fa88dc-7292-4297-9083-fe684ff8f709	3b6e1888-6d06-419c-aab4-60e42d8261fa	SANDWICH	t	2026-06-22 14:04:43.037405
18ebc85c-f146-4392-8ad0-49113c992d65	3b6e1888-6d06-419c-aab4-60e42d8261fa	BROAST	t	2026-06-22 14:04:43.03935
17b2a547-18cd-476b-8acd-5665b7d9ee3c	3b6e1888-6d06-419c-aab4-60e42d8261fa	PIZZA	t	2026-06-22 14:04:43.040467
9d851680-669a-47d9-b0d3-5104ae895ce6	3b6e1888-6d06-419c-aab4-60e42d8261fa	FRIES	t	2026-06-22 14:04:43.04173
b08d6f37-dcfe-42d9-8feb-278d3110e6c2	3b6e1888-6d06-419c-aab4-60e42d8261fa	CHINESE	t	2026-06-22 14:04:43.042415
ae52784c-9276-44b2-a9a5-f6853c6d6858	3b6e1888-6d06-419c-aab4-60e42d8261fa	PASTA	t	2026-06-22 14:04:43.043018
2dcabc95-771f-40cc-ae37-70348f54f5c2	3b6e1888-6d06-419c-aab4-60e42d8261fa	NUGGETS	t	2026-06-22 14:04:43.043633
d04ca76a-78ba-42b1-84cd-69f41733c9b2	3b6e1888-6d06-419c-aab4-60e42d8261fa	FASTFOOD	t	2026-06-22 14:04:43.044231
7aee070e-8177-479a-b7f1-a938cdddccf4	3b6e1888-6d06-419c-aab4-60e42d8261fa	ROAST	t	2026-06-22 14:04:43.044954
9c7134c1-3794-42b8-b0e0-730c51688c9a	3b6e1888-6d06-419c-aab4-60e42d8261fa	RICE	t	2026-06-22 14:04:43.045557
faa52938-a047-4c26-b1f6-867041cda39b	3b6e1888-6d06-419c-aab4-60e42d8261fa	CONTINENTAL	t	2026-06-22 14:04:43.046123
e7be9d0e-7afa-4e93-9716-2ca940518177	3b6e1888-6d06-419c-aab4-60e42d8261fa	BBQ	t	2026-06-22 14:04:43.046708
139002b0-0e92-43b5-9bea-d0161204d289	3b6e1888-6d06-419c-aab4-60e42d8261fa	FISH	t	2026-06-22 14:04:43.047264
4d943302-e775-4079-8c15-b181aba5be05	3b6e1888-6d06-419c-aab4-60e42d8261fa	KARAHI	t	2026-06-22 14:04:43.047827
904dfd9f-5351-4da7-8576-d53a3a2b4a70	3b6e1888-6d06-419c-aab4-60e42d8261fa	PAKISTANI	t	2026-06-22 14:04:43.048385
a021ac76-2bac-4344-8b83-904c232bbd8e	3b6e1888-6d06-419c-aab4-60e42d8261fa	TANDOOR	t	2026-06-22 14:04:43.048932
969230a3-633c-442a-a2cf-384e539dad4e	3b6e1888-6d06-419c-aab4-60e42d8261fa	HANDI	t	2026-06-22 14:04:43.049504
476e2083-ccae-4263-a737-dd71b9f04d3e	3b6e1888-6d06-419c-aab4-60e42d8261fa	MUTTON HANDI	t	2026-06-22 14:04:43.050066
47a672d9-35fe-42a7-84c8-1aa31c0a3d70	3b6e1888-6d06-419c-aab4-60e42d8261fa	PLATTER	t	2026-06-22 14:04:43.050806
867ef45e-26a6-439b-8d47-055d934742bd	3b6e1888-6d06-419c-aab4-60e42d8261fa	VEGETERIAN	t	2026-06-22 14:04:43.051529
bd5e67fe-72cf-4c3d-b493-98c60ba3e2c9	3b6e1888-6d06-419c-aab4-60e42d8261fa	FALOODA	t	2026-06-22 14:04:43.052138
c649c27b-5270-4eaf-84fb-044cd17793e9	3b6e1888-6d06-419c-aab4-60e42d8261fa	MOCKTAIL	t	2026-06-22 14:04:43.052738
50811666-5308-43c1-8cea-b0c77b8e8e7c	3b6e1888-6d06-419c-aab4-60e42d8261fa	HOT BEVERAGES	t	2026-06-22 14:04:43.053362
c8cd544f-670d-48dc-a749-cdd86fe1946f	3b6e1888-6d06-419c-aab4-60e42d8261fa	MILK SHAKES	t	2026-06-22 14:04:43.053939
05ead203-02a0-4214-a4d7-998bfd4b4a65	3b6e1888-6d06-419c-aab4-60e42d8261fa	FRESH JUICE	t	2026-06-22 14:04:43.054562
1797f656-4a12-408d-acfb-ba0f9f57e88b	3b6e1888-6d06-419c-aab4-60e42d8261fa	ICE CREAM	t	2026-06-22 14:04:43.055172
d4e81bcc-71fb-4536-bfa2-b895a285ffde	3b6e1888-6d06-419c-aab4-60e42d8261fa	LASSI	t	2026-06-22 14:04:43.055773
76dbfbcc-12b2-4402-bb96-ea94658e46a5	3b6e1888-6d06-419c-aab4-60e42d8261fa	CHATKHARAY	t	2026-06-22 14:04:43.056346
\.


--
-- Data for Name: customers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.customers (id, business_id, first_name, last_name, phone, email, loyalty_points, total_purchases, created_at, address, updated_at) FROM stdin;
37923a43-5bbd-4c90-9430-e1387c1110ac	3b6e1888-6d06-419c-aab4-60e42d8261fa	Rahul	Sharma	9876543210	\N	0	0.00	2026-06-22 13:30:49.642721	\N	2026-06-22 13:30:49.642721
\.


--
-- Data for Name: kitchen_orders; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.kitchen_orders (id, order_id, business_id, table_number, waiter_id, status, notes, printed_at, completed_at, created_at) FROM stdin;
6cd42283-3f69-47ed-9a0b-22ccc37e7bc4	d8c99784-4e70-4fe5-97ef-29d98648678e	3b6e1888-6d06-419c-aab4-60e42d8261fa	Table 1	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	pending	\N	2026-06-22 14:59:51.948329	\N	2026-06-22 14:59:51.948329
6d31bef4-0c56-4c0d-b39b-4920224bc754	66b36d98-e8b5-49e1-9436-eaa8ea9efc00	3b6e1888-6d06-419c-aab4-60e42d8261fa	Table 1	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	pending	\N	2026-06-22 15:00:51.693209	\N	2026-06-22 15:00:51.693209
852043c0-4d8b-46c0-88ad-131dee665f7f	aad82fb5-7309-4164-8880-0fa1b50f2c48	3b6e1888-6d06-419c-aab4-60e42d8261fa	Table 1	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	pending	\N	2026-06-22 21:16:39.099624	\N	2026-06-22 21:16:39.099624
\.


--
-- Data for Name: licenses; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.licenses (id, business_id, license_key, plan_type, start_date, end_date, is_active, max_branches, max_users, created_at) FROM stdin;
1e1e27d3-1218-429e-93ab-9315e77dfb02	a5defc17-8b29-487b-b998-13452fd546db	POS-4318EC62-MQPGSKK5	monthly	2026-06-22	2026-07-22	t	1	5	2026-06-22 22:03:32.176582
f63101df-e040-4055-9089-f1bdcbdb1af2	91889946-38b8-4487-9974-f3d3e6011acf	POS-AF506E55-MQPGXP7B	monthly	2026-06-22	2026-07-22	t	1	5	2026-06-22 22:07:31.472899
19564694-fe4e-4a24-8d94-2619d1a73db1	3b6e1888-6d06-419c-aab4-60e42d8261fa	POS-AE2DDFE1-MQPGXSR2	monthly	2026-06-22	2026-07-22	t	1	5	2026-06-22 22:07:36.016194
69bf071e-3d19-4306-9292-9503556121ec	a5defc17-8b29-487b-b998-13452fd546db	POS-F293D668-MQPHMM7V	yearly	2026-06-22	2026-08-21	t	1	5	2026-06-22 22:26:53.949133
\.


--
-- Data for Name: order_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_items (id, order_id, product_id, product_name, quantity, unit_price, discount_amount, total_price, created_at) FROM stdin;
18717692-d78a-462e-8c85-2934fe7e0e87	5bfe5647-7e41-4ba9-9727-f2e39b40ffb5	e9b376ba-c1c2-49ed-9308-4d23d8ce1645	Coffee	1	150.00	0.00	150.00	2026-06-22 13:00:32.219958
25d56ea1-992c-4410-b5a0-5dff4e3f9957	db09fae8-92f5-45be-964e-1c9f2928247a	e9b376ba-c1c2-49ed-9308-4d23d8ce1645	Coffee	1	150.00	0.00	150.00	2026-06-22 13:22:56.909923
05aee2d0-9540-4029-9934-baaf3939eb6d	7f2957cf-ceef-450b-a9fe-8b7a76855bfb	e9b376ba-c1c2-49ed-9308-4d23d8ce1645	Coffee	11	150.00	0.00	1650.00	2026-06-22 13:48:27.334012
3499ef84-f38e-4a19-8a75-778e7ef813c5	39214717-2877-4bee-b77c-564032399f81	c6406dae-d575-4bd6-b510-bad956ffbed0	MASALA PANI PURI	999	300.00	0.00	299700.00	2026-06-22 14:12:17.297235
44829f28-fed9-4ec8-8580-27f86002cc14	39214717-2877-4bee-b77c-564032399f81	b313ce35-a7a0-4001-aa7c-bca1a6e4899e	SWEET DAHI PHULKI	999	300.00	0.00	299700.00	2026-06-22 14:12:17.297235
9f40b997-a654-4385-85e5-95ff9c4cf9bb	b3eec6f2-78b0-40dd-93f0-f5096c1eb481	4865ea0e-b80e-43ab-bcba-89d8d8e3ea09	MACRONI MIX CHAT	1	300.00	0.00	300.00	2026-06-22 14:17:58.592226
f32fc7a0-60f4-42ce-942c-621203c68d89	b3eec6f2-78b0-40dd-93f0-f5096c1eb481	abab49f8-9500-45bf-921a-16d97ee61ad6	ICE CREAM DOUBLE SCOUPE	2	400.00	0.00	800.00	2026-06-22 14:17:58.592226
5d47ff3b-b2aa-4ea6-b641-a8d533dd6a52	b3eec6f2-78b0-40dd-93f0-f5096c1eb481	6211fc33-4652-4ed5-9914-dde4ade024e6	APPLE JUICE	1	500.00	0.00	500.00	2026-06-22 14:17:58.592226
8dbb6028-9163-4cdc-9eb2-b88046da9729	ec51f71f-ea84-4e4e-adf9-fcdacf16ceb9	4865ea0e-b80e-43ab-bcba-89d8d8e3ea09	MACRONI MIX CHAT	1	300.00	0.00	300.00	2026-06-22 14:59:10.371902
4f68d11d-8804-44fe-832f-f66a7edf8cd9	ec51f71f-ea84-4e4e-adf9-fcdacf16ceb9	9d5a7c39-b183-47aa-885a-5c09328c49dc	MANGO LASSI	1	250.00	0.00	250.00	2026-06-22 14:59:10.371902
839e3b9b-5005-4373-8404-a6e3aa366a63	ec51f71f-ea84-4e4e-adf9-fcdacf16ceb9	abab49f8-9500-45bf-921a-16d97ee61ad6	ICE CREAM DOUBLE SCOUPE	1	400.00	0.00	400.00	2026-06-22 14:59:10.371902
a1ea8f56-4f59-40cc-89f1-28cf750554bc	d8c99784-4e70-4fe5-97ef-29d98648678e	c6406dae-d575-4bd6-b510-bad956ffbed0	MASALA PANI PURI	2	300.00	0.00	600.00	2026-06-22 14:59:51.905131
452c550d-e332-4c92-9d66-4635c28aba64	66b36d98-e8b5-49e1-9436-eaa8ea9efc00	9d5a7c39-b183-47aa-885a-5c09328c49dc	MANGO LASSI	1	250.00	0.00	250.00	2026-06-22 15:00:51.657695
8446819d-537d-4faf-92b5-7ae85b40b026	66b36d98-e8b5-49e1-9436-eaa8ea9efc00	abab49f8-9500-45bf-921a-16d97ee61ad6	ICE CREAM DOUBLE SCOUPE	2	400.00	0.00	800.00	2026-06-22 15:00:51.657695
a1be95cc-1bd1-44ea-97fd-8d93779d1e51	9326b111-8df1-4ab0-adc9-322ce176c08e	4865ea0e-b80e-43ab-bcba-89d8d8e3ea09	MACRONI MIX CHAT	1	300.00	0.00	300.00	2026-06-22 15:12:56.724546
14f64cca-f087-495a-848e-02c147872863	9326b111-8df1-4ab0-adc9-322ce176c08e	9d5a7c39-b183-47aa-885a-5c09328c49dc	MANGO LASSI	1	250.00	0.00	250.00	2026-06-22 15:12:56.724546
31f093c5-2937-4c33-9794-c244e00e88cd	9326b111-8df1-4ab0-adc9-322ce176c08e	abab49f8-9500-45bf-921a-16d97ee61ad6	ICE CREAM DOUBLE SCOUPE	1	400.00	0.00	400.00	2026-06-22 15:12:56.724546
e36cedeb-ac67-486c-9fc9-362c6e7748ea	7142cb27-710f-41bb-a074-3ccee8d46241	abab49f8-9500-45bf-921a-16d97ee61ad6	ICE CREAM DOUBLE SCOUPE	1	400.00	0.00	400.00	2026-06-22 15:13:30.367362
8786ff65-f1af-4eb6-933d-27b4520d6174	7142cb27-710f-41bb-a074-3ccee8d46241	6211fc33-4652-4ed5-9914-dde4ade024e6	APPLE JUICE	1	500.00	0.00	500.00	2026-06-22 15:13:30.367362
82b5629c-85b3-469a-bb84-1e2de0b3305b	171e3f85-b661-4f17-ad9b-e311dd210fb5	abab49f8-9500-45bf-921a-16d97ee61ad6	ICE CREAM DOUBLE SCOUPE	5	400.00	0.00	2000.00	2026-06-22 15:13:37.608966
efd5f699-4d3c-4878-87c7-5c3a4a217f16	af98f48b-4bce-4fae-9635-e8060be732b0	4865ea0e-b80e-43ab-bcba-89d8d8e3ea09	MACRONI MIX CHAT	1	300.00	0.00	300.00	2026-06-22 15:16:51.935788
94a244b0-446e-45d9-8951-7d054bb251a4	af98f48b-4bce-4fae-9635-e8060be732b0	9d5a7c39-b183-47aa-885a-5c09328c49dc	MANGO LASSI	1	250.00	0.00	250.00	2026-06-22 15:16:51.935788
0a6851e6-f173-42e4-b388-e1d5fc7293e7	af98f48b-4bce-4fae-9635-e8060be732b0	abab49f8-9500-45bf-921a-16d97ee61ad6	ICE CREAM DOUBLE SCOUPE	1	400.00	0.00	400.00	2026-06-22 15:16:51.935788
bca177da-0067-4450-89ef-92e8c671cee7	be6b70ac-09b2-4c90-888d-b29542e4874d	6211fc33-4652-4ed5-9914-dde4ade024e6	APPLE JUICE	1	500.00	0.00	500.00	2026-06-22 15:17:06.728449
57d26efd-f44e-4e2c-a228-e96f306288b7	be6b70ac-09b2-4c90-888d-b29542e4874d	abab49f8-9500-45bf-921a-16d97ee61ad6	ICE CREAM DOUBLE SCOUPE	1	400.00	0.00	400.00	2026-06-22 15:17:06.728449
33d16f8e-4571-44d3-90e4-6dd2f54e9ce8	be6b70ac-09b2-4c90-888d-b29542e4874d	9d5a7c39-b183-47aa-885a-5c09328c49dc	MANGO LASSI	1	250.00	0.00	250.00	2026-06-22 15:17:06.728449
20038eaa-f673-4aa0-991f-d8bac43f2b6c	5e77a105-393a-4b8c-bf96-5378cf005ae0	c6406dae-d575-4bd6-b510-bad956ffbed0	MASALA PANI PURI	1	300.00	0.00	300.00	2026-06-22 15:22:34.308268
3dcb4628-3449-48b0-bf95-1df6350a5b15	5e77a105-393a-4b8c-bf96-5378cf005ae0	4865ea0e-b80e-43ab-bcba-89d8d8e3ea09	MACRONI MIX CHAT	1	300.00	0.00	300.00	2026-06-22 15:22:34.308268
9a4179ff-d243-4ff4-a511-3add6187a567	5e77a105-393a-4b8c-bf96-5378cf005ae0	9d5a7c39-b183-47aa-885a-5c09328c49dc	MANGO LASSI	1	250.00	0.00	250.00	2026-06-22 15:22:34.308268
3a8b38c0-f2d7-4ba2-9753-15812d04c551	5e77a105-393a-4b8c-bf96-5378cf005ae0	abab49f8-9500-45bf-921a-16d97ee61ad6	ICE CREAM DOUBLE SCOUPE	1	400.00	0.00	400.00	2026-06-22 15:22:34.308268
d5154ff9-3655-44c1-868d-f593fa472107	8cc4a7eb-2944-4b53-8350-f26a061a206d	9d5a7c39-b183-47aa-885a-5c09328c49dc	MANGO LASSI	1	250.00	0.00	250.00	2026-06-22 15:26:01.952718
1a0f55ae-f86c-4785-93a2-2f5dac1c63bf	8cc4a7eb-2944-4b53-8350-f26a061a206d	4865ea0e-b80e-43ab-bcba-89d8d8e3ea09	MACRONI MIX CHAT	1	300.00	0.00	300.00	2026-06-22 15:26:01.952718
70a5a09e-ea8c-4e09-8e36-b4aaa915a34f	8cc4a7eb-2944-4b53-8350-f26a061a206d	abab49f8-9500-45bf-921a-16d97ee61ad6	ICE CREAM DOUBLE SCOUPE	2	400.00	0.00	800.00	2026-06-22 15:26:01.952718
049c34b0-14c1-4c4b-9ffa-1d1a1e1554d8	5209ba05-0d10-43a9-a905-111b59735b5d	4865ea0e-b80e-43ab-bcba-89d8d8e3ea09	MACRONI MIX CHAT	1	300.00	0.00	300.00	2026-06-22 15:36:59.860713
b2dcc38d-b2bd-4034-8b98-a061edcf82d4	5209ba05-0d10-43a9-a905-111b59735b5d	9d5a7c39-b183-47aa-885a-5c09328c49dc	MANGO LASSI	1	250.00	0.00	250.00	2026-06-22 15:36:59.860713
28fb2b1b-4a1b-4c72-9af8-76c451929d7f	5209ba05-0d10-43a9-a905-111b59735b5d	abab49f8-9500-45bf-921a-16d97ee61ad6	ICE CREAM DOUBLE SCOUPE	1	400.00	0.00	400.00	2026-06-22 15:36:59.860713
29e18fd4-b92e-4af1-afab-c8f61c6b6e79	5209ba05-0d10-43a9-a905-111b59735b5d	6211fc33-4652-4ed5-9914-dde4ade024e6	APPLE JUICE	1	500.00	0.00	500.00	2026-06-22 15:36:59.860713
ed14c268-5e32-4258-9189-cb6ae60799af	72b73f43-e3f3-47e9-a9bb-7c40b4a2eff2	4865ea0e-b80e-43ab-bcba-89d8d8e3ea09	MACRONI MIX CHAT	1	300.00	0.00	300.00	2026-06-22 15:45:35.914828
97ab0a22-f9ee-4e97-879a-2f7c5b52064b	72b73f43-e3f3-47e9-a9bb-7c40b4a2eff2	9d5a7c39-b183-47aa-885a-5c09328c49dc	MANGO LASSI	1	250.00	0.00	250.00	2026-06-22 15:45:35.914828
f80c60c6-f7a8-4a65-bcdc-74feee886727	72b73f43-e3f3-47e9-a9bb-7c40b4a2eff2	abab49f8-9500-45bf-921a-16d97ee61ad6	ICE CREAM DOUBLE SCOUPE	1	400.00	0.00	400.00	2026-06-22 15:45:35.914828
8be5e5cf-5706-4833-96d8-c39b4556b5c6	44237b10-d84c-4c89-a13c-3ee51624397d	4865ea0e-b80e-43ab-bcba-89d8d8e3ea09	MACRONI MIX CHAT	1	300.00	0.00	300.00	2026-06-22 15:53:52.995597
b7369c82-4194-43f5-aab6-e0a9ecd01043	44237b10-d84c-4c89-a13c-3ee51624397d	9d5a7c39-b183-47aa-885a-5c09328c49dc	MANGO LASSI	1	250.00	0.00	250.00	2026-06-22 15:53:52.995597
8786b43d-4756-46ce-b5e8-8241262c210e	89fab8c0-c049-481c-86b6-d5d9c6af4e5e	6211fc33-4652-4ed5-9914-dde4ade024e6	APPLE JUICE	1	500.00	0.00	500.00	2026-06-22 15:59:24.143507
a1ca5402-1325-4cc7-9ce9-a8c206da12ca	89fab8c0-c049-481c-86b6-d5d9c6af4e5e	abab49f8-9500-45bf-921a-16d97ee61ad6	ICE CREAM DOUBLE SCOUPE	1	400.00	0.00	400.00	2026-06-22 15:59:24.143507
a115ea81-b637-4f11-9c88-dbf6a2bea2a9	89fab8c0-c049-481c-86b6-d5d9c6af4e5e	311a310f-d1b8-49c2-a192-2165f96a1ad6	LASI SWEET	1	200.00	0.00	200.00	2026-06-22 15:59:24.143507
68c6a9f3-a0a5-4515-9e28-1928c2e877a6	89fab8c0-c049-481c-86b6-d5d9c6af4e5e	99fbad21-c02f-4c51-953c-907ee03e4fad	PEACH JUICE	1	500.00	0.00	500.00	2026-06-22 15:59:24.143507
742668a3-514e-406e-8469-6de838c2b6fb	fb1513c1-2905-4e8d-8e43-8c1ccc6975ca	c6406dae-d575-4bd6-b510-bad956ffbed0	MASALA PANI PURI	1	300.00	0.00	300.00	2026-06-22 16:01:48.720485
4ca1d571-86d3-4942-9f2b-4631bd0a4143	fb1513c1-2905-4e8d-8e43-8c1ccc6975ca	4865ea0e-b80e-43ab-bcba-89d8d8e3ea09	MACRONI MIX CHAT	1	300.00	0.00	300.00	2026-06-22 16:01:48.720485
0001f217-a73e-4217-a874-33b52f09c61f	fb1513c1-2905-4e8d-8e43-8c1ccc6975ca	9d5a7c39-b183-47aa-885a-5c09328c49dc	MANGO LASSI	1	250.00	0.00	250.00	2026-06-22 16:01:48.720485
84f0743f-ecad-43b0-b3c2-6a8ca4b457bc	fb1513c1-2905-4e8d-8e43-8c1ccc6975ca	5b3afb3f-6c37-49f2-b03d-6d05cfb6ca9e	MIX CHANA CHAT	1	300.00	0.00	300.00	2026-06-22 16:01:48.720485
cc828fd6-e357-4fce-a670-2de4239e7ecf	0e108410-41ee-47df-887a-045a33ed77e8	4865ea0e-b80e-43ab-bcba-89d8d8e3ea09	MACRONI MIX CHAT	1	300.00	0.00	300.00	2026-06-22 16:02:15.938293
31b21bfc-bbfc-4e09-adf1-e63d9569c67c	0e108410-41ee-47df-887a-045a33ed77e8	abab49f8-9500-45bf-921a-16d97ee61ad6	ICE CREAM DOUBLE SCOUPE	3	400.00	0.00	1200.00	2026-06-22 16:02:15.938293
e3cb1d2a-3784-4bdd-97bc-4ef0b68fade0	0e108410-41ee-47df-887a-045a33ed77e8	6211fc33-4652-4ed5-9914-dde4ade024e6	APPLE JUICE	1	500.00	0.00	500.00	2026-06-22 16:02:15.938293
2bef0772-cfbb-43be-87d4-1768e220160d	1f9ef64e-7a88-446c-b05b-92b293dc3916	c6406dae-d575-4bd6-b510-bad956ffbed0	MASALA PANI PURI	1	300.00	0.00	300.00	2026-06-22 16:05:37.149674
ae9c6fc1-1a08-41e2-8b07-325b0d37e644	1f9ef64e-7a88-446c-b05b-92b293dc3916	4865ea0e-b80e-43ab-bcba-89d8d8e3ea09	MACRONI MIX CHAT	1	300.00	0.00	300.00	2026-06-22 16:05:37.149674
2221d15b-fb53-40c3-89ba-b8f0c30dd082	1f9ef64e-7a88-446c-b05b-92b293dc3916	9d5a7c39-b183-47aa-885a-5c09328c49dc	MANGO LASSI	1	250.00	0.00	250.00	2026-06-22 16:05:37.149674
c6fa7a81-7303-4abd-8db2-9af8caef2faf	5a9dca10-ccbe-4188-81f6-cbc7ae079653	4865ea0e-b80e-43ab-bcba-89d8d8e3ea09	MACRONI MIX CHAT	1	300.00	0.00	300.00	2026-06-22 16:07:16.675344
5c30a0fe-7954-4f6f-9990-f11dbf22035c	5a9dca10-ccbe-4188-81f6-cbc7ae079653	9d5a7c39-b183-47aa-885a-5c09328c49dc	MANGO LASSI	1	250.00	0.00	250.00	2026-06-22 16:07:16.675344
913674a6-0564-4c3b-a214-7ce30b56c19e	bacca68c-c39b-409b-9764-211bcdf31e70	abab49f8-9500-45bf-921a-16d97ee61ad6	ICE CREAM DOUBLE SCOUPE	1	400.00	0.00	400.00	2026-06-22 16:08:38.351004
a8a8989b-cc7b-4aa5-b422-e1fed82d5d5d	48b4ca29-dd64-4f27-ad1e-e9f9ebfee4ec	c6406dae-d575-4bd6-b510-bad956ffbed0	MASALA PANI PURI	1	300.00	0.00	300.00	2026-06-22 16:14:25.751725
b4006ebf-7708-40d7-bdcd-3309155fcd7b	48b4ca29-dd64-4f27-ad1e-e9f9ebfee4ec	4865ea0e-b80e-43ab-bcba-89d8d8e3ea09	MACRONI MIX CHAT	1	300.00	0.00	300.00	2026-06-22 16:14:25.751725
0060c65c-9208-41ae-9368-60fa6d9d7114	bd702c5b-8903-4578-b600-37e4812a830a	c6406dae-d575-4bd6-b510-bad956ffbed0	MASALA PANI PURI	1	300.00	0.00	300.00	2026-06-22 16:17:38.323069
201b6035-58e9-4590-93d5-5957bf8b38a6	f450b1d2-c9bf-4180-92e5-7b933641dbc0	c6406dae-d575-4bd6-b510-bad956ffbed0	MASALA PANI PURI	1	300.00	0.00	300.00	2026-06-22 16:19:20.382447
15051d51-967d-4e28-8c77-0a3d2dae1825	ff4b05cf-2463-486b-9aec-8f6d68fc7db3	9d5a7c39-b183-47aa-885a-5c09328c49dc	MANGO LASSI	1	250.00	0.00	250.00	2026-06-22 16:23:16.968105
a1aaf69c-1061-4cdd-b481-245190869b44	cff052fa-26f5-4cd5-add5-ee1d793d92ff	4865ea0e-b80e-43ab-bcba-89d8d8e3ea09	MACRONI MIX CHAT	1	300.00	0.00	300.00	2026-06-22 16:25:35.300369
4e170275-6980-41f3-87ba-e362212ac3db	4a06bd85-8be2-417a-83fc-260672642fe5	c6406dae-d575-4bd6-b510-bad956ffbed0	MASALA PANI PURI	1	300.00	0.00	300.00	2026-06-22 16:26:17.831103
0b6cb574-2e87-4aa2-a8de-586feef43d8b	98468fbc-a7f6-489e-b66f-4ad7476abb5e	4865ea0e-b80e-43ab-bcba-89d8d8e3ea09	MACRONI MIX CHAT	1	300.00	0.00	300.00	2026-06-22 16:27:50.294708
4cf8797d-c680-4a07-ae06-74316d391044	ae3b0d9a-68ab-4c64-a6b8-e6e761fde4a5	9d5a7c39-b183-47aa-885a-5c09328c49dc	MANGO LASSI	1	250.00	0.00	250.00	2026-06-22 16:29:04.701287
4df46591-0ecf-412b-92ae-a776b9a9e535	66df0158-a4b0-4bf9-9c5c-2b4dcda5a389	4865ea0e-b80e-43ab-bcba-89d8d8e3ea09	MACRONI MIX CHAT	1	300.00	0.00	300.00	2026-06-22 16:29:36.8909
aa5ce345-9fa3-4fe0-ab67-14d38bfd2f97	56d4a459-d322-4257-8d4f-63286202d857	960137ac-8855-49a8-9f45-f99bf56cfcc1	SWEET PANI PURI	1	300.00	0.00	300.00	2026-06-22 16:31:30.378365
5d923403-cdd0-4106-b274-bdd44f9bed0b	1c9a8092-cd9d-4c46-8686-d4f2114a4989	4865ea0e-b80e-43ab-bcba-89d8d8e3ea09	MACRONI MIX CHAT	1	300.00	0.00	300.00	2026-06-22 16:37:30.328814
0107a8b9-6ae3-4b8e-88aa-4479e20847b9	975bc8b0-a523-48dd-9450-1ca129f4a173	960137ac-8855-49a8-9f45-f99bf56cfcc1	SWEET PANI PURI	1	300.00	0.00	300.00	2026-06-22 16:41:27.848858
8ded65a4-93c5-4476-b9a1-f029415946a6	59cbc397-6bc9-4625-abb8-966357b5fdcf	c6406dae-d575-4bd6-b510-bad956ffbed0	MASALA PANI PURI	1	300.00	0.00	300.00	2026-06-22 16:49:44.952167
b23e7689-5fcf-4ef1-a7e5-59eb67f68828	5b635e6e-eb56-4376-b0fc-0a3303a2efb8	4865ea0e-b80e-43ab-bcba-89d8d8e3ea09	MACRONI MIX CHAT	1	300.00	0.00	300.00	2026-06-22 16:54:49.238862
f08e8fc9-d0d4-4887-9b67-8b8943d0d6e1	aad82fb5-7309-4164-8880-0fa1b50f2c48	c6406dae-d575-4bd6-b510-bad956ffbed0	MASALA PANI PURI	13	300.00	0.00	3900.00	2026-06-22 21:16:38.987922
c56740a8-e67a-4668-bec8-fe5edd0fb35e	166175af-63e8-45c1-930d-9988380b39e2	c6406dae-d575-4bd6-b510-bad956ffbed0	MASALA PANI PURI	1	300.00	0.00	300.00	2026-06-22 21:36:39.61831
c75027a4-5b9e-4f9b-8a7a-707419c6e3b9	166175af-63e8-45c1-930d-9988380b39e2	4865ea0e-b80e-43ab-bcba-89d8d8e3ea09	MACRONI MIX CHAT	1	300.00	0.00	300.00	2026-06-22 21:36:39.61831
46cd1267-4431-4f3c-85d7-0ef139e15efa	166175af-63e8-45c1-930d-9988380b39e2	9d5a7c39-b183-47aa-885a-5c09328c49dc	MANGO LASSI	1	250.00	0.00	250.00	2026-06-22 21:36:39.61831
dfdb670a-2f73-4203-92b1-af530ea676e3	166175af-63e8-45c1-930d-9988380b39e2	5b3afb3f-6c37-49f2-b03d-6d05cfb6ca9e	MIX CHANA CHAT	1	300.00	0.00	300.00	2026-06-22 21:36:39.61831
0c826550-6b95-46e0-b529-263bb47ce609	bc8695c5-f610-4ca9-9b5b-6dceb10792d8	4865ea0e-b80e-43ab-bcba-89d8d8e3ea09	MACRONI MIX CHAT	1	300.00	0.00	300.00	2026-06-22 23:07:52.140529
4eb4c060-1a7f-45e2-a875-b8170736c576	bc8695c5-f610-4ca9-9b5b-6dceb10792d8	9d5a7c39-b183-47aa-885a-5c09328c49dc	MANGO LASSI	1	250.00	0.00	250.00	2026-06-22 23:07:52.140529
3a7ee8c2-644d-4820-bd29-93a4aa3fb7f9	bc8695c5-f610-4ca9-9b5b-6dceb10792d8	311a310f-d1b8-49c2-a192-2165f96a1ad6	LASI SWEET	1	200.00	0.00	200.00	2026-06-22 23:07:52.140529
7649b61e-6822-48af-b988-0838159cc73c	bc8695c5-f610-4ca9-9b5b-6dceb10792d8	6211fc33-4652-4ed5-9914-dde4ade024e6	APPLE JUICE	1	500.00	0.00	500.00	2026-06-22 23:07:52.140529
\.


--
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.orders (id, business_id, order_number, cashier_id, customer_id, subtotal, discount_amount, tax_amount, grand_total, amount_paid, change_amount, payment_method, payment_status, status, created_at, order_type) FROM stdin;
5bfe5647-7e41-4ba9-9727-f2e39b40ffb5	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782115232220	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	150.00	0.00	0.00	150.00	150.00	0.00	cash	paid	completed	2026-06-22 13:00:32.219958	dine-in
db09fae8-92f5-45be-964e-1c9f2928247a	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782116576909	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	150.00	0.00	0.00	150.00	177.00	27.00	cash	paid	completed	2026-06-22 13:22:56.909923	dine-in
7f2957cf-ceef-450b-a9fe-8b7a76855bfb	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782118107333	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	1650.00	0.00	0.00	1650.00	1947.00	297.00	cash	paid	completed	2026-06-22 13:48:27.334012	dine-in
39214717-2877-4bee-b77c-564032399f81	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782119537296	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	599400.00	0.00	0.00	599400.00	707292.00	107892.00	cash	paid	completed	2026-06-22 14:12:17.297235	dine-in
b3eec6f2-78b0-40dd-93f0-f5096c1eb481	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782119878592	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	1600.00	0.00	0.00	1600.00	1888.00	288.00	cash	paid	completed	2026-06-22 14:17:58.592226	dine-in
ec51f71f-ea84-4e4e-adf9-fcdacf16ceb9	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782122350371	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	950.00	0.00	0.00	950.00	1121.00	171.00	cash	paid	completed	2026-06-22 14:59:10.371902	dine-in
d8c99784-4e70-4fe5-97ef-29d98648678e	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782122391904	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	600.00	0.00	0.00	600.00	708.00	108.00	cash	paid	completed	2026-06-22 14:59:51.905131	dine-in
66b36d98-e8b5-49e1-9436-eaa8ea9efc00	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782122451657	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	1050.00	0.00	0.00	1050.00	1239.00	189.00	cash	paid	completed	2026-06-22 15:00:51.657695	dine-in
9326b111-8df1-4ab0-adc9-322ce176c08e	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782123176723	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	950.00	0.00	0.00	950.00	1121.00	171.00	cash	paid	completed	2026-06-22 15:12:56.724546	dine-in
7142cb27-710f-41bb-a074-3ccee8d46241	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782123210366	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	900.00	0.00	0.00	900.00	1062.00	162.00	cash	paid	completed	2026-06-22 15:13:30.367362	dine-in
171e3f85-b661-4f17-ad9b-e311dd210fb5	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782123217608	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	2000.00	0.00	0.00	2000.00	2360.00	360.00	cash	paid	completed	2026-06-22 15:13:37.608966	dine-in
af98f48b-4bce-4fae-9635-e8060be732b0	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782123411935	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	950.00	0.00	0.00	950.00	1121.00	171.00	cash	paid	completed	2026-06-22 15:16:51.935788	dine-in
be6b70ac-09b2-4c90-888d-b29542e4874d	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782123426728	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	1150.00	0.00	0.00	1150.00	1357.00	207.00	cash	paid	completed	2026-06-22 15:17:06.728449	dine-in
5e77a105-393a-4b8c-bf96-5378cf005ae0	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782123754308	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	1250.00	0.00	0.00	1250.00	1475.00	225.00	cash	paid	completed	2026-06-22 15:22:34.308268	dine-in
8cc4a7eb-2944-4b53-8350-f26a061a206d	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782123961952	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	1350.00	0.00	0.00	1350.00	1593.00	243.00	cash	paid	completed	2026-06-22 15:26:01.952718	dine-in
5209ba05-0d10-43a9-a905-111b59735b5d	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782124619859	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	1450.00	0.00	0.00	1450.00	1711.00	261.00	cash	paid	completed	2026-06-22 15:36:59.860713	dine-in
72b73f43-e3f3-47e9-a9bb-7c40b4a2eff2	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782125135914	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	950.00	0.00	0.00	950.00	1121.00	171.00	cash	paid	completed	2026-06-22 15:45:35.914828	dine-in
44237b10-d84c-4c89-a13c-3ee51624397d	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782125632995	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	550.00	0.00	0.00	550.00	649.00	99.00	cash	paid	completed	2026-06-22 15:53:52.995597	dine-in
89fab8c0-c049-481c-86b6-d5d9c6af4e5e	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782125964143	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	1600.00	0.00	0.00	1600.00	1888.00	288.00	cash	paid	completed	2026-06-22 15:59:24.143507	dine-in
fb1513c1-2905-4e8d-8e43-8c1ccc6975ca	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782126108720	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	1150.00	0.00	0.00	1150.00	1357.00	207.00	cash	paid	completed	2026-06-22 16:01:48.720485	dine-in
0e108410-41ee-47df-887a-045a33ed77e8	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782126135938	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	2000.00	0.00	0.00	2000.00	2360.00	360.00	cash	paid	completed	2026-06-22 16:02:15.938293	dine-in
1f9ef64e-7a88-446c-b05b-92b293dc3916	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782126337149	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	850.00	0.00	0.00	850.00	1003.00	153.00	cash	paid	completed	2026-06-22 16:05:37.149674	dine-in
5a9dca10-ccbe-4188-81f6-cbc7ae079653	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782126436675	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	550.00	0.00	0.00	550.00	649.00	99.00	cash	paid	completed	2026-06-22 16:07:16.675344	dine-in
bacca68c-c39b-409b-9764-211bcdf31e70	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782126518351	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	400.00	0.00	0.00	400.00	472.00	72.00	cash	paid	completed	2026-06-22 16:08:38.351004	dine-in
48b4ca29-dd64-4f27-ad1e-e9f9ebfee4ec	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782126865751	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	600.00	0.00	0.00	600.00	708.00	108.00	cash	paid	completed	2026-06-22 16:14:25.751725	dine-in
bd702c5b-8903-4578-b600-37e4812a830a	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782127058323	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	300.00	0.00	0.00	300.00	354.00	54.00	cash	paid	completed	2026-06-22 16:17:38.323069	dine-in
f450b1d2-c9bf-4180-92e5-7b933641dbc0	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782127160382	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	300.00	0.00	0.00	300.00	354.00	54.00	cash	paid	completed	2026-06-22 16:19:20.382447	dine-in
ff4b05cf-2463-486b-9aec-8f6d68fc7db3	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782127396968	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	250.00	0.00	0.00	250.00	295.00	45.00	cash	paid	completed	2026-06-22 16:23:16.968105	dine-in
cff052fa-26f5-4cd5-add5-ee1d793d92ff	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782127535299	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	300.00	0.00	0.00	300.00	354.00	54.00	cash	paid	completed	2026-06-22 16:25:35.300369	dine-in
4a06bd85-8be2-417a-83fc-260672642fe5	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782127577830	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	300.00	0.00	0.00	300.00	354.00	54.00	cash	paid	completed	2026-06-22 16:26:17.831103	dine-in
98468fbc-a7f6-489e-b66f-4ad7476abb5e	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782127670294	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	300.00	0.00	0.00	300.00	354.00	54.00	cash	paid	completed	2026-06-22 16:27:50.294708	dine-in
ae3b0d9a-68ab-4c64-a6b8-e6e761fde4a5	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782127744701	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	250.00	0.00	0.00	250.00	295.00	45.00	cash	paid	completed	2026-06-22 16:29:04.701287	dine-in
66df0158-a4b0-4bf9-9c5c-2b4dcda5a389	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782127776891	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	300.00	0.00	0.00	300.00	354.00	54.00	cash	paid	completed	2026-06-22 16:29:36.8909	dine-in
56d4a459-d322-4257-8d4f-63286202d857	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782127890377	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	300.00	0.00	0.00	300.00	354.00	54.00	cash	paid	completed	2026-06-22 16:31:30.378365	dine-in
1c9a8092-cd9d-4c46-8686-d4f2114a4989	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782128250328	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	300.00	0.00	0.00	300.00	354.00	54.00	cash	paid	completed	2026-06-22 16:37:30.328814	dine-in
975bc8b0-a523-48dd-9450-1ca129f4a173	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782128487848	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	300.00	0.00	0.00	300.00	354.00	54.00	cash	paid	completed	2026-06-22 16:41:27.848858	dine-in
59cbc397-6bc9-4625-abb8-966357b5fdcf	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782128984951	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	300.00	0.00	0.00	300.00	354.00	54.00	cash	paid	completed	2026-06-22 16:49:44.952167	dine-in
5b635e6e-eb56-4376-b0fc-0a3303a2efb8	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782129289238	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	300.00	0.00	0.00	300.00	354.00	54.00	cash	paid	completed	2026-06-22 16:54:49.238862	dine-in
aad82fb5-7309-4164-8880-0fa1b50f2c48	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782144998987	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	3900.00	0.00	0.00	3900.00	4602.00	702.00	cash	paid	completed	2026-06-22 21:16:38.987922	dine-in
166175af-63e8-45c1-930d-9988380b39e2	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782146199618	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	1150.00	0.00	0.00	1150.00	1357.00	207.00	cash	paid	completed	2026-06-22 21:36:39.61831	dine-in
bc8695c5-f610-4ca9-9b5b-6dceb10792d8	3b6e1888-6d06-419c-aab4-60e42d8261fa	INV-1782151672140	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	\N	1250.00	0.00	0.00	1250.00	1475.00	225.00	cash	paid	completed	2026-06-22 23:07:52.140529	dine-in
\.


--
-- Data for Name: parked_orders; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.parked_orders (id, business_id, cashier_id, park_label, order_data, created_at) FROM stdin;
b195af46-dcba-418a-b96b-2b85148a973d	3b6e1888-6d06-419c-aab4-60e42d8261fa	b3dd108f-48f2-4945-9ef5-ca2df2203ca7	Park 9:16:58 PM	{"items": [{"id": "9d5a7c39-b183-47aa-885a-5c09328c49dc", "sku": "SKU-355", "name": "MANGO LASSI", "barcode": null, "quantity": 4, "tax_rate": "0.00", "image_url": null, "is_active": true, "cost_price": "0.00", "created_at": "2026-06-22T09:04:43.322Z", "updated_at": "2026-06-22T09:04:43.322Z", "business_id": "3b6e1888-6d06-419c-aab4-60e42d8261fa", "category_id": "d4e81bcc-71fb-4536-bfa2-b895a285ffde", "description": null, "category_name": "LASSI", "selling_price": "250.00", "stock_quantity": 984, "low_stock_alert": 10}], "discountType": "none", "discountValue": 0, "selectedTable": null, "selectedCustomer": null}	2026-06-22 21:16:58.167049
\.


--
-- Data for Name: payments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.payments (id, order_id, business_id, payment_method, amount, reference_number, status, created_at) FROM stdin;
52680e5e-a3a2-4b33-832e-5627181ce887	5bfe5647-7e41-4ba9-9727-f2e39b40ffb5	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	150.00	\N	completed	2026-06-22 13:00:32.219958
5a79e54f-5e50-44b3-abde-0a06ee3354d6	db09fae8-92f5-45be-964e-1c9f2928247a	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	177.00	\N	completed	2026-06-22 13:22:56.909923
87af37f1-bdea-4493-a315-ba6918e06c4b	7f2957cf-ceef-450b-a9fe-8b7a76855bfb	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	1947.00	\N	completed	2026-06-22 13:48:27.334012
ebc096ff-8eb7-4a2b-a340-d1c59c6d2097	39214717-2877-4bee-b77c-564032399f81	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	707292.00	\N	completed	2026-06-22 14:12:17.297235
8a84d90e-a12c-4bfb-bbf4-6e662a6387cb	b3eec6f2-78b0-40dd-93f0-f5096c1eb481	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	1888.00	\N	completed	2026-06-22 14:17:58.592226
41828782-3670-4be7-b588-b3449728194f	ec51f71f-ea84-4e4e-adf9-fcdacf16ceb9	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	1121.00	\N	completed	2026-06-22 14:59:10.371902
c82629d5-5039-4419-bef4-513d5e3ccf64	d8c99784-4e70-4fe5-97ef-29d98648678e	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	708.00	\N	completed	2026-06-22 14:59:51.905131
ba5b4071-7d34-4f28-b839-55816c37d77e	66b36d98-e8b5-49e1-9436-eaa8ea9efc00	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	1239.00	\N	completed	2026-06-22 15:00:51.657695
5f645ef9-6e22-4d16-9549-1e174f076d81	9326b111-8df1-4ab0-adc9-322ce176c08e	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	1121.00	\N	completed	2026-06-22 15:12:56.724546
a566bb14-7eee-460d-9eae-b68a964b5eab	7142cb27-710f-41bb-a074-3ccee8d46241	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	1062.00	\N	completed	2026-06-22 15:13:30.367362
fcdf6fd7-3545-4dbb-88c7-e407855118c9	171e3f85-b661-4f17-ad9b-e311dd210fb5	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	2360.00	\N	completed	2026-06-22 15:13:37.608966
9603a9ab-f5dd-4389-83d3-8d9f5d8dd011	af98f48b-4bce-4fae-9635-e8060be732b0	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	1121.00	\N	completed	2026-06-22 15:16:51.935788
c05cf66a-b409-4b4f-a98c-43a4af0452f9	be6b70ac-09b2-4c90-888d-b29542e4874d	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	1357.00	\N	completed	2026-06-22 15:17:06.728449
2b0f6e78-51af-459f-a2b5-4a82bd4f4afa	5e77a105-393a-4b8c-bf96-5378cf005ae0	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	1475.00	\N	completed	2026-06-22 15:22:34.308268
4e643a55-ce83-4d6d-aa1e-bbc8f94dc18d	8cc4a7eb-2944-4b53-8350-f26a061a206d	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	1593.00	\N	completed	2026-06-22 15:26:01.952718
529fbced-c232-483a-898f-ce3b9886565f	5209ba05-0d10-43a9-a905-111b59735b5d	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	1711.00	\N	completed	2026-06-22 15:36:59.860713
4d8e0bd9-4f28-4b3b-b5fe-44b62a4b84f3	72b73f43-e3f3-47e9-a9bb-7c40b4a2eff2	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	1121.00	\N	completed	2026-06-22 15:45:35.914828
bf5c1fee-2f77-4b08-a6dd-0d8b20a27445	44237b10-d84c-4c89-a13c-3ee51624397d	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	649.00	\N	completed	2026-06-22 15:53:52.995597
e0e7c88a-218e-43d6-b691-47ac52ddef4d	89fab8c0-c049-481c-86b6-d5d9c6af4e5e	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	1888.00	\N	completed	2026-06-22 15:59:24.143507
31d45aa1-63cb-467c-9fab-96de70ecfed1	fb1513c1-2905-4e8d-8e43-8c1ccc6975ca	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	1357.00	\N	completed	2026-06-22 16:01:48.720485
dc7c5c51-c86c-4ba8-a7b2-bd6ac9690f04	0e108410-41ee-47df-887a-045a33ed77e8	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	2360.00	\N	completed	2026-06-22 16:02:15.938293
77ae620f-22c1-48b7-be7a-fb44ce278b5a	1f9ef64e-7a88-446c-b05b-92b293dc3916	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	1003.00	\N	completed	2026-06-22 16:05:37.149674
d95e9b1b-f216-422a-8f1a-1dee6ce398ff	5a9dca10-ccbe-4188-81f6-cbc7ae079653	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	649.00	\N	completed	2026-06-22 16:07:16.675344
4a04c691-0305-43f7-90ce-d17b92a05a9a	bacca68c-c39b-409b-9764-211bcdf31e70	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	472.00	\N	completed	2026-06-22 16:08:38.351004
e045d3c7-bcbc-4910-95f1-60b5be7fde4a	48b4ca29-dd64-4f27-ad1e-e9f9ebfee4ec	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	708.00	\N	completed	2026-06-22 16:14:25.751725
5586b712-f524-4178-85c1-8e9f6be6cfa5	bd702c5b-8903-4578-b600-37e4812a830a	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	354.00	\N	completed	2026-06-22 16:17:38.323069
b10ca64f-c7ac-4d73-8e5e-280aa8585ba5	f450b1d2-c9bf-4180-92e5-7b933641dbc0	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	354.00	\N	completed	2026-06-22 16:19:20.382447
c02b13e4-14dc-4789-bc64-4f158e4bdd2b	ff4b05cf-2463-486b-9aec-8f6d68fc7db3	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	295.00	\N	completed	2026-06-22 16:23:16.968105
9a3bc92c-bab5-4059-a884-87e07858a7d5	cff052fa-26f5-4cd5-add5-ee1d793d92ff	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	354.00	\N	completed	2026-06-22 16:25:35.300369
427cfedf-86f3-4e11-9f03-68972ad24aba	4a06bd85-8be2-417a-83fc-260672642fe5	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	354.00	\N	completed	2026-06-22 16:26:17.831103
da5cac63-2e23-4bec-a6d4-079d670bb483	98468fbc-a7f6-489e-b66f-4ad7476abb5e	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	354.00	\N	completed	2026-06-22 16:27:50.294708
3ee700a1-c7ae-4ada-9101-e7481ee77215	ae3b0d9a-68ab-4c64-a6b8-e6e761fde4a5	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	295.00	\N	completed	2026-06-22 16:29:04.701287
10d777d5-e3fc-46ff-9536-fd74e12f8135	66df0158-a4b0-4bf9-9c5c-2b4dcda5a389	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	354.00	\N	completed	2026-06-22 16:29:36.8909
8fc835f7-96fe-4589-9f7c-b13ea3cd965c	56d4a459-d322-4257-8d4f-63286202d857	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	354.00	\N	completed	2026-06-22 16:31:30.378365
79f73624-014e-47f7-9dbd-7c802a82a68b	1c9a8092-cd9d-4c46-8686-d4f2114a4989	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	354.00	\N	completed	2026-06-22 16:37:30.328814
f9c2ec45-048f-45c1-8b7e-fe26f408839c	975bc8b0-a523-48dd-9450-1ca129f4a173	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	354.00	\N	completed	2026-06-22 16:41:27.848858
a0dabc5a-b16a-46d7-9fa3-789d5c928481	59cbc397-6bc9-4625-abb8-966357b5fdcf	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	354.00	\N	completed	2026-06-22 16:49:44.952167
1bf75730-e60c-4374-9a64-53c03ee10a4e	5b635e6e-eb56-4376-b0fc-0a3303a2efb8	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	354.00	\N	completed	2026-06-22 16:54:49.238862
81ae2a13-06e3-48a0-9b61-a3f0265a65a1	aad82fb5-7309-4164-8880-0fa1b50f2c48	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	4602.00	\N	completed	2026-06-22 21:16:38.987922
6dfed5f4-d6d8-47ea-b634-c78e46a5d6ef	166175af-63e8-45c1-930d-9988380b39e2	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	1357.00	\N	completed	2026-06-22 21:36:39.61831
4d317666-1795-4b33-ace5-5f77e248703d	bc8695c5-f610-4ca9-9b5b-6dceb10792d8	3b6e1888-6d06-419c-aab4-60e42d8261fa	cash	1475.00	\N	completed	2026-06-22 23:07:52.140529
\.


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.products (id, business_id, category_id, sku, barcode, name, cost_price, selling_price, stock_quantity, low_stock_alert, is_active, created_at, description, tax_rate, updated_at, image_url) FROM stdin;
e9b376ba-c1c2-49ed-9308-4d23d8ce1645	3b6e1888-6d06-419c-aab4-60e42d8261fa	\N	CF-001	1234567890	Coffee	100.00	150.00	999	10	t	2026-06-22 12:44:18.097446	\N	18.00	2026-06-22 12:44:18.097446	\N
612e8d4b-a4c5-4d73-90fe-b2f6fa3370b9	3b6e1888-6d06-419c-aab4-60e42d8261fa	a2e9c96f-f7c5-4469-87bf-3d1c43eec0c3	SKU-1	\N	FINGER FISH 6 PCS HALF	0.00	1200.00	999	10	t	2026-06-22 14:04:43.059656	\N	0.00	2026-06-22 14:04:43.059656	\N
72fc7d76-76ed-4635-aa39-b1fe1215dd2b	3b6e1888-6d06-419c-aab4-60e42d8261fa	a2e9c96f-f7c5-4469-87bf-3d1c43eec0c3	SKU-2	\N	FINGER FISH 6 PCS FULL	0.00	2400.00	999	10	t	2026-06-22 14:04:43.064234	\N	0.00	2026-06-22 14:04:43.064234	\N
7a6df20d-7350-4a86-931a-2672af841900	3b6e1888-6d06-419c-aab4-60e42d8261fa	a2e9c96f-f7c5-4469-87bf-3d1c43eec0c3	SKU-3	\N	LAHORI FISH 2PCS PLATE	0.00	1200.00	999	10	t	2026-06-22 14:04:43.065485	\N	0.00	2026-06-22 14:04:43.065485	\N
e977563c-a233-4a7a-a0f0-b25520896722	3b6e1888-6d06-419c-aab4-60e42d8261fa	a2e9c96f-f7c5-4469-87bf-3d1c43eec0c3	SKU-4	\N	FISH ROLL 4PCS	0.00	1200.00	999	10	t	2026-06-22 14:04:43.066892	\N	0.00	2026-06-22 14:04:43.066892	\N
2e13b618-54a7-4046-a814-878c89930f3b	3b6e1888-6d06-419c-aab4-60e42d8261fa	a2e9c96f-f7c5-4469-87bf-3d1c43eec0c3	SKU-5	\N	CHEESY CHICKEN STRIPS	0.00	1000.00	999	10	t	2026-06-22 14:04:43.068159	\N	0.00	2026-06-22 14:04:43.068159	\N
5d6bd3d4-ec8f-4e16-8e5d-2ae4497f527d	3b6e1888-6d06-419c-aab4-60e42d8261fa	a2e9c96f-f7c5-4469-87bf-3d1c43eec0c3	SKU-6	\N	COMBO PLATTER	0.00	1600.00	999	10	t	2026-06-22 14:04:43.069048	\N	0.00	2026-06-22 14:04:43.069048	\N
e26f3162-af1c-499f-957b-5292950069ff	3b6e1888-6d06-419c-aab4-60e42d8261fa	e9baabbe-8109-46bd-b6ee-578be61c0979	SKU-7	\N	CHICKEN CORN SOUP HALF	0.00	400.00	999	10	t	2026-06-22 14:04:43.070297	\N	0.00	2026-06-22 14:04:43.070297	\N
51efc5c7-c1fb-43b9-8772-c50dc08f3b79	3b6e1888-6d06-419c-aab4-60e42d8261fa	e9baabbe-8109-46bd-b6ee-578be61c0979	SKU-8	\N	CHICKEN CORN SOUP FULL	0.00	800.00	999	10	t	2026-06-22 14:04:43.071461	\N	0.00	2026-06-22 14:04:43.071461	\N
f57c1c13-5492-4dab-9121-ea970a2a3b1d	3b6e1888-6d06-419c-aab4-60e42d8261fa	e9baabbe-8109-46bd-b6ee-578be61c0979	SKU-9	\N	HOT & SOUR SOUP HALF	0.00	500.00	999	10	t	2026-06-22 14:04:43.072591	\N	0.00	2026-06-22 14:04:43.072591	\N
e305ddd2-a443-4dbd-95f7-1b21c53806b0	3b6e1888-6d06-419c-aab4-60e42d8261fa	e9baabbe-8109-46bd-b6ee-578be61c0979	SKU-10	\N	HOT & SOUR SOUP FULL	0.00	1000.00	999	10	t	2026-06-22 14:04:43.074162	\N	0.00	2026-06-22 14:04:43.074162	\N
8b641a5e-892b-47b9-a7e9-632d8f6ea1e6	3b6e1888-6d06-419c-aab4-60e42d8261fa	e9baabbe-8109-46bd-b6ee-578be61c0979	SKU-11	\N	VEGETABLE SOUP HALF	0.00	400.00	999	10	t	2026-06-22 14:04:43.075168	\N	0.00	2026-06-22 14:04:43.075168	\N
782ec55e-d79e-4d5e-a83a-2d7874e5656e	3b6e1888-6d06-419c-aab4-60e42d8261fa	e9baabbe-8109-46bd-b6ee-578be61c0979	SKU-12	\N	VEGETABLE SOUP FULL	0.00	800.00	999	10	t	2026-06-22 14:04:43.075909	\N	0.00	2026-06-22 14:04:43.075909	\N
351db8d2-8458-4c27-b1d7-145771277a22	3b6e1888-6d06-419c-aab4-60e42d8261fa	e9baabbe-8109-46bd-b6ee-578be61c0979	SKU-13	\N	MEHFIL THAI SAOUP HALF	0.00	700.00	999	10	t	2026-06-22 14:04:43.076592	\N	0.00	2026-06-22 14:04:43.076592	\N
bc00073e-fcc8-45be-8642-4a26b2e06608	3b6e1888-6d06-419c-aab4-60e42d8261fa	e9baabbe-8109-46bd-b6ee-578be61c0979	SKU-14	\N	MEHFIL THAI SOUP FULL	0.00	1400.00	999	10	t	2026-06-22 14:04:43.077333	\N	0.00	2026-06-22 14:04:43.077333	\N
ad98d758-f8f4-4b3d-a135-260107979ee0	3b6e1888-6d06-419c-aab4-60e42d8261fa	e9baabbe-8109-46bd-b6ee-578be61c0979	SKU-15	\N	CHICKEN VEGETABLE SOUP HALF	0.00	450.00	999	10	t	2026-06-22 14:04:43.078187	\N	0.00	2026-06-22 14:04:43.078187	\N
52ca4e10-d06f-424b-a103-9191c3a0e590	3b6e1888-6d06-419c-aab4-60e42d8261fa	e9baabbe-8109-46bd-b6ee-578be61c0979	SKU-16	\N	CHICKEN VEGETABLE SOUP FULL	0.00	900.00	999	10	t	2026-06-22 14:04:43.078885	\N	0.00	2026-06-22 14:04:43.078885	\N
debff528-0d04-41c4-8f6e-6981ff7c4bbf	3b6e1888-6d06-419c-aab4-60e42d8261fa	e9baabbe-8109-46bd-b6ee-578be61c0979	SKU-17	\N	MEHFIL SP CHICKEN NOODLE SOUP HALF	0.00	800.00	999	10	t	2026-06-22 14:04:43.079552	\N	0.00	2026-06-22 14:04:43.079552	\N
d010d1b6-5a87-4e74-af73-cf6ab138b247	3b6e1888-6d06-419c-aab4-60e42d8261fa	e9baabbe-8109-46bd-b6ee-578be61c0979	SKU-18	\N	MEHFIL SP CHICKEN NOODLE SOUP FULL	0.00	1600.00	999	10	t	2026-06-22 14:04:43.080236	\N	0.00	2026-06-22 14:04:43.080236	\N
a2a382c4-3250-489f-a4c9-de19ca0a6aa1	3b6e1888-6d06-419c-aab4-60e42d8261fa	e9baabbe-8109-46bd-b6ee-578be61c0979	SKU-19	\N	CHICKEN SPICY CREAMY SOUP HALF	0.00	700.00	999	10	t	2026-06-22 14:04:43.081105	\N	0.00	2026-06-22 14:04:43.081105	\N
fbd50ae4-da54-499c-89f0-161e7b1c9007	3b6e1888-6d06-419c-aab4-60e42d8261fa	e9baabbe-8109-46bd-b6ee-578be61c0979	SKU-23	\N	CHICKEN SPICY CREAMY SOUP FULL	0.00	1400.00	999	10	t	2026-06-22 14:04:43.081821	\N	0.00	2026-06-22 14:04:43.081821	\N
81710415-7302-445d-b9f6-02ae4b8e937c	3b6e1888-6d06-419c-aab4-60e42d8261fa	e9baabbe-8109-46bd-b6ee-578be61c0979	SKU-22	\N	CHICKEN YAKHNI SOUP HALF	0.00	800.00	999	10	t	2026-06-22 14:04:43.082624	\N	0.00	2026-06-22 14:04:43.082624	\N
3d712fd9-fdd0-4565-9c81-1f08121b24d7	3b6e1888-6d06-419c-aab4-60e42d8261fa	e9baabbe-8109-46bd-b6ee-578be61c0979	SKU-24	\N	CHICKEN YAKHNI SOUP FULL	0.00	1600.00	999	10	t	2026-06-22 14:04:43.083431	\N	0.00	2026-06-22 14:04:43.083431	\N
a2620a5e-d1b1-4e5a-a2f3-0faea8fcc096	3b6e1888-6d06-419c-aab4-60e42d8261fa	140cd99f-8ba6-4b01-acd1-4b54e1c9e6bd	SKU-20	\N	GREEN SALAD	0.00	120.00	999	10	t	2026-06-22 14:04:43.084098	\N	0.00	2026-06-22 14:04:43.084098	\N
a510a391-b37f-4338-80de-99d72be37a14	3b6e1888-6d06-419c-aab4-60e42d8261fa	140cd99f-8ba6-4b01-acd1-4b54e1c9e6bd	SKU-21	\N	KACHUMBR SALAD	0.00	450.00	999	10	t	2026-06-22 14:04:43.084842	\N	0.00	2026-06-22 14:04:43.084842	\N
91afb169-1c1a-4103-8c83-decf662a1414	3b6e1888-6d06-419c-aab4-60e42d8261fa	140cd99f-8ba6-4b01-acd1-4b54e1c9e6bd	SKU-25	\N	RUSSIAN SALAD	0.00	900.00	999	10	t	2026-06-22 14:04:43.085741	\N	0.00	2026-06-22 14:04:43.085741	\N
152ee9bc-446f-4bd1-843c-e769fb6f87c7	3b6e1888-6d06-419c-aab4-60e42d8261fa	70f26626-5956-4a20-bad4-605835d80382	SKU-26	\N	MAYO DIP	0.00	100.00	999	10	t	2026-06-22 14:04:43.086444	\N	0.00	2026-06-22 14:04:43.086444	\N
f58f2e19-f4d7-4169-9cd0-25162acb07b7	3b6e1888-6d06-419c-aab4-60e42d8261fa	70f26626-5956-4a20-bad4-605835d80382	SKU-27	\N	SPICY DIP	0.00	100.00	999	10	t	2026-06-22 14:04:43.087201	\N	0.00	2026-06-22 14:04:43.087201	\N
2eb52e26-2c64-49f6-97fa-baf798ad5f51	3b6e1888-6d06-419c-aab4-60e42d8261fa	70f26626-5956-4a20-bad4-605835d80382	SKU-28	\N	BUFFELOW DIP	0.00	100.00	999	10	t	2026-06-22 14:04:43.08819	\N	0.00	2026-06-22 14:04:43.08819	\N
22078843-d1f2-4c08-91bc-071ef0166da9	3b6e1888-6d06-419c-aab4-60e42d8261fa	d4a75dc2-251e-4c6a-8a3d-1f5d41e66ebb	SKU-29	\N	CHICKEN BURGER	0.00	500.00	999	10	t	2026-06-22 14:04:43.089685	\N	0.00	2026-06-22 14:04:43.089685	\N
19a7a0c7-aef1-4e01-825f-9b1be0051a13	3b6e1888-6d06-419c-aab4-60e42d8261fa	d4a75dc2-251e-4c6a-8a3d-1f5d41e66ebb	SKU-30	\N	CHICKEN ZINGER BURGER	0.00	650.00	999	10	t	2026-06-22 14:04:43.09055	\N	0.00	2026-06-22 14:04:43.09055	\N
bed3ee14-ef0f-4d0f-acf9-dab80b9fbf38	3b6e1888-6d06-419c-aab4-60e42d8261fa	d4a75dc2-251e-4c6a-8a3d-1f5d41e66ebb	SKU-31	\N	LOADED CHEESE BURGER	0.00	900.00	999	10	t	2026-06-22 14:04:43.091196	\N	0.00	2026-06-22 14:04:43.091196	\N
0addddf7-23b5-4886-ac9a-a4b15cc0d345	3b6e1888-6d06-419c-aab4-60e42d8261fa	d4a75dc2-251e-4c6a-8a3d-1f5d41e66ebb	SKU-32	\N	LOADED ZINGER BURGER	0.00	900.00	999	10	t	2026-06-22 14:04:43.091836	\N	0.00	2026-06-22 14:04:43.091836	\N
6f321722-bcac-4f09-9d51-38c2ec1a6cba	3b6e1888-6d06-419c-aab4-60e42d8261fa	d4a75dc2-251e-4c6a-8a3d-1f5d41e66ebb	SKU-33	\N	MEXICAN CHICKEN BURGER	0.00	500.00	999	10	t	2026-06-22 14:04:43.092486	\N	0.00	2026-06-22 14:04:43.092486	\N
5c9acf96-f934-4b2e-98a9-eff3a940bd95	3b6e1888-6d06-419c-aab4-60e42d8261fa	d4a75dc2-251e-4c6a-8a3d-1f5d41e66ebb	SKU-34	\N	SUB BURGER	0.00	500.00	999	10	t	2026-06-22 14:04:43.093167	\N	0.00	2026-06-22 14:04:43.093167	\N
4e7c2866-d7f9-46bb-9f42-9bdd7e6d602d	3b6e1888-6d06-419c-aab4-60e42d8261fa	5052cf40-bcfc-4147-a251-53134e306107	SKU-35	\N	CRISPY CHICKEN WRAP	0.00	700.00	999	10	t	2026-06-22 14:04:43.093954	\N	0.00	2026-06-22 14:04:43.093954	\N
6662f0fb-3ab9-4536-a2fa-fedb796aced7	3b6e1888-6d06-419c-aab4-60e42d8261fa	5052cf40-bcfc-4147-a251-53134e306107	SKU-36	\N	GRILLED CHICKEN WRAP	0.00	700.00	999	10	t	2026-06-22 14:04:43.094693	\N	0.00	2026-06-22 14:04:43.094693	\N
0e26ecf0-fc59-4ddd-bfc5-3f64d65a04ba	3b6e1888-6d06-419c-aab4-60e42d8261fa	45fa88dc-7292-4297-9083-fe684ff8f709	SKU-37	\N	CLUB SANDWICH	0.00	650.00	999	10	t	2026-06-22 14:04:43.095408	\N	0.00	2026-06-22 14:04:43.095408	\N
1d79807d-f75a-4f78-94f3-1443babdef5c	3b6e1888-6d06-419c-aab4-60e42d8261fa	45fa88dc-7292-4297-9083-fe684ff8f709	SKU-38	\N	CRISPY CHICKEN SANDWICH	0.00	600.00	999	10	t	2026-06-22 14:04:43.096099	\N	0.00	2026-06-22 14:04:43.096099	\N
5a82db60-f5e5-4086-b15f-b0ed01f1ad29	3b6e1888-6d06-419c-aab4-60e42d8261fa	45fa88dc-7292-4297-9083-fe684ff8f709	SKU-39	\N	BBQ SANDWICH	0.00	700.00	999	10	t	2026-06-22 14:04:43.096722	\N	0.00	2026-06-22 14:04:43.096722	\N
35cedda5-1fcc-4ea3-bd9d-abf2cd7085bb	3b6e1888-6d06-419c-aab4-60e42d8261fa	45fa88dc-7292-4297-9083-fe684ff8f709	SKU-40	\N	MEXICAN CHICKEN SANDWICH	0.00	650.00	999	10	t	2026-06-22 14:04:43.097392	\N	0.00	2026-06-22 14:04:43.097392	\N
74590650-9b3d-46fe-8053-218b99832212	3b6e1888-6d06-419c-aab4-60e42d8261fa	45fa88dc-7292-4297-9083-fe684ff8f709	SKU-41	\N	VEGETABLE SANDWICH	0.00	550.00	999	10	t	2026-06-22 14:04:43.098018	\N	0.00	2026-06-22 14:04:43.098018	\N
5a25c0e9-4ce9-4404-a9e8-31f9fb400d27	3b6e1888-6d06-419c-aab4-60e42d8261fa	18ebc85c-f146-4392-8ad0-49113c992d65	SKU-42	\N	MASALA BROAST QTR	0.00	900.00	999	10	t	2026-06-22 14:04:43.098805	\N	0.00	2026-06-22 14:04:43.098805	\N
d820e4ef-87f9-458d-ad7f-7f5fc83a67c2	3b6e1888-6d06-419c-aab4-60e42d8261fa	18ebc85c-f146-4392-8ad0-49113c992d65	SKU-43	\N	MASALA BROAST HALF	0.00	1800.00	999	10	t	2026-06-22 14:04:43.099604	\N	0.00	2026-06-22 14:04:43.099604	\N
ed56b4ac-b813-4d3f-8d95-a5011adc6be7	3b6e1888-6d06-419c-aab4-60e42d8261fa	18ebc85c-f146-4392-8ad0-49113c992d65	SKU-44	\N	MAYO BROAST QTR	0.00	900.00	999	10	t	2026-06-22 14:04:43.100485	\N	0.00	2026-06-22 14:04:43.100485	\N
167127da-5b46-4caa-90ba-1d120e69dfe7	3b6e1888-6d06-419c-aab4-60e42d8261fa	18ebc85c-f146-4392-8ad0-49113c992d65	SKU-45	\N	MAYO BROAST HALF	0.00	1800.00	999	10	t	2026-06-22 14:04:43.101183	\N	0.00	2026-06-22 14:04:43.101183	\N
582a965e-92bf-44ed-94c0-6dacd61f6a33	3b6e1888-6d06-419c-aab4-60e42d8261fa	18ebc85c-f146-4392-8ad0-49113c992d65	SKU-46	\N	BUFFELOW BROAST QTR	0.00	900.00	999	10	t	2026-06-22 14:04:43.101853	\N	0.00	2026-06-22 14:04:43.101853	\N
fd7b3879-c81e-45d1-a239-fade3a9f0e83	3b6e1888-6d06-419c-aab4-60e42d8261fa	18ebc85c-f146-4392-8ad0-49113c992d65	SKU-47	\N	BUFFELOW BROAST HALF	0.00	1800.00	999	10	t	2026-06-22 14:04:43.102738	\N	0.00	2026-06-22 14:04:43.102738	\N
62d675ad-6eda-42dd-acc5-06b600c42417	3b6e1888-6d06-419c-aab4-60e42d8261fa	18ebc85c-f146-4392-8ad0-49113c992d65	SKU-48	\N	CRISPY BROAST QTR	0.00	800.00	999	10	t	2026-06-22 14:04:43.103442	\N	0.00	2026-06-22 14:04:43.103442	\N
6fb035b2-6cb4-4231-a497-e9323ae2b90c	3b6e1888-6d06-419c-aab4-60e42d8261fa	18ebc85c-f146-4392-8ad0-49113c992d65	SKU-49	\N	CRISPY BROAST HALF	0.00	1600.00	999	10	t	2026-06-22 14:04:43.105316	\N	0.00	2026-06-22 14:04:43.105316	\N
b977fab9-f80d-41e4-9acb-9b338442e396	3b6e1888-6d06-419c-aab4-60e42d8261fa	18ebc85c-f146-4392-8ad0-49113c992d65	SKU-50	\N	INJECTED BROAST QTR	0.00	800.00	999	10	t	2026-06-22 14:04:43.106101	\N	0.00	2026-06-22 14:04:43.106101	\N
fd1ef38b-244e-4497-a597-1c0478f2032a	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-51	\N	BBQ PIZZA MEDIUM	0.00	1200.00	999	10	t	2026-06-22 14:04:43.106987	\N	0.00	2026-06-22 14:04:43.106987	\N
6ee20a22-f6c0-489d-ad2e-584c801422e2	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-52	\N	BBQ PIZZA LARGE	0.00	1600.00	999	10	t	2026-06-22 14:04:43.107656	\N	0.00	2026-06-22 14:04:43.107656	\N
ed965391-5a79-4a04-a412-9cee5e27a066	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-53	\N	CHICKEN AFGHANI PIZZA MEDIUM	0.00	1200.00	999	10	t	2026-06-22 14:04:43.108272	\N	0.00	2026-06-22 14:04:43.108272	\N
d2a848b8-72ec-4aa4-8627-d3d935299cb9	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-54	\N	CHICKEN AFGHANI PIZZA LARGE	0.00	1600.00	999	10	t	2026-06-22 14:04:43.108883	\N	0.00	2026-06-22 14:04:43.108883	\N
a103f8a2-c499-4523-8125-54470166344e	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-55	\N	CHICKEN MALAI TIKKA PIZZA MEDIUM	0.00	1200.00	999	10	t	2026-06-22 14:04:43.10956	\N	0.00	2026-06-22 14:04:43.10956	\N
06282412-15f1-4134-967b-b36d151adecc	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-56	\N	CHICKEN MALAI TIKKA PIZZA LARGE	0.00	1600.00	999	10	t	2026-06-22 14:04:43.110274	\N	0.00	2026-06-22 14:04:43.110274	\N
1f308296-74a3-41e5-9c83-4698de34454b	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-57	\N	CHICKEN SUPREME PIZZA MEDIUM	0.00	1200.00	999	10	t	2026-06-22 14:04:43.111148	\N	0.00	2026-06-22 14:04:43.111148	\N
785740de-7306-4bb7-be87-453977bf9fed	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-58	\N	CHICKEN SUPREME PIZZA LARGE	0.00	1600.00	999	10	t	2026-06-22 14:04:43.111821	\N	0.00	2026-06-22 14:04:43.111821	\N
352b8b92-ff6e-48db-9cc4-441dc5ae3697	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-59	\N	CHICKEN TIKKA PIZZA MEDIUM	0.00	1100.00	999	10	t	2026-06-22 14:04:43.112505	\N	0.00	2026-06-22 14:04:43.112505	\N
04009839-382c-4065-a1b0-3382b0598587	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-60	\N	CHICKEN TIKKA PIZZA LARGE	0.00	1500.00	999	10	t	2026-06-22 14:04:43.113383	\N	0.00	2026-06-22 14:04:43.113383	\N
3b0fb3ec-5ead-4940-9357-8131de8cc9f4	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-61	\N	CHEESE LOVER PIZZA MEDIUM	0.00	1200.00	999	10	t	2026-06-22 14:04:43.114386	\N	0.00	2026-06-22 14:04:43.114386	\N
e2daab71-44ce-4ea2-a5eb-74f2aac8b58f	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-62	\N	CHEESE LOVER PIZZA LARGE	0.00	1500.00	999	10	t	2026-06-22 14:04:43.115339	\N	0.00	2026-06-22 14:04:43.115339	\N
651f36ae-4f76-413c-9d09-1a4069edfaab	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-63	\N	PEPPERONI CHICKEN PIZZA MEDIUM	0.00	1000.00	999	10	t	2026-06-22 14:04:43.116084	\N	0.00	2026-06-22 14:04:43.116084	\N
1131dfd1-278d-49bd-9d5f-c4c538324686	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-64	\N	PEPPERONI CHICKEN PIZZA LARGE	0.00	1500.00	999	10	t	2026-06-22 14:04:43.116749	\N	0.00	2026-06-22 14:04:43.116749	\N
1c8fe540-9b42-4cca-bea2-ceac10de40f8	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-65	\N	ROASTED GARLIC PIZZA MEDIUM	0.00	1200.00	999	10	t	2026-06-22 14:04:43.117506	\N	0.00	2026-06-22 14:04:43.117506	\N
05a17bfd-f75e-453f-b248-38069b092736	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-66	\N	ROASTED GARLIC PIZZA LARGE	0.00	1600.00	999	10	t	2026-06-22 14:04:43.11844	\N	0.00	2026-06-22 14:04:43.11844	\N
c1224820-5bb4-45a3-9566-869aadb5d092	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-67	\N	TANDOORI TIKKA PIZZA MEDIUM	0.00	1200.00	999	10	t	2026-06-22 14:04:43.119699	\N	0.00	2026-06-22 14:04:43.119699	\N
8c9ef136-e0d6-47d5-8e6e-f3de590b0d71	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-68	\N	TANDOORI TIKKA PIZZA LARGE	0.00	1600.00	999	10	t	2026-06-22 14:04:43.120925	\N	0.00	2026-06-22 14:04:43.120925	\N
ea4c0e55-049e-4178-8d62-1ab1843934eb	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-69	\N	CHICKEN SHUWARMA PIZZA MEDIUM	0.00	1200.00	999	10	t	2026-06-22 14:04:43.121703	\N	0.00	2026-06-22 14:04:43.121703	\N
d4b1341d-b7b7-4a9d-86fd-5eb1f02c20c6	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-70	\N	CHICKEN SHUWARMA PIZZA LARGE	0.00	1600.00	999	10	t	2026-06-22 14:04:43.12252	\N	0.00	2026-06-22 14:04:43.12252	\N
f2029845-be10-492e-803e-f550cf849dd9	3b6e1888-6d06-419c-aab4-60e42d8261fa	9d851680-669a-47d9-b0d3-5104ae895ce6	SKU-71	\N	CHEESY PIZZA FRIES MEDIUM	0.00	900.00	999	10	t	2026-06-22 14:04:43.123261	\N	0.00	2026-06-22 14:04:43.123261	\N
21d4fbd4-dd98-4e0a-8653-61648f7d4459	3b6e1888-6d06-419c-aab4-60e42d8261fa	9d851680-669a-47d9-b0d3-5104ae895ce6	SKU-72	\N	CHEESY PIZZA FRIES LARGE	0.00	1200.00	999	10	t	2026-06-22 14:04:43.124531	\N	0.00	2026-06-22 14:04:43.124531	\N
ef4bd5b6-7192-4cf2-add4-dd80b3c8180d	3b6e1888-6d06-419c-aab4-60e42d8261fa	9d851680-669a-47d9-b0d3-5104ae895ce6	SKU-73	\N	PANEER PIZZA FRIES MEDIUM	0.00	1100.00	999	10	t	2026-06-22 14:04:43.12525	\N	0.00	2026-06-22 14:04:43.12525	\N
53bb3124-887b-4a89-8eed-508a0c557203	3b6e1888-6d06-419c-aab4-60e42d8261fa	9d851680-669a-47d9-b0d3-5104ae895ce6	SKU-74	\N	PANEER PIZZA FRIES LARGE	0.00	1600.00	999	10	t	2026-06-22 14:04:43.125984	\N	0.00	2026-06-22 14:04:43.125984	\N
f1f9d6ce-737a-4e96-9fe5-c9371bb4e75c	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-75	\N	CHICKEN MACRONI PIZZA MEDIUM	0.00	1100.00	999	10	t	2026-06-22 14:04:43.126617	\N	0.00	2026-06-22 14:04:43.126617	\N
27f46a86-2965-4138-9c0a-892d9c39aeae	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-76	\N	CHICKEN MACRONI PIZZA LARGE	0.00	1500.00	999	10	t	2026-06-22 14:04:43.12725	\N	0.00	2026-06-22 14:04:43.12725	\N
438a38c1-5f0f-4084-a0ca-a60a41be2d70	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-77	\N	CHICKEN SPAGHETTI PIZZA MEDIUM	0.00	1000.00	999	10	t	2026-06-22 14:04:43.127942	\N	0.00	2026-06-22 14:04:43.127942	\N
0445941f-b9ba-436b-bf3a-f249ba8ff36f	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-78	\N	CHICKEN SPAGHETTI PIZZA LARGE	0.00	1500.00	999	10	t	2026-06-22 14:04:43.128765	\N	0.00	2026-06-22 14:04:43.128765	\N
3db3c593-1d6c-4f2a-ae63-468c991a9cc4	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-79	\N	VEGETABLE SPAGHETTI PIZZA MEDIUM	0.00	1000.00	999	10	t	2026-06-22 14:04:43.129576	\N	0.00	2026-06-22 14:04:43.129576	\N
867ac9dd-3279-4af4-89dc-1eced4ad7c81	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-80	\N	VEGETABLE SPAGHETTI PIZZA LARGE	0.00	1400.00	999	10	t	2026-06-22 14:04:43.130282	\N	0.00	2026-06-22 14:04:43.130282	\N
11ea97a4-e754-4149-9002-ae163090af13	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-81	\N	VEGETABLE MACRONI PIZZA MEDIUM	0.00	1000.00	999	10	t	2026-06-22 14:04:43.130926	\N	0.00	2026-06-22 14:04:43.130926	\N
109962d3-8bc6-48bd-b849-11a7064d317d	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-82	\N	VEGETABLE MACRONI PIZZA LARGE	0.00	1400.00	999	10	t	2026-06-22 14:04:43.131618	\N	0.00	2026-06-22 14:04:43.131618	\N
4a95e687-e89b-4847-b80e-e6ab2699af06	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-83	\N	CHICKEN FAJITA PIZZA MEDIUM	0.00	900.00	999	10	t	2026-06-22 14:04:43.13255	\N	0.00	2026-06-22 14:04:43.13255	\N
30c316f9-d14d-4737-81f5-9221b5105df8	3b6e1888-6d06-419c-aab4-60e42d8261fa	17b2a547-18cd-476b-8acd-5665b7d9ee3c	SKU-84	\N	CHICKEN FAJITA PIZZA LARGE	0.00	1500.00	999	10	t	2026-06-22 14:04:43.133208	\N	0.00	2026-06-22 14:04:43.133208	\N
604613d8-5e40-40ce-974e-e035827e8ae9	3b6e1888-6d06-419c-aab4-60e42d8261fa	b08d6f37-dcfe-42d9-8feb-278d3110e6c2	SKU-85	\N	CHICKEN CHILLI DRY HALF	0.00	1400.00	999	10	t	2026-06-22 14:04:43.133838	\N	0.00	2026-06-22 14:04:43.133838	\N
9cbfae63-cab3-4c21-a02e-ee5afa6cbdcc	3b6e1888-6d06-419c-aab4-60e42d8261fa	b08d6f37-dcfe-42d9-8feb-278d3110e6c2	SKU-86	\N	CHICKEN CHILLI DRY FULL	0.00	2800.00	999	10	t	2026-06-22 14:04:43.13445	\N	0.00	2026-06-22 14:04:43.13445	\N
4a3a89eb-fc92-48b3-9fc7-08d53f038c74	3b6e1888-6d06-419c-aab4-60e42d8261fa	b08d6f37-dcfe-42d9-8feb-278d3110e6c2	SKU-87	\N	CHICKEN CHILLI VEGETABLE HALF	0.00	1400.00	999	10	t	2026-06-22 14:04:43.135099	\N	0.00	2026-06-22 14:04:43.135099	\N
239813e1-5987-46fd-9adf-467a062bc053	3b6e1888-6d06-419c-aab4-60e42d8261fa	b08d6f37-dcfe-42d9-8feb-278d3110e6c2	SKU-88	\N	CHICKEN CHILLI VEGETABLE FULL	0.00	2800.00	999	10	t	2026-06-22 14:04:43.135763	\N	0.00	2026-06-22 14:04:43.135763	\N
6ab16107-1985-4aa7-b248-94b16b677e59	3b6e1888-6d06-419c-aab4-60e42d8261fa	b08d6f37-dcfe-42d9-8feb-278d3110e6c2	SKU-89	\N	CHICKEN CHILLI WITH FRIED RICE PLATE	0.00	1300.00	999	10	t	2026-06-22 14:04:43.136466	\N	0.00	2026-06-22 14:04:43.136466	\N
be804cb2-e75f-4bbd-9fe2-92d3bc682925	3b6e1888-6d06-419c-aab4-60e42d8261fa	b08d6f37-dcfe-42d9-8feb-278d3110e6c2	SKU-90	\N	CHICKEN SHASHLIK WITH FRIED RICE PLATE	0.00	1400.00	999	10	t	2026-06-22 14:04:43.137363	\N	0.00	2026-06-22 14:04:43.137363	\N
77a8ad6e-b376-41e9-8787-dd6757307c62	3b6e1888-6d06-419c-aab4-60e42d8261fa	b08d6f37-dcfe-42d9-8feb-278d3110e6c2	SKU-91	\N	CHINESE MASALA RICE PLATE	0.00	1300.00	999	10	t	2026-06-22 14:04:43.138575	\N	0.00	2026-06-22 14:04:43.138575	\N
90c9ef57-4868-4a64-b47e-c40232436c8e	3b6e1888-6d06-419c-aab4-60e42d8261fa	ae52784c-9276-44b2-a9a5-f6853c6d6858	SKU-92	\N	SPAGHETTI PASTA VEGETABLE	0.00	1000.00	999	10	t	2026-06-22 14:04:43.139469	\N	0.00	2026-06-22 14:04:43.139469	\N
eb30bfc8-bae9-4a6e-a563-1cc673ce570c	3b6e1888-6d06-419c-aab4-60e42d8261fa	ae52784c-9276-44b2-a9a5-f6853c6d6858	SKU-93	\N	SPAGHETTI PASTA CHICKEN	0.00	1000.00	999	10	t	2026-06-22 14:04:43.140171	\N	0.00	2026-06-22 14:04:43.140171	\N
01a5ab1b-f544-445b-9edc-53205bcd3787	3b6e1888-6d06-419c-aab4-60e42d8261fa	ae52784c-9276-44b2-a9a5-f6853c6d6858	SKU-94	\N	SPAGHETTI PASTA PANEER	0.00	1000.00	999	10	t	2026-06-22 14:04:43.140824	\N	0.00	2026-06-22 14:04:43.140824	\N
eacbbae4-34b3-4723-bbaf-dec5a9c828ae	3b6e1888-6d06-419c-aab4-60e42d8261fa	ae52784c-9276-44b2-a9a5-f6853c6d6858	SKU-95	\N	ALFREDO PASTA	0.00	1000.00	999	10	t	2026-06-22 14:04:43.141521	\N	0.00	2026-06-22 14:04:43.141521	\N
c1d97a6a-134d-4daa-b17b-b6426edf4a05	3b6e1888-6d06-419c-aab4-60e42d8261fa	9d851680-669a-47d9-b0d3-5104ae895ce6	SKU-96	\N	LOADED FRIES CHICKEN	0.00	1050.00	999	10	t	2026-06-22 14:04:43.142394	\N	0.00	2026-06-22 14:04:43.142394	\N
61b83065-56a6-4c3c-9080-5e76664a75e8	3b6e1888-6d06-419c-aab4-60e42d8261fa	9d851680-669a-47d9-b0d3-5104ae895ce6	SKU-97	\N	LOADED FRIES VEGETABLE	0.00	1050.00	999	10	t	2026-06-22 14:04:43.14313	\N	0.00	2026-06-22 14:04:43.14313	\N
1eedc0ab-b5ab-49d0-bb48-d409ecb8c458	3b6e1888-6d06-419c-aab4-60e42d8261fa	9d851680-669a-47d9-b0d3-5104ae895ce6	SKU-98	\N	LOADED FRIES PANEER	0.00	1050.00	999	10	t	2026-06-22 14:04:43.144267	\N	0.00	2026-06-22 14:04:43.144267	\N
6aaaa9d4-7dba-4066-b86c-fde670de2492	3b6e1888-6d06-419c-aab4-60e42d8261fa	ae52784c-9276-44b2-a9a5-f6853c6d6858	SKU-99	\N	MAC N CHEESE VEGETABLE	0.00	1050.00	999	10	t	2026-06-22 14:04:43.145217	\N	0.00	2026-06-22 14:04:43.145217	\N
372f67d2-2f6a-48e4-b350-39bf2350b3a0	3b6e1888-6d06-419c-aab4-60e42d8261fa	ae52784c-9276-44b2-a9a5-f6853c6d6858	SKU-100	\N	MAC N CHEESE CHICKEN	0.00	1050.00	999	10	t	2026-06-22 14:04:43.146588	\N	0.00	2026-06-22 14:04:43.146588	\N
3ac44d34-9ec0-45da-9c80-5397ef2daf48	3b6e1888-6d06-419c-aab4-60e42d8261fa	ae52784c-9276-44b2-a9a5-f6853c6d6858	SKU-101	\N	MAC N CHEESE PANEER	0.00	1050.00	999	10	t	2026-06-22 14:04:43.147864	\N	0.00	2026-06-22 14:04:43.147864	\N
83da9b20-bbea-4090-bf99-fc39c5bddd38	3b6e1888-6d06-419c-aab4-60e42d8261fa	9d851680-669a-47d9-b0d3-5104ae895ce6	SKU-102	\N	MAYO GARLIC FRIES	0.00	450.00	999	10	t	2026-06-22 14:04:43.148648	\N	0.00	2026-06-22 14:04:43.148648	\N
e511869e-15a5-430b-b179-6d0d00307d64	3b6e1888-6d06-419c-aab4-60e42d8261fa	2dcabc95-771f-40cc-ae37-70348f54f5c2	SKU-103	\N	NUGGETS 6 PCS	0.00	1200.00	999	10	t	2026-06-22 14:04:43.149473	\N	0.00	2026-06-22 14:04:43.149473	\N
c92b3d58-09ab-4eca-821c-2649aebff42d	3b6e1888-6d06-419c-aab4-60e42d8261fa	9d851680-669a-47d9-b0d3-5104ae895ce6	SKU-104	\N	PLAIN FRIES	0.00	350.00	999	10	t	2026-06-22 14:04:43.150124	\N	0.00	2026-06-22 14:04:43.150124	\N
656f4945-4fd2-48f0-8955-f96444091d06	3b6e1888-6d06-419c-aab4-60e42d8261fa	d04ca76a-78ba-42b1-84cd-69f41733c9b2	SKU-105	\N	CHICKEN MAYO WINGS	0.00	850.00	999	10	t	2026-06-22 14:04:43.150727	\N	0.00	2026-06-22 14:04:43.150727	\N
f09171a5-5c18-4b0c-83c5-3ff0e292aa65	3b6e1888-6d06-419c-aab4-60e42d8261fa	d04ca76a-78ba-42b1-84cd-69f41733c9b2	SKU-106	\N	BUFFELOW WINGS	0.00	850.00	999	10	t	2026-06-22 14:04:43.151331	\N	0.00	2026-06-22 14:04:43.151331	\N
cb81dabb-5472-4fc4-9795-af76bf459196	3b6e1888-6d06-419c-aab4-60e42d8261fa	d04ca76a-78ba-42b1-84cd-69f41733c9b2	SKU-107	\N	CHEESY CHICKEN STRIPS	0.00	1000.00	999	10	t	2026-06-22 14:04:43.151923	\N	0.00	2026-06-22 14:04:43.151923	\N
3f2cfc89-d479-410e-9b65-3d4df2d38e85	3b6e1888-6d06-419c-aab4-60e42d8261fa	d04ca76a-78ba-42b1-84cd-69f41733c9b2	SKU-108	\N	CHICKEN CRISPY WINGS 8 PCS	0.00	800.00	999	10	t	2026-06-22 14:04:43.152512	\N	0.00	2026-06-22 14:04:43.152512	\N
21919fdc-d6f2-4873-b905-bbd490a05f72	3b6e1888-6d06-419c-aab4-60e42d8261fa	d04ca76a-78ba-42b1-84cd-69f41733c9b2	SKU-109	\N	CHICKEN FINGER STICK 6 PCS	0.00	800.00	999	10	t	2026-06-22 14:04:43.153114	\N	0.00	2026-06-22 14:04:43.153114	\N
fe6287ce-362c-45d8-b316-6630f668edf3	3b6e1888-6d06-419c-aab4-60e42d8261fa	d04ca76a-78ba-42b1-84cd-69f41733c9b2	SKU-110	\N	CHICKEN HOT SHOTS 8 PCS	0.00	1000.00	999	10	t	2026-06-22 14:04:43.153726	\N	0.00	2026-06-22 14:04:43.153726	\N
1f8ec7b5-b535-41e1-af0a-50e4ae193913	3b6e1888-6d06-419c-aab4-60e42d8261fa	7aee070e-8177-479a-b7f1-a938cdddccf4	SKU-111	\N	CHICKEN ROAST FULL	0.00	3000.00	999	10	t	2026-06-22 14:04:43.154333	\N	0.00	2026-06-22 14:04:43.154333	\N
6086b100-50f0-4b87-8658-5cc585cbd519	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-112	\N	PULAO	0.00	800.00	999	10	t	2026-06-22 14:04:43.154946	\N	0.00	2026-06-22 14:04:43.154946	\N
beb80129-88a9-4e56-97bf-12e743054a47	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-113	\N	CHICKEN MEHFIL SPECIAL BIRYANI	0.00	900.00	999	10	t	2026-06-22 14:04:43.155559	\N	0.00	2026-06-22 14:04:43.155559	\N
1f12d665-2b69-4b06-bd05-a2029d80e25d	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-114	\N	CHICKEN EGG FRIED RICE	0.00	800.00	999	10	t	2026-06-22 14:04:43.156298	\N	0.00	2026-06-22 14:04:43.156298	\N
324aa821-8822-49c3-8476-aa070d9bbd87	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-115	\N	CHICKEN FRIED RICE	0.00	800.00	999	10	t	2026-06-22 14:04:43.156979	\N	0.00	2026-06-22 14:04:43.156979	\N
d0eb4742-cd2a-4249-b139-30df4eb1f2ac	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-116	\N	CHICKEN GARLIC RICE	0.00	650.00	999	10	t	2026-06-22 14:04:43.157589	\N	0.00	2026-06-22 14:04:43.157589	\N
2d5c2f4f-d010-4d1c-a24a-3189b63d91a4	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-117	\N	CHICKEN KABULI PULAO	0.00	900.00	999	10	t	2026-06-22 14:04:43.158186	\N	0.00	2026-06-22 14:04:43.158186	\N
336a15bf-4659-499e-8828-4a524e0dfd2b	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-118	\N	CHICKEN KASHMIRI PULAO	0.00	900.00	999	10	t	2026-06-22 14:04:43.158783	\N	0.00	2026-06-22 14:04:43.158783	\N
2757e297-6482-42ed-a2e9-d8dc9747ffa2	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-119	\N	CHICKEN MANCHURIAN WITH FRIED RICE	0.00	1300.00	999	10	t	2026-06-22 14:04:43.159417	\N	0.00	2026-06-22 14:04:43.159417	\N
c1a7f67e-c61d-4053-beb7-21c3a2637ee4	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-120	\N	CHICKEN BIRYANI	0.00	700.00	999	10	t	2026-06-22 14:04:43.160218	\N	0.00	2026-06-22 14:04:43.160218	\N
43560287-ebda-4f82-9b41-7de0acf1d1d5	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-121	\N	VEGETABLE BIRYANI	0.00	700.00	999	10	t	2026-06-22 14:04:43.160954	\N	0.00	2026-06-22 14:04:43.160954	\N
1ca1928a-c745-46b1-8d75-ccda90a20857	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-122	\N	VEGETABLE FRIED RICE	0.00	750.00	999	10	t	2026-06-22 14:04:43.161608	\N	0.00	2026-06-22 14:04:43.161608	\N
179cc732-7203-4022-9acb-b6eaca766db0	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-123	\N	PLAIN BIRYANI	0.00	500.00	999	10	t	2026-06-22 14:04:43.162218	\N	0.00	2026-06-22 14:04:43.162218	\N
8402af8f-4d17-44f6-904c-89cceb2a2600	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-124	\N	CHICKEN VEGETABLE FRIED RICE	0.00	1300.00	999	10	t	2026-06-22 14:04:43.16282	\N	0.00	2026-06-22 14:04:43.16282	\N
8dbf6d22-52a5-43ad-911b-3698ca14f5a4	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-125	\N	EGG FRIED RICE	0.00	750.00	999	10	t	2026-06-22 14:04:43.163399	\N	0.00	2026-06-22 14:04:43.163399	\N
fac94ce7-aa4e-4e48-99b8-00ddea31cecd	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-126	\N	EGG VEGETABLE PULAO	0.00	550.00	999	10	t	2026-06-22 14:04:43.163991	\N	0.00	2026-06-22 14:04:43.163991	\N
711319a7-2d49-42cf-a120-b10cd367a170	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-127	\N	MEHFIL SPECIAL PARDA BIRYANI	0.00	1000.00	999	10	t	2026-06-22 14:04:43.164573	\N	0.00	2026-06-22 14:04:43.164573	\N
b25cd6f4-3a38-49ac-b62e-4f39db921c61	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-128	\N	MUTTON AFGHANI PULAO	0.00	1200.00	999	10	t	2026-06-22 14:04:43.165152	\N	0.00	2026-06-22 14:04:43.165152	\N
311dc509-ff6e-4b85-898a-8438ce76d20a	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-129	\N	MUTTON MEHFIL BIRYANI	0.00	1200.00	999	10	t	2026-06-22 14:04:43.165737	\N	0.00	2026-06-22 14:04:43.165737	\N
d2645b76-8f13-44d6-b281-a079227b1a2f	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-130	\N	MUTTON SHAWSHILIK WITH RICE	0.00	1800.00	999	10	t	2026-06-22 14:04:43.166348	\N	0.00	2026-06-22 14:04:43.166348	\N
d5d285c1-3740-4672-92fa-5a9c5167664d	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-131	\N	PEAS PULAO BIRYANI STYLE	0.00	500.00	999	10	t	2026-06-22 14:04:43.166942	\N	0.00	2026-06-22 14:04:43.166942	\N
69c276a2-a142-4c6f-a40f-be833c53c280	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-132	\N	PEAS PULAO WHITE	0.00	500.00	999	10	t	2026-06-22 14:04:43.167517	\N	0.00	2026-06-22 14:04:43.167517	\N
cee7d771-e7f8-4896-b7a1-db4cf2eb617c	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-133	\N	PLAIN ONION RICE	0.00	450.00	999	10	t	2026-06-22 14:04:43.168414	\N	0.00	2026-06-22 14:04:43.168414	\N
3c63ceed-8bb7-4557-a81a-f5cc802241c8	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-134	\N	SPICY GARLIC CHICKEN WITH FRIED RICE	0.00	1000.00	999	10	t	2026-06-22 14:04:43.169647	\N	0.00	2026-06-22 14:04:43.169647	\N
4e64f76b-f874-463f-b8d6-785724ef4ffc	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-135	\N	SINGAPURI RICE	0.00	1200.00	999	10	t	2026-06-22 14:04:43.171011	\N	0.00	2026-06-22 14:04:43.171011	\N
fdf6224f-435e-4299-ba32-3e9ef8a73df2	3b6e1888-6d06-419c-aab4-60e42d8261fa	9c7134c1-3794-42b8-b0e0-730c51688c9a	SKU-136	\N	CHICKEN SHAWSHLIC WITH FRIED RICE	0.00	1400.00	999	10	t	2026-06-22 14:04:43.172091	\N	0.00	2026-06-22 14:04:43.172091	\N
0275b70b-478f-4a93-962f-043838e5146f	3b6e1888-6d06-419c-aab4-60e42d8261fa	faa52938-a047-4c26-b1f6-867041cda39b	SKU-137	\N	CH:MASHROOM HALF	0.00	1300.00	999	10	t	2026-06-22 14:04:43.172729	\N	0.00	2026-06-22 14:04:43.172729	\N
e3f0a382-88a0-4872-96a9-14260fdd4964	3b6e1888-6d06-419c-aab4-60e42d8261fa	faa52938-a047-4c26-b1f6-867041cda39b	SKU-138	\N	CH: MASHROOM FULL	0.00	2600.00	999	10	t	2026-06-22 14:04:43.173365	\N	0.00	2026-06-22 14:04:43.173365	\N
2f25fa93-6ae1-442c-a2cd-940e35b2d8e3	3b6e1888-6d06-419c-aab4-60e42d8261fa	faa52938-a047-4c26-b1f6-867041cda39b	SKU-139	\N	CHIKEN ALMOND HALF	0.00	1500.00	999	10	t	2026-06-22 14:04:43.17398	\N	0.00	2026-06-22 14:04:43.17398	\N
030e6d5b-5cfc-4d95-a179-4c4e665999a6	3b6e1888-6d06-419c-aab4-60e42d8261fa	faa52938-a047-4c26-b1f6-867041cda39b	SKU-140	\N	CHIKEN ALMOND FULL	0.00	3000.00	999	10	t	2026-06-22 14:04:43.174581	\N	0.00	2026-06-22 14:04:43.174581	\N
98fb9870-a5c1-4f65-9fd7-4ddbf5874105	3b6e1888-6d06-419c-aab4-60e42d8261fa	faa52938-a047-4c26-b1f6-867041cda39b	SKU-141	\N	CHIKEN DHAKA HALF	0.00	1400.00	999	10	t	2026-06-22 14:04:43.175162	\N	0.00	2026-06-22 14:04:43.175162	\N
1627d37b-06fd-47ee-9d43-b5b5bd3f65c8	3b6e1888-6d06-419c-aab4-60e42d8261fa	faa52938-a047-4c26-b1f6-867041cda39b	SKU-142	\N	CHIKEN DHAKA FULL	0.00	2800.00	999	10	t	2026-06-22 14:04:43.175743	\N	0.00	2026-06-22 14:04:43.175743	\N
f50fb124-b981-468c-bbb5-080e1618fcd2	3b6e1888-6d06-419c-aab4-60e42d8261fa	faa52938-a047-4c26-b1f6-867041cda39b	SKU-143	\N	CHICKEN DRUM STICK HALF	0.00	1200.00	999	10	t	2026-06-22 14:04:43.176332	\N	0.00	2026-06-22 14:04:43.176332	\N
9ac36f6e-6d83-4e7a-a9ab-1521be44f6b8	3b6e1888-6d06-419c-aab4-60e42d8261fa	faa52938-a047-4c26-b1f6-867041cda39b	SKU-144	\N	CHICKEN DRUM STICK FULL	0.00	2600.00	999	10	t	2026-06-22 14:04:43.177203	\N	0.00	2026-06-22 14:04:43.177203	\N
5d14f2fa-0eda-4051-ab62-8be7bbaef8c1	3b6e1888-6d06-419c-aab4-60e42d8261fa	faa52938-a047-4c26-b1f6-867041cda39b	SKU-145	\N	CHICKEN GINGER HALF	0.00	1500.00	999	10	t	2026-06-22 14:04:43.177888	\N	0.00	2026-06-22 14:04:43.177888	\N
de024506-c616-4a76-8d97-eb052697a6f6	3b6e1888-6d06-419c-aab4-60e42d8261fa	faa52938-a047-4c26-b1f6-867041cda39b	SKU-146	\N	CHICKEN GINGER FULL	0.00	3000.00	999	10	t	2026-06-22 14:04:43.178498	\N	0.00	2026-06-22 14:04:43.178498	\N
00dcd8af-a750-46c2-8189-0312ce2ed63b	3b6e1888-6d06-419c-aab4-60e42d8261fa	faa52938-a047-4c26-b1f6-867041cda39b	SKU-147	\N	CHICKEN HARA MASALA HALF	0.00	1400.00	999	10	t	2026-06-22 14:04:43.179087	\N	0.00	2026-06-22 14:04:43.179087	\N
a008fa77-9f72-4289-8e5e-c088fbefe12f	3b6e1888-6d06-419c-aab4-60e42d8261fa	faa52938-a047-4c26-b1f6-867041cda39b	SKU-148	\N	CHICKEN HARA MASALA FULL	0.00	2800.00	999	10	t	2026-06-22 14:04:43.179764	\N	0.00	2026-06-22 14:04:43.179764	\N
13e2c31d-4fb4-4006-907b-a0c6b6e497da	3b6e1888-6d06-419c-aab4-60e42d8261fa	faa52938-a047-4c26-b1f6-867041cda39b	SKU-149	\N	CHICKEN JALFEREZI HALF	0.00	1400.00	999	10	t	2026-06-22 14:04:43.180456	\N	0.00	2026-06-22 14:04:43.180456	\N
af9d978b-8ae2-4418-ab62-5116165737d6	3b6e1888-6d06-419c-aab4-60e42d8261fa	faa52938-a047-4c26-b1f6-867041cda39b	SKU-150	\N	CHICKEN JALFEREZI FULL	0.00	2800.00	999	10	t	2026-06-22 14:04:43.181414	\N	0.00	2026-06-22 14:04:43.181414	\N
8d172d80-6bd7-4faa-b16d-40c61002273f	3b6e1888-6d06-419c-aab4-60e42d8261fa	faa52938-a047-4c26-b1f6-867041cda39b	SKU-151	\N	CHICKEN LOLIPOP HALF	0.00	1200.00	999	10	t	2026-06-22 14:04:43.182073	\N	0.00	2026-06-22 14:04:43.182073	\N
500a9932-3d3d-4334-b6b1-8bc3d727205f	3b6e1888-6d06-419c-aab4-60e42d8261fa	faa52938-a047-4c26-b1f6-867041cda39b	SKU-152	\N	CHICKEN LOLIPOP FULL	0.00	2400.00	999	10	t	2026-06-22 14:04:43.182712	\N	0.00	2026-06-22 14:04:43.182712	\N
6685785a-1893-408f-9efa-1c72a77051f1	3b6e1888-6d06-419c-aab4-60e42d8261fa	faa52938-a047-4c26-b1f6-867041cda39b	SKU-153	\N	CHICKEN MANCHURIAN HALF	0.00	1400.00	999	10	t	2026-06-22 14:04:43.183312	\N	0.00	2026-06-22 14:04:43.183312	\N
d60473a4-ff17-4224-8e55-eae55fd51c29	3b6e1888-6d06-419c-aab4-60e42d8261fa	faa52938-a047-4c26-b1f6-867041cda39b	SKU-154	\N	CHICKEN MANCHURIAN FULL	0.00	2800.00	999	10	t	2026-06-22 14:04:43.183922	\N	0.00	2026-06-22 14:04:43.183922	\N
75cf842b-29e0-42a5-ac22-e7db3d3aac8e	3b6e1888-6d06-419c-aab4-60e42d8261fa	faa52938-a047-4c26-b1f6-867041cda39b	SKU-155	\N	CHICKEN SPICY HALF	0.00	1400.00	999	10	t	2026-06-22 14:04:43.184507	\N	0.00	2026-06-22 14:04:43.184507	\N
fa67ddb7-3673-4ae4-bf8a-312ced6e40f2	3b6e1888-6d06-419c-aab4-60e42d8261fa	faa52938-a047-4c26-b1f6-867041cda39b	SKU-156	\N	CHICKEN SPICY FULL	0.00	2800.00	999	10	t	2026-06-22 14:04:43.185083	\N	0.00	2026-06-22 14:04:43.185083	\N
7f20784b-ec2a-415f-80f4-4518fda87902	3b6e1888-6d06-419c-aab4-60e42d8261fa	b08d6f37-dcfe-42d9-8feb-278d3110e6c2	SKU-157	\N	DHAKA FISH HALF	0.00	1800.00	999	10	t	2026-06-22 14:04:43.185769	\N	0.00	2026-06-22 14:04:43.185769	\N
6aaa9a7f-c380-4e52-85d2-493c457d3e6d	3b6e1888-6d06-419c-aab4-60e42d8261fa	b08d6f37-dcfe-42d9-8feb-278d3110e6c2	SKU-158	\N	DHAKA FISH FULL	0.00	3600.00	999	10	t	2026-06-22 14:04:43.186547	\N	0.00	2026-06-22 14:04:43.186547	\N
67c18238-8617-497c-bb94-4c7032c3e0b0	3b6e1888-6d06-419c-aab4-60e42d8261fa	b08d6f37-dcfe-42d9-8feb-278d3110e6c2	SKU-159	\N	MUTTON DHAKA HALF	0.00	2200.00	999	10	t	2026-06-22 14:04:43.187128	\N	0.00	2026-06-22 14:04:43.187128	\N
42b535eb-ad5a-4125-9657-b8cb48b96d61	3b6e1888-6d06-419c-aab4-60e42d8261fa	b08d6f37-dcfe-42d9-8feb-278d3110e6c2	SKU-160	\N	MUTTON DHAKA FULL	0.00	4400.00	999	10	t	2026-06-22 14:04:43.187772	\N	0.00	2026-06-22 14:04:43.187772	\N
3073e96c-2521-4eb1-8f0f-d96541998bea	3b6e1888-6d06-419c-aab4-60e42d8261fa	e7be9d0e-7afa-4e93-9716-2ca940518177	SKU-161	\N	CHICKEN GOLA KABAB PLATE	0.00	1200.00	999	10	t	2026-06-22 14:04:43.188436	\N	0.00	2026-06-22 14:04:43.188436	\N
34337b0a-3102-4b70-a0b8-0e87f2d6a51e	3b6e1888-6d06-419c-aab4-60e42d8261fa	e7be9d0e-7afa-4e93-9716-2ca940518177	SKU-162	\N	CHICKEN CHEES KABAB PLATE	0.00	1100.00	999	10	t	2026-06-22 14:04:43.189224	\N	0.00	2026-06-22 14:04:43.189224	\N
8aea38bc-3485-453e-9d72-23360b214214	3b6e1888-6d06-419c-aab4-60e42d8261fa	e7be9d0e-7afa-4e93-9716-2ca940518177	SKU-163	\N	CHICKEN TURKISH KABAB PLATE	0.00	1100.00	999	10	t	2026-06-22 14:04:43.189838	\N	0.00	2026-06-22 14:04:43.189838	\N
105daa93-aef0-406d-b54a-01e04091ac1d	3b6e1888-6d06-419c-aab4-60e42d8261fa	e7be9d0e-7afa-4e93-9716-2ca940518177	SKU-164	\N	CHICKEN RESHMI KABAB PLATE	0.00	1000.00	999	10	t	2026-06-22 14:04:43.190407	\N	0.00	2026-06-22 14:04:43.190407	\N
3acf49fa-63e6-4f97-bd76-30dbeeeca6e0	3b6e1888-6d06-419c-aab4-60e42d8261fa	e7be9d0e-7afa-4e93-9716-2ca940518177	SKU-165	\N	CHICKEN MALAI BOTI PLATE	0.00	1200.00	999	10	t	2026-06-22 14:04:43.191007	\N	0.00	2026-06-22 14:04:43.191007	\N
78776a2e-cbe6-4a4d-a10c-ec477e4f97c8	3b6e1888-6d06-419c-aab4-60e42d8261fa	e7be9d0e-7afa-4e93-9716-2ca940518177	SKU-166	\N	CHICKEN BIHARI BOTI PLATE	0.00	1200.00	999	10	t	2026-06-22 14:04:43.191651	\N	0.00	2026-06-22 14:04:43.191651	\N
1ddaf51c-c277-4362-80af-a263cd19c2dc	3b6e1888-6d06-419c-aab4-60e42d8261fa	e7be9d0e-7afa-4e93-9716-2ca940518177	SKU-167	\N	CHICKEN BOTI WITH BONE PLATE	0.00	1100.00	999	10	t	2026-06-22 14:04:43.192571	\N	0.00	2026-06-22 14:04:43.192571	\N
c54e168c-db1b-4e3f-a6ff-01f43db04eaa	3b6e1888-6d06-419c-aab4-60e42d8261fa	e7be9d0e-7afa-4e93-9716-2ca940518177	SKU-168	\N	CHICKEN SHISHKOLI BOTI PLATE	0.00	1200.00	999	10	t	2026-06-22 14:04:43.193413	\N	0.00	2026-06-22 14:04:43.193413	\N
a1c2aa37-4dd5-4747-a640-ea74c34bb506	3b6e1888-6d06-419c-aab4-60e42d8261fa	e7be9d0e-7afa-4e93-9716-2ca940518177	SKU-169	\N	BBQ WINGS PLATE	0.00	800.00	999	10	t	2026-06-22 14:04:43.19423	\N	0.00	2026-06-22 14:04:43.19423	\N
91a3ca93-3ae4-4ea7-af4d-5b29ad688099	3b6e1888-6d06-419c-aab4-60e42d8261fa	e7be9d0e-7afa-4e93-9716-2ca940518177	SKU-170	\N	CHICKEN TIKKA 1PC	0.00	550.00	999	10	t	2026-06-22 14:04:43.194866	\N	0.00	2026-06-22 14:04:43.194866	\N
a4c51427-bc74-4845-b70b-7d9741443272	3b6e1888-6d06-419c-aab4-60e42d8261fa	e7be9d0e-7afa-4e93-9716-2ca940518177	SKU-171	\N	CHICKEN ACHARI TIKKA 1PC	0.00	550.00	999	10	t	2026-06-22 14:04:43.195435	\N	0.00	2026-06-22 14:04:43.195435	\N
63cf3f64-957a-40d0-ab0c-08135968f11c	3b6e1888-6d06-419c-aab4-60e42d8261fa	e7be9d0e-7afa-4e93-9716-2ca940518177	SKU-172	\N	CHICKEN GREEN TIKKA 1PC	0.00	600.00	999	10	t	2026-06-22 14:04:43.196053	\N	0.00	2026-06-22 14:04:43.196053	\N
5f1ce03f-c044-4de2-835d-5b017bf2f7f5	3b6e1888-6d06-419c-aab4-60e42d8261fa	e7be9d0e-7afa-4e93-9716-2ca940518177	SKU-173	\N	CHICKEN QALMI BOTI PLATE 4 PCS	0.00	1200.00	999	10	t	2026-06-22 14:04:43.196666	\N	0.00	2026-06-22 14:04:43.196666	\N
56e33c99-63aa-41b1-ac58-8b5c64bad8c9	3b6e1888-6d06-419c-aab4-60e42d8261fa	e7be9d0e-7afa-4e93-9716-2ca940518177	SKU-174	\N	CHICKEN CHARGA FULL	0.00	3000.00	999	10	t	2026-06-22 14:04:43.197253	\N	0.00	2026-06-22 14:04:43.197253	\N
1dfe7610-0a1e-4ca9-9bc5-a4e57b06c53e	3b6e1888-6d06-419c-aab4-60e42d8261fa	e7be9d0e-7afa-4e93-9716-2ca940518177	SKU-175	\N	CHICKEN MANDI WITH RICE PLATE	0.00	2500.00	999	10	t	2026-06-22 14:04:43.197893	\N	0.00	2026-06-22 14:04:43.197893	\N
9bc96537-e78d-4938-b02b-24d702096748	3b6e1888-6d06-419c-aab4-60e42d8261fa	e7be9d0e-7afa-4e93-9716-2ca940518177	SKU-176	\N	CHICKEN SAJI PLATE	0.00	3000.00	999	10	t	2026-06-22 14:04:43.198481	\N	0.00	2026-06-22 14:04:43.198481	\N
077af207-da60-4f84-aae6-fb8d42553da6	3b6e1888-6d06-419c-aab4-60e42d8261fa	e7be9d0e-7afa-4e93-9716-2ca940518177	SKU-177	\N	MUTTON MANDI WITH RICE 2PC MUTTON JOINT	0.00	3000.00	999	10	t	2026-06-22 14:04:43.199053	\N	0.00	2026-06-22 14:04:43.199053	\N
b4dee60f-b0e0-4eaa-bdfb-a5af651baec2	3b6e1888-6d06-419c-aab4-60e42d8261fa	e7be9d0e-7afa-4e93-9716-2ca940518177	SKU-178	\N	MUTTON NAMKEEN BOTI PLATE	0.00	1400.00	999	10	t	2026-06-22 14:04:43.199628	\N	0.00	2026-06-22 14:04:43.199628	\N
697a1781-5ae6-4d0e-b2c1-e5ecc924bab7	3b6e1888-6d06-419c-aab4-60e42d8261fa	e7be9d0e-7afa-4e93-9716-2ca940518177	SKU-179	\N	MUTTON SAJI 1 KG WITH RICE	0.00	5000.00	999	10	t	2026-06-22 14:04:43.200195	\N	0.00	2026-06-22 14:04:43.200195	\N
d435faed-c8b4-4aec-afcd-27a8aabffa0a	3b6e1888-6d06-419c-aab4-60e42d8261fa	e7be9d0e-7afa-4e93-9716-2ca940518177	SKU-180	\N	CHICKEN MALAI TIKKA	0.00	600.00	999	10	t	2026-06-22 14:04:43.200807	\N	0.00	2026-06-22 14:04:43.200807	\N
1f54def7-3943-4d3a-9115-f73e9ab822e9	3b6e1888-6d06-419c-aab4-60e42d8261fa	139002b0-0e92-43b5-9bea-d0161204d289	SKU-181	\N	FISH FRIED SINDHI STYLE FULL	0.00	3000.00	999	10	t	2026-06-22 14:04:43.201407	\N	0.00	2026-06-22 14:04:43.201407	\N
3db5fc8b-44e1-4d03-9a62-57550a754da7	3b6e1888-6d06-419c-aab4-60e42d8261fa	139002b0-0e92-43b5-9bea-d0161204d289	SKU-182	\N	FISH FRIED VEGETABLE WITH RICE HALF	0.00	1800.00	999	10	t	2026-06-22 14:04:43.20201	\N	0.00	2026-06-22 14:04:43.20201	\N
0df6c9f7-f568-4e71-9b44-518c3cd760d0	3b6e1888-6d06-419c-aab4-60e42d8261fa	139002b0-0e92-43b5-9bea-d0161204d289	SKU-183	\N	FISH FRIED VEGETABLE WITH RICE FULL	0.00	3600.00	999	10	t	2026-06-22 14:04:43.20259	\N	0.00	2026-06-22 14:04:43.20259	\N
1d950568-9715-44bd-b429-785f18f197bf	3b6e1888-6d06-419c-aab4-60e42d8261fa	139002b0-0e92-43b5-9bea-d0161204d289	SKU-184	\N	FISH FRIED WITH VEGETABLE HALF	0.00	1600.00	999	10	t	2026-06-22 14:04:43.203158	\N	0.00	2026-06-22 14:04:43.203158	\N
5e76410e-2357-4a7e-8a82-08ff695c881d	3b6e1888-6d06-419c-aab4-60e42d8261fa	139002b0-0e92-43b5-9bea-d0161204d289	SKU-185	\N	FISH FRIED WITH VEGETABLE FULL	0.00	3200.00	999	10	t	2026-06-22 14:04:43.203728	\N	0.00	2026-06-22 14:04:43.203728	\N
5e2b1df4-ad17-4f36-90b7-1c8c78366b19	3b6e1888-6d06-419c-aab4-60e42d8261fa	139002b0-0e92-43b5-9bea-d0161204d289	SKU-186	\N	FISH KARAHI 1KG	0.00	1500.00	999	10	t	2026-06-22 14:04:43.204358	\N	0.00	2026-06-22 14:04:43.204358	\N
9320c650-8ba6-4f64-9125-e4981e5aa452	3b6e1888-6d06-419c-aab4-60e42d8261fa	139002b0-0e92-43b5-9bea-d0161204d289	SKU-187	\N	FISH PULAO HALF	0.00	2000.00	999	10	t	2026-06-22 14:04:43.204949	\N	0.00	2026-06-22 14:04:43.204949	\N
5065417c-7330-4992-b96f-7ae3ae6e1dda	3b6e1888-6d06-419c-aab4-60e42d8261fa	139002b0-0e92-43b5-9bea-d0161204d289	SKU-188	\N	FISH PULAO FULL	0.00	4000.00	999	10	t	2026-06-22 14:04:43.205544	\N	0.00	2026-06-22 14:04:43.205544	\N
8a52610c-b6d1-4fac-9599-006a796086ae	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-189	\N	CHICKEN BALOCHI KARAHI HALF	0.00	1300.00	999	10	t	2026-06-22 14:04:43.206129	\N	0.00	2026-06-22 14:04:43.206129	\N
d6a3b269-3d5b-4f4f-b341-9ff44124966f	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-190	\N	CHICKEN BALOCHI KARAHI FULL	0.00	2600.00	999	10	t	2026-06-22 14:04:43.206753	\N	0.00	2026-06-22 14:04:43.206753	\N
17919497-b791-47d5-8fce-ac277abd9e6f	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-191	\N	CHICKEN BROWN KARAHI HALF	0.00	1300.00	999	10	t	2026-06-22 14:04:43.207338	\N	0.00	2026-06-22 14:04:43.207338	\N
fdc57255-e208-4844-83cb-655335ec10c3	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-192	\N	CHICKEN BROWN KARAHI FULL	0.00	2600.00	999	10	t	2026-06-22 14:04:43.207921	\N	0.00	2026-06-22 14:04:43.207921	\N
6f19b7fe-b4a6-45ed-ad6a-80e4cdada76c	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-193	\N	CHICKEN KOILA KRAHI HALF	0.00	1300.00	999	10	t	2026-06-22 14:04:43.208559	\N	0.00	2026-06-22 14:04:43.208559	\N
d7bc3c40-5250-4c3f-bb5e-05b2f548d41a	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-194	\N	CHICKEN KOILA KARAHI FULL	0.00	2600.00	999	10	t	2026-06-22 14:04:43.209328	\N	0.00	2026-06-22 14:04:43.209328	\N
b3b16520-6997-4792-a6b8-7260565258e6	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-195	\N	CHICKEN LAHORI KARAHI HALF	0.00	1300.00	999	10	t	2026-06-22 14:04:43.209972	\N	0.00	2026-06-22 14:04:43.209972	\N
ab20d069-cc52-4dd3-b95e-c4e8f3b328e7	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-196	\N	CHICKEN LAHORI KARAHI FULL	0.00	2600.00	999	10	t	2026-06-22 14:04:43.210578	\N	0.00	2026-06-22 14:04:43.210578	\N
6aa68cd4-76f3-4a00-a751-2da30ce4de65	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-197	\N	CHICKEN PESHAWARI KARAHI HALF	0.00	1300.00	999	10	t	2026-06-22 14:04:43.211325	\N	0.00	2026-06-22 14:04:43.211325	\N
7e8827b9-9e4e-496b-baa2-23e378e23a7b	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-198	\N	CHICKEN PESHAWARI KARAHI FULL	0.00	2600.00	999	10	t	2026-06-22 14:04:43.21196	\N	0.00	2026-06-22 14:04:43.21196	\N
66eb6b7d-ab07-488d-9c17-fdfdb1620faa	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-199	\N	CHICKEN CRUNCH HALF	0.00	1400.00	999	10	t	2026-06-22 14:04:43.21258	\N	0.00	2026-06-22 14:04:43.21258	\N
e4ddcacf-2111-4147-9dc0-bc330da0b978	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-200	\N	CHICKEN CRUNCH I FULL	0.00	2800.00	999	10	t	2026-06-22 14:04:43.213205	\N	0.00	2026-06-22 14:04:43.213205	\N
ba4d4c0b-b8d7-4204-8b10-5eef7278fa23	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-201	\N	CHICKEN RED KARAHI HALF	0.00	1300.00	999	10	t	2026-06-22 14:04:43.213803	\N	0.00	2026-06-22 14:04:43.213803	\N
c0f383be-9e0e-4bd7-ae67-507c6dd8217b	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-202	\N	CHICKEN RED KARAHI FULL	0.00	2600.00	999	10	t	2026-06-22 14:04:43.214382	\N	0.00	2026-06-22 14:04:43.214382	\N
f5baaa66-3487-4b41-85b3-de7cdb2c464b	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-203	\N	CHICKEN RED MAKHNI KRAHI HALF	0.00	1400.00	999	10	t	2026-06-22 14:04:43.214965	\N	0.00	2026-06-22 14:04:43.214965	\N
727039d3-2eb4-47ee-9cdb-ef30bd25f01c	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-204	\N	CHICKEN RED MAKHANI KARAHI FULL	0.00	2800.00	999	10	t	2026-06-22 14:04:43.215534	\N	0.00	2026-06-22 14:04:43.215534	\N
6422ca6f-867e-4690-801f-022f49c1fba5	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-205	\N	CHICKEN SHINWARI KARAHI HALF	0.00	1400.00	999	10	t	2026-06-22 14:04:43.216214	\N	0.00	2026-06-22 14:04:43.216214	\N
b760a924-5c19-419f-ae34-c99b20ed3de5	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-206	\N	CHICKEN SHINWARI KARHI FULL	0.00	2800.00	999	10	t	2026-06-22 14:04:43.216833	\N	0.00	2026-06-22 14:04:43.216833	\N
59485e3d-a57a-4dfc-bf2d-ae96b0c9c70c	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-207	\N	CHICKEN GREEN KARAHI HALF	0.00	1400.00	999	10	t	2026-06-22 14:04:43.217429	\N	0.00	2026-06-22 14:04:43.217429	\N
b550b8df-d86f-4923-a68c-eb8dbdbea948	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-208	\N	CHICKEN GREN KARAHI FULL	0.00	2800.00	999	10	t	2026-06-22 14:04:43.218016	\N	0.00	2026-06-22 14:04:43.218016	\N
16c51098-1b84-4ef6-99d0-65dc710f17fc	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-209	\N	CHICKEN WHITE KARAHI HALF	0.00	1400.00	999	10	t	2026-06-22 14:04:43.218591	\N	0.00	2026-06-22 14:04:43.218591	\N
08f131da-8afa-466f-af99-a16c3fe9ca33	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-210	\N	CHICKEN WHITE KARAHI FULL	0.00	2800.00	999	10	t	2026-06-22 14:04:43.219165	\N	0.00	2026-06-22 14:04:43.219165	\N
8096eb45-215f-4f2b-b89c-dee9e896e270	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-211	\N	MUTTON BROWN KARAHI HALF	0.00	2000.00	999	10	t	2026-06-22 14:04:43.219725	\N	0.00	2026-06-22 14:04:43.219725	\N
a56650d9-0c07-4fc1-9224-4a31ec5d5bff	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-212	\N	MUTTON BROWN KARAHI FULL	0.00	4000.00	999	10	t	2026-06-22 14:04:43.220319	\N	0.00	2026-06-22 14:04:43.220319	\N
0ed27812-844a-4f2e-805f-879977ec0243	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-213	\N	MUTTON GREEN KARAHI HALF	0.00	2000.00	999	10	t	2026-06-22 14:04:43.220937	\N	0.00	2026-06-22 14:04:43.220937	\N
d8935a39-0cae-4896-a0bd-9a720940c808	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-214	\N	MUTTON GREEN KARAHI FULL	0.00	4000.00	999	10	t	2026-06-22 14:04:43.221537	\N	0.00	2026-06-22 14:04:43.221537	\N
08325f3d-c1f5-42d2-9834-2649144631f7	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-215	\N	MUTTON RED KARAHI HALF	0.00	2000.00	999	10	t	2026-06-22 14:04:43.222202	\N	0.00	2026-06-22 14:04:43.222202	\N
9c60206c-a17d-4f70-a8a9-a06909f1b642	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-216	\N	MUTTON RED KARAHI FULL	0.00	4000.00	999	10	t	2026-06-22 14:04:43.223067	\N	0.00	2026-06-22 14:04:43.223067	\N
2f8b527f-4e7a-474a-b847-68ed2d9c79f5	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-217	\N	MUTTON KOILA KARAHI HALF	0.00	2000.00	999	10	t	2026-06-22 14:04:43.223868	\N	0.00	2026-06-22 14:04:43.223868	\N
211157f0-e36c-45e2-8f6d-defa98a03bd5	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-218	\N	MUTTON KOILA KARAHI FULL	0.00	4000.00	999	10	t	2026-06-22 14:04:43.225406	\N	0.00	2026-06-22 14:04:43.225406	\N
9f6b5a31-3b53-4f23-a5a8-f0a9cd4156f9	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-219	\N	MUTTON LAHORI KRAHI HALF	0.00	2000.00	999	10	t	2026-06-22 14:04:43.226197	\N	0.00	2026-06-22 14:04:43.226197	\N
fa19293c-5763-498a-aa46-293a66979d4e	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-220	\N	MUTTON LAHORI KARAHI FULL	0.00	4000.00	999	10	t	2026-06-22 14:04:43.226911	\N	0.00	2026-06-22 14:04:43.226911	\N
9913d59b-5ec2-44d5-9432-064c6080ea3e	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-221	\N	MUTTON PESHAWRI KARAHI HALF	0.00	2000.00	999	10	t	2026-06-22 14:04:43.227802	\N	0.00	2026-06-22 14:04:43.227802	\N
f6b0ad96-f10a-4d7a-998b-4dbfceeb7234	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-222	\N	MUTTON PESHAWRI KARAHI FULL	0.00	4000.00	999	10	t	2026-06-22 14:04:43.228493	\N	0.00	2026-06-22 14:04:43.228493	\N
11b05fc9-9fe8-4dae-b8b6-b7f3adab66ee	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-223	\N	MUTTON SHINWARI KARHI HALF	0.00	2000.00	999	10	t	2026-06-22 14:04:43.229131	\N	0.00	2026-06-22 14:04:43.229131	\N
f47b0378-594e-4580-a2a9-148801acfdc7	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-224	\N	MUTTON SHINWARI KARAHI FULL	0.00	4000.00	999	10	t	2026-06-22 14:04:43.229728	\N	0.00	2026-06-22 14:04:43.229728	\N
beee47e2-51f1-4334-b94f-3c95c4f6fb1f	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-225	\N	MUTTON WHITE KRAHI HALF	0.00	2000.00	999	10	t	2026-06-22 14:04:43.230342	\N	0.00	2026-06-22 14:04:43.230342	\N
a4bb3079-b8c2-46c9-9841-f9d00843a323	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-226	\N	MUTTON WHITE KARAHI FULL	0.00	4000.00	999	10	t	2026-06-22 14:04:43.230925	\N	0.00	2026-06-22 14:04:43.230925	\N
d8e8513a-e588-4624-886c-f11c73367254	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-227	\N	KABAB KARAHI HALF	0.00	1500.00	999	10	t	2026-06-22 14:04:43.23283	\N	0.00	2026-06-22 14:04:43.23283	\N
d6a034da-a27c-4a46-b0d7-f0f91cbed9bb	3b6e1888-6d06-419c-aab4-60e42d8261fa	4d943302-e775-4079-8c15-b181aba5be05	SKU-228	\N	KABAR KARAHI FULL	0.00	3000.00	999	10	t	2026-06-22 14:04:43.233547	\N	0.00	2026-06-22 14:04:43.233547	\N
88ec10fb-1a37-4dca-a771-2056cbf48a23	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-229	\N	AFGHANI MUTTON CHOPS PLATE	0.00	1400.00	999	10	t	2026-06-22 14:04:43.234194	\N	0.00	2026-06-22 14:04:43.234194	\N
64416ad2-5a5f-4b51-b546-320ddec7712f	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-230	\N	CHICKEN TIKKA FRIED	0.00	550.00	999	10	t	2026-06-22 14:04:43.234804	\N	0.00	2026-06-22 14:04:43.234804	\N
4c4e1947-5360-4c66-bc2c-68798caa89fd	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-231	\N	CHICKEN CUTLET 2 PCS	0.00	1100.00	999	10	t	2026-06-22 14:04:43.235421	\N	0.00	2026-06-22 14:04:43.235421	\N
50b14ee6-dbdf-4de4-9326-7ff50c7312c0	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-232	\N	CHICKEN MASALA HALF	0.00	1400.00	999	10	t	2026-06-22 14:04:43.236021	\N	0.00	2026-06-22 14:04:43.236021	\N
d95444ec-94cd-4bbf-95f8-8433c67b4689	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-233	\N	CHICKEN MASALA FULL	0.00	2600.00	999	10	t	2026-06-22 14:04:43.236642	\N	0.00	2026-06-22 14:04:43.236642	\N
178dbab1-f59c-47ef-b09b-74196d31b336	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-234	\N	CHICKEN QEEMA PLATE	0.00	800.00	999	10	t	2026-06-22 14:04:43.237226	\N	0.00	2026-06-22 14:04:43.237226	\N
242dfb45-7bd2-410e-8e86-379f1c5b1ee7	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-235	\N	CHICKEN SPRING HALF	0.00	1400.00	999	10	t	2026-06-22 14:04:43.237808	\N	0.00	2026-06-22 14:04:43.237808	\N
93833628-202c-4762-93e9-f20c0324d312	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-236	\N	CHICKEN SPRING FULL	0.00	2800.00	999	10	t	2026-06-22 14:04:43.238386	\N	0.00	2026-06-22 14:04:43.238386	\N
989e9c7c-9b4a-4c93-8d5b-a41b6519f1cc	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-237	\N	MUTTON BROWN HALF	0.00	2000.00	999	10	t	2026-06-22 14:04:43.238973	\N	0.00	2026-06-22 14:04:43.238973	\N
c067b9d2-4263-440c-8943-067b303ae961	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-238	\N	MUTTON BROWN FULL	0.00	4000.00	999	10	t	2026-06-22 14:04:43.239557	\N	0.00	2026-06-22 14:04:43.239557	\N
57c12619-3e69-4cd3-bfc4-b3e26bf012ff	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-239	\N	MUTTON JOINT CURRY PLATE	0.00	1200.00	999	10	t	2026-06-22 14:04:43.240297	\N	0.00	2026-06-22 14:04:43.240297	\N
e04406fc-c884-48e3-a117-59ff4ca84aea	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-240	\N	MUTTON JOINT FRIED	0.00	1150.00	999	10	t	2026-06-22 14:04:43.240981	\N	0.00	2026-06-22 14:04:43.240981	\N
f98d938a-2dfa-4121-a5cd-8089320bb1ca	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-241	\N	MUTTON JOINT GREEN	0.00	1200.00	999	10	t	2026-06-22 14:04:43.241602	\N	0.00	2026-06-22 14:04:43.241602	\N
d524e846-8984-4cc5-a878-01bc4dec38dc	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-242	\N	MUTTON JOINT MASALA	0.00	1200.00	999	10	t	2026-06-22 14:04:43.242199	\N	0.00	2026-06-22 14:04:43.242199	\N
a14e003c-6167-417b-bffa-52d9dcea379e	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-243	\N	MUTTON MASALA HALF	0.00	2000.00	999	10	t	2026-06-22 14:04:43.242785	\N	0.00	2026-06-22 14:04:43.242785	\N
441774d3-c555-4ee3-8fab-4584e86c0ec5	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-244	\N	MUTTON MASAL FULL	0.00	4000.00	999	10	t	2026-06-22 14:04:43.243406	\N	0.00	2026-06-22 14:04:43.243406	\N
cf689da6-9b30-438c-85d1-03e5c8946e86	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-245	\N	MUTTON QEEMA PLATE	0.00	900.00	999	10	t	2026-06-22 14:04:43.244003	\N	0.00	2026-06-22 14:04:43.244003	\N
3ae8e6c2-3ddb-4cf6-8605-0f8971e71c8d	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-246	\N	PANEER KARAHI HALF	0.00	1300.00	999	10	t	2026-06-22 14:04:43.244588	\N	0.00	2026-06-22 14:04:43.244588	\N
b8747c74-63e3-4eda-aa02-19a26d32f416	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-247	\N	PANEER KARAHI FULL	0.00	2600.00	999	10	t	2026-06-22 14:04:43.245226	\N	0.00	2026-06-22 14:04:43.245226	\N
d78ca6ca-bbc1-4d49-97e2-d3cb31f19670	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-248	\N	VEGETABLE KARAHI HALF	0.00	800.00	999	10	t	2026-06-22 14:04:43.24586	\N	0.00	2026-06-22 14:04:43.24586	\N
9802ca32-d788-4ec3-a82b-f081dd924c67	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-249	\N	VEGETABLE KARAHI FULL	0.00	1600.00	999	10	t	2026-06-22 14:04:43.246616	\N	0.00	2026-06-22 14:04:43.246616	\N
3cf15a12-c3b3-4386-995b-de8c6e62d446	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-250	\N	CUTLET HALF	0.00	600.00	999	10	t	2026-06-22 14:04:43.247579	\N	0.00	2026-06-22 14:04:43.247579	\N
d81ddcb0-0150-46d7-9b46-f0402f8af1b8	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-251	\N	CUTLET FULL	0.00	1200.00	999	10	t	2026-06-22 14:04:43.248534	\N	0.00	2026-06-22 14:04:43.248534	\N
1da10a2b-aa7c-40b4-8533-ef555918daa7	3b6e1888-6d06-419c-aab4-60e42d8261fa	904dfd9f-5351-4da7-8576-d53a3a2b4a70	SKU-252	\N	MUTTON GREEN SAJJI	0.00	4400.00	999	10	t	2026-06-22 14:04:43.249745	\N	0.00	2026-06-22 14:04:43.249745	\N
5303b652-d902-4cbc-9189-fdc3a189744f	3b6e1888-6d06-419c-aab4-60e42d8261fa	a021ac76-2bac-4344-8b83-904c232bbd8e	SKU-253	\N	CHAPATI	0.00	50.00	999	10	t	2026-06-22 14:04:43.250468	\N	0.00	2026-06-22 14:04:43.250468	\N
9d7941b0-261d-4968-9137-dd6e6f73c54a	3b6e1888-6d06-419c-aab4-60e42d8261fa	a021ac76-2bac-4344-8b83-904c232bbd8e	SKU-254	\N	ROGNI NAAN	0.00	100.00	999	10	t	2026-06-22 14:04:43.251107	\N	0.00	2026-06-22 14:04:43.251107	\N
4b3d8b6c-f321-438b-bd44-28af0942df06	3b6e1888-6d06-419c-aab4-60e42d8261fa	a021ac76-2bac-4344-8b83-904c232bbd8e	SKU-255	\N	CHEESE NAAN	0.00	200.00	999	10	t	2026-06-22 14:04:43.251727	\N	0.00	2026-06-22 14:04:43.251727	\N
cb3ee84e-ae94-4040-bf57-87f6a5ed9e8d	3b6e1888-6d06-419c-aab4-60e42d8261fa	a021ac76-2bac-4344-8b83-904c232bbd8e	SKU-256	\N	GARLIC NAAN	0.00	80.00	999	10	t	2026-06-22 14:04:43.252313	\N	0.00	2026-06-22 14:04:43.252313	\N
b5df5d42-1e7f-4774-8ad5-4987e45f567e	3b6e1888-6d06-419c-aab4-60e42d8261fa	a021ac76-2bac-4344-8b83-904c232bbd8e	SKU-257	\N	KALONGI NAAN	0.00	80.00	999	10	t	2026-06-22 14:04:43.252941	\N	0.00	2026-06-22 14:04:43.252941	\N
479646cf-f8b0-4624-a5ca-0cca92681bd9	3b6e1888-6d06-419c-aab4-60e42d8261fa	a021ac76-2bac-4344-8b83-904c232bbd8e	SKU-258	\N	KANDHARI NAAN	0.00	100.00	999	10	t	2026-06-22 14:04:43.253547	\N	0.00	2026-06-22 14:04:43.253547	\N
2be35e5c-17c1-4df6-9fa4-cf3b9cd682e4	3b6e1888-6d06-419c-aab4-60e42d8261fa	a021ac76-2bac-4344-8b83-904c232bbd8e	SKU-259	\N	PLAIN NAAN	0.00	70.00	999	10	t	2026-06-22 14:04:43.25415	\N	0.00	2026-06-22 14:04:43.25415	\N
6a8f2009-7769-413c-9437-dc88daf93b62	3b6e1888-6d06-419c-aab4-60e42d8261fa	969230a3-633c-442a-a2cf-384e539dad4e	SKU-260	\N	CHICKEN MAKHNI HANDI HALF	0.00	1600.00	999	10	t	2026-06-22 14:04:43.254756	\N	0.00	2026-06-22 14:04:43.254756	\N
075718fb-2dac-42ee-80d6-b0ef8e84bb69	3b6e1888-6d06-419c-aab4-60e42d8261fa	969230a3-633c-442a-a2cf-384e539dad4e	SKU-261	\N	CHICKEN MAKHNI HANDI FULL	0.00	3200.00	999	10	t	2026-06-22 14:04:43.255351	\N	0.00	2026-06-22 14:04:43.255351	\N
6053ea83-188c-4128-ad5b-fd30b1e5d2b9	3b6e1888-6d06-419c-aab4-60e42d8261fa	969230a3-633c-442a-a2cf-384e539dad4e	SKU-262	\N	BUTTERE CHICKEN HANDI HALF	0.00	1500.00	999	10	t	2026-06-22 14:04:43.256307	\N	0.00	2026-06-22 14:04:43.256307	\N
4f6fda87-3ab5-4df6-a884-51f4c16b774e	3b6e1888-6d06-419c-aab4-60e42d8261fa	969230a3-633c-442a-a2cf-384e539dad4e	SKU-263	\N	BUTTERE CHICKEN HANDI FULL	0.00	3000.00	999	10	t	2026-06-22 14:04:43.257012	\N	0.00	2026-06-22 14:04:43.257012	\N
6380b9f8-58ec-4979-82ca-7da9c4bc2a6e	3b6e1888-6d06-419c-aab4-60e42d8261fa	969230a3-633c-442a-a2cf-384e539dad4e	SKU-264	\N	CHICKEN ACHARI HANDI HALF	0.00	1400.00	999	10	t	2026-06-22 14:04:43.257661	\N	0.00	2026-06-22 14:04:43.257661	\N
bdeb275f-1e76-4867-b72d-ddc8a66abe11	3b6e1888-6d06-419c-aab4-60e42d8261fa	969230a3-633c-442a-a2cf-384e539dad4e	SKU-265	\N	CHICKEN ACHARI HANDI FULL	0.00	2800.00	999	10	t	2026-06-22 14:04:43.258284	\N	0.00	2026-06-22 14:04:43.258284	\N
21634b38-3d74-411e-acdb-75c5fc7cc8ee	3b6e1888-6d06-419c-aab4-60e42d8261fa	969230a3-633c-442a-a2cf-384e539dad4e	SKU-266	\N	CHICKEN RED HANDI HALF	0.00	1400.00	999	10	t	2026-06-22 14:04:43.258882	\N	0.00	2026-06-22 14:04:43.258882	\N
4053d204-8cee-4faa-a4d4-7926f639023d	3b6e1888-6d06-419c-aab4-60e42d8261fa	969230a3-633c-442a-a2cf-384e539dad4e	SKU-267	\N	CHICKEN RED HANDI FULL	0.00	2800.00	999	10	t	2026-06-22 14:04:43.259457	\N	0.00	2026-06-22 14:04:43.259457	\N
ef8dabdf-0775-4d8e-b5e3-60a2eab0d151	3b6e1888-6d06-419c-aab4-60e42d8261fa	969230a3-633c-442a-a2cf-384e539dad4e	SKU-268	\N	CHICKEN RED MAKHNI HANDI HALF	0.00	1600.00	999	10	t	2026-06-22 14:04:43.26003	\N	0.00	2026-06-22 14:04:43.26003	\N
ee611422-ac0e-42d1-82ec-5e0985e05f19	3b6e1888-6d06-419c-aab4-60e42d8261fa	969230a3-633c-442a-a2cf-384e539dad4e	SKU-269	\N	CHICKEN RED MAKHNI HANDI FULL	0.00	3200.00	999	10	t	2026-06-22 14:04:43.260626	\N	0.00	2026-06-22 14:04:43.260626	\N
95f54db9-3904-4f43-afe6-58645cf9f4f7	3b6e1888-6d06-419c-aab4-60e42d8261fa	476e2083-ccae-4263-a737-dd71b9f04d3e	SKU-270	\N	MUTTON WHITE HANDI HALF	0.00	2200.00	999	10	t	2026-06-22 14:04:43.26135	\N	0.00	2026-06-22 14:04:43.26135	\N
35c084eb-3145-4c05-bd77-1f15c58dccf2	3b6e1888-6d06-419c-aab4-60e42d8261fa	476e2083-ccae-4263-a737-dd71b9f04d3e	SKU-271	\N	MUTTON WHITE MAKHNI HANDI FULL	0.00	4400.00	999	10	t	2026-06-22 14:04:43.261963	\N	0.00	2026-06-22 14:04:43.261963	\N
99b71b5c-300a-4458-a084-3e6b59bc6e6f	3b6e1888-6d06-419c-aab4-60e42d8261fa	476e2083-ccae-4263-a737-dd71b9f04d3e	SKU-272	\N	MUTTON GREEN HANDI HALF	0.00	2200.00	999	10	t	2026-06-22 14:04:43.262588	\N	0.00	2026-06-22 14:04:43.262588	\N
ff7c6bf8-0853-4d39-930a-8bdbb7d3748c	3b6e1888-6d06-419c-aab4-60e42d8261fa	476e2083-ccae-4263-a737-dd71b9f04d3e	SKU-273	\N	MUTTON GREEN HANDI FULL	0.00	4400.00	999	10	t	2026-06-22 14:04:43.263179	\N	0.00	2026-06-22 14:04:43.263179	\N
83420f5e-7da0-4554-92c1-21b0c817a5e9	3b6e1888-6d06-419c-aab4-60e42d8261fa	476e2083-ccae-4263-a737-dd71b9f04d3e	SKU-274	\N	MUTTON RED HANDI HALF	0.00	2000.00	999	10	t	2026-06-22 14:04:43.263757	\N	0.00	2026-06-22 14:04:43.263757	\N
2dc33227-0ba7-4241-b60c-00622ab13404	3b6e1888-6d06-419c-aab4-60e42d8261fa	476e2083-ccae-4263-a737-dd71b9f04d3e	SKU-275	\N	MUTTON RED HANDI FULL	0.00	4000.00	999	10	t	2026-06-22 14:04:43.264325	\N	0.00	2026-06-22 14:04:43.264325	\N
f01816d4-3ccd-4ff6-90bf-ab5015dde064	3b6e1888-6d06-419c-aab4-60e42d8261fa	476e2083-ccae-4263-a737-dd71b9f04d3e	SKU-276	\N	MUTTON RED MAKHNI HANDI HALF	0.00	2200.00	999	10	t	2026-06-22 14:04:43.264899	\N	0.00	2026-06-22 14:04:43.264899	\N
19c3e983-9316-4976-bff0-7078a363f328	3b6e1888-6d06-419c-aab4-60e42d8261fa	476e2083-ccae-4263-a737-dd71b9f04d3e	SKU-277	\N	MUTTON RED MAKHNI HANDI FULL	0.00	4400.00	999	10	t	2026-06-22 14:04:43.26547	\N	0.00	2026-06-22 14:04:43.26547	\N
f3105a9c-be07-41ee-953b-f259c56f0ad3	3b6e1888-6d06-419c-aab4-60e42d8261fa	476e2083-ccae-4263-a737-dd71b9f04d3e	SKU-278	\N	MUTTON WHITE HANDI HALF	0.00	2000.00	999	10	t	2026-06-22 14:04:43.266037	\N	0.00	2026-06-22 14:04:43.266037	\N
a2e0c3fe-14d6-4f02-8510-61a71b86ca1b	3b6e1888-6d06-419c-aab4-60e42d8261fa	476e2083-ccae-4263-a737-dd71b9f04d3e	SKU-279	\N	MUTTON WHITE HANDI FULL	0.00	4000.00	999	10	t	2026-06-22 14:04:43.266615	\N	0.00	2026-06-22 14:04:43.266615	\N
47d957b9-3e7b-46e8-898f-319c25a68674	3b6e1888-6d06-419c-aab4-60e42d8261fa	47a672d9-35fe-42a7-84c8-1aa31c0a3d70	SKU-280	\N	AFGHANI PLATTER CHICKEN	0.00	4500.00	999	10	t	2026-06-22 14:04:43.267173	\N	0.00	2026-06-22 14:04:43.267173	\N
a49208c2-2c80-4d96-9902-3038144c74fe	3b6e1888-6d06-419c-aab4-60e42d8261fa	47a672d9-35fe-42a7-84c8-1aa31c0a3d70	SKU-281	\N	ARABIC PLATTER CHICKEN	0.00	3600.00	999	10	t	2026-06-22 14:04:43.267759	\N	0.00	2026-06-22 14:04:43.267759	\N
9e16fc50-c774-4982-ac9b-bc03b7d3186e	3b6e1888-6d06-419c-aab4-60e42d8261fa	47a672d9-35fe-42a7-84c8-1aa31c0a3d70	SKU-282	\N	BAR BQ PLATTER MIX HALF	0.00	2000.00	999	10	t	2026-06-22 14:04:43.268353	\N	0.00	2026-06-22 14:04:43.268353	\N
9880d924-8973-499d-9796-d8297124aa41	3b6e1888-6d06-419c-aab4-60e42d8261fa	47a672d9-35fe-42a7-84c8-1aa31c0a3d70	SKU-283	\N	BAR BQ MIX PLATTER FULL	0.00	4000.00	999	10	t	2026-06-22 14:04:43.268935	\N	0.00	2026-06-22 14:04:43.268935	\N
f5ecab31-b353-4af4-891a-90b83e33f39c	3b6e1888-6d06-419c-aab4-60e42d8261fa	47a672d9-35fe-42a7-84c8-1aa31c0a3d70	SKU-284	\N	CHICKEN HALF PLATTER WITH RICE	0.00	2500.00	999	10	t	2026-06-22 14:04:43.269494	\N	0.00	2026-06-22 14:04:43.269494	\N
5161e9cc-d644-4b5d-b1b9-42a6e39d9600	3b6e1888-6d06-419c-aab4-60e42d8261fa	47a672d9-35fe-42a7-84c8-1aa31c0a3d70	SKU-285	\N	SAFRA PLATTER CHICKEN	0.00	8500.00	999	10	t	2026-06-22 14:04:43.270069	\N	0.00	2026-06-22 14:04:43.270069	\N
70c96cbb-dd3f-464c-ab99-fe3e3e0b3d2a	3b6e1888-6d06-419c-aab4-60e42d8261fa	47a672d9-35fe-42a7-84c8-1aa31c0a3d70	SKU-286	\N	MEHFIL CHICKEN PLATTER	0.00	14000.00	999	10	t	2026-06-22 14:04:43.270633	\N	0.00	2026-06-22 14:04:43.270633	\N
ebd2920d-8d0f-455d-a0e3-6e6b458b6ae4	3b6e1888-6d06-419c-aab4-60e42d8261fa	47a672d9-35fe-42a7-84c8-1aa31c0a3d70	SKU-287	\N	MIX PLATTER CHICKEN	0.00	3000.00	999	10	t	2026-06-22 14:04:43.27152	\N	0.00	2026-06-22 14:04:43.27152	\N
e1eb3910-844e-4226-9041-440bea4a0a97	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-288	\N	CH VEGETABLE CHICKEN	0.00	1200.00	999	10	t	2026-06-22 14:04:43.272268	\N	0.00	2026-06-22 14:04:43.272268	\N
35111b18-4d47-41f8-be55-ea5b2d1cb4d7	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-289	\N	MASHROOM KARAHI HALF	0.00	1300.00	999	10	t	2026-06-22 14:04:43.27295	\N	0.00	2026-06-22 14:04:43.27295	\N
d0f3b906-1350-486f-8827-489daf6f9172	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-290	\N	MASHROOM KARHI FULL	0.00	2600.00	999	10	t	2026-06-22 14:04:43.273629	\N	0.00	2026-06-22 14:04:43.273629	\N
94fe15a8-1ab8-413f-978f-7b61b143f990	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-291	\N	MIX VEGETABLE	0.00	450.00	999	10	t	2026-06-22 14:04:43.27432	\N	0.00	2026-06-22 14:04:43.27432	\N
8cb8f0bd-3d87-4d90-9821-6c9b619dea1a	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-292	\N	VEGETABLE HANDI HALF	0.00	700.00	999	10	t	2026-06-22 14:04:43.276204	\N	0.00	2026-06-22 14:04:43.276204	\N
25df6f66-1411-45cc-8a73-4cc79cc28561	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-293	\N	VEGETABLE HANDI FULL	0.00	1400.00	999	10	t	2026-06-22 14:04:43.277014	\N	0.00	2026-06-22 14:04:43.277014	\N
04daced1-232c-4f62-bcc4-f517b46c9f0f	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-294	\N	MIX VEGETABLE WHITE	0.00	500.00	999	10	t	2026-06-22 14:04:43.277736	\N	0.00	2026-06-22 14:04:43.277736	\N
4ece3f98-3e96-4a14-b70f-4e137802fba2	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-295	\N	PANEER HANDI HALF	0.00	1400.00	999	10	t	2026-06-22 14:04:43.278435	\N	0.00	2026-06-22 14:04:43.278435	\N
925c8dcf-32a7-4328-b1fe-57ecf8d087b1	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-296	\N	PANEER HANDI FULL	0.00	2800.00	999	10	t	2026-06-22 14:04:43.27913	\N	0.00	2026-06-22 14:04:43.27913	\N
3a167ea3-966e-4452-b3c0-3131019efbb2	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-297	\N	PANEER PAKORA HALF	0.00	1300.00	999	10	t	2026-06-22 14:04:43.279961	\N	0.00	2026-06-22 14:04:43.279961	\N
f2aca3ce-9427-49f5-be4f-bf0d85365af0	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-298	\N	PANEER PAKORA FULL	0.00	2600.00	999	10	t	2026-06-22 14:04:43.280828	\N	0.00	2026-06-22 14:04:43.280828	\N
b03c5da2-2835-4b55-a59f-9e0ffcb77878	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-299	\N	PANEER SPICY MASALA HALF	0.00	1300.00	999	10	t	2026-06-22 14:04:43.281479	\N	0.00	2026-06-22 14:04:43.281479	\N
8a4cd136-cbc9-4b9b-9baf-ae42803e9a53	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-300	\N	PANEER SPICY MASALA FULL	0.00	2600.00	999	10	t	2026-06-22 14:04:43.28219	\N	0.00	2026-06-22 14:04:43.28219	\N
b27587c8-9d34-400f-9181-7c845ef7e543	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-301	\N	PANEER WHITE KARAHI HALF	0.00	1400.00	999	10	t	2026-06-22 14:04:43.282877	\N	0.00	2026-06-22 14:04:43.282877	\N
719a0bc2-82ac-4a04-bb46-38d01fe4094b	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-302	\N	PANEER WHITE KARAHI FULL	0.00	2800.00	999	10	t	2026-06-22 14:04:43.283556	\N	0.00	2026-06-22 14:04:43.283556	\N
bccc8369-ee30-4ed3-ad05-217956212f73	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-303	\N	PANEER RED KARAHI HALF	0.00	1400.00	999	10	t	2026-06-22 14:04:43.284241	\N	0.00	2026-06-22 14:04:43.284241	\N
30f6710a-9785-4a47-b658-e149b2b27129	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-304	\N	PANEER RED KARAHI FULL	0.00	2800.00	999	10	t	2026-06-22 14:04:43.2849	\N	0.00	2026-06-22 14:04:43.2849	\N
bf1afff9-9820-492d-b5d9-d56d37205f9d	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-305	\N	VEGETABLE CUTLET	0.00	600.00	999	10	t	2026-06-22 14:04:43.285532	\N	0.00	2026-06-22 14:04:43.285532	\N
647308c3-e1fa-406c-9bfd-b619aecc045d	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-306	\N	DAAL MAKHNI	0.00	700.00	999	10	t	2026-06-22 14:04:43.28615	\N	0.00	2026-06-22 14:04:43.28615	\N
1c8bdad6-ad73-4bb1-ac6c-b6c0a2bff4d1	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-307	\N	DAAL MAKHNI HANDI HALF	0.00	800.00	999	10	t	2026-06-22 14:04:43.286819	\N	0.00	2026-06-22 14:04:43.286819	\N
fe61960a-68d6-47cb-b1ef-003760688880	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-308	\N	DAAL MAKHNI HANDI FULL	0.00	1600.00	999	10	t	2026-06-22 14:04:43.28821	\N	0.00	2026-06-22 14:04:43.28821	\N
dd3d6d2a-3bbc-44ab-bbea-1042b88f2292	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-309	\N	PANEER BROWN HALF	0.00	1400.00	999	10	t	2026-06-22 14:04:43.288975	\N	0.00	2026-06-22 14:04:43.288975	\N
96eb817f-bace-4098-ad6b-732c7a679d89	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-310	\N	PANEER BROWN FULL	0.00	2800.00	999	10	t	2026-06-22 14:04:43.289635	\N	0.00	2026-06-22 14:04:43.289635	\N
98104aa3-5edf-482c-96ee-3999c002c421	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-311	\N	PANEER BBQ HALF	0.00	1400.00	999	10	t	2026-06-22 14:04:43.290276	\N	0.00	2026-06-22 14:04:43.290276	\N
6926b269-d0c3-4b44-8b54-695e73b6da61	3b6e1888-6d06-419c-aab4-60e42d8261fa	867ef45e-26a6-439b-8d47-055d934742bd	SKU-312	\N	PANEER BBQ FULL	0.00	2800.00	999	10	t	2026-06-22 14:04:43.290925	\N	0.00	2026-06-22 14:04:43.290925	\N
56039de3-5389-4efb-a120-640e2a201f18	3b6e1888-6d06-419c-aab4-60e42d8261fa	bd5e67fe-72cf-4c3d-b493-98c60ba3e2c9	SKU-313	\N	FALOODA CHOCO	0.00	450.00	999	10	t	2026-06-22 14:04:43.291591	\N	0.00	2026-06-22 14:04:43.291591	\N
51fe80ec-e2f9-4416-904f-0f049575582e	3b6e1888-6d06-419c-aab4-60e42d8261fa	bd5e67fe-72cf-4c3d-b493-98c60ba3e2c9	SKU-314	\N	FALOODA STRAWBERRY	0.00	450.00	999	10	t	2026-06-22 14:04:43.292236	\N	0.00	2026-06-22 14:04:43.292236	\N
5e9d4a04-03b7-4fa7-8f9c-19b7f55418bd	3b6e1888-6d06-419c-aab4-60e42d8261fa	bd5e67fe-72cf-4c3d-b493-98c60ba3e2c9	SKU-315	\N	KULFA FALOODA	0.00	450.00	999	10	t	2026-06-22 14:04:43.292963	\N	0.00	2026-06-22 14:04:43.292963	\N
bc608660-35a1-4eea-a179-f6e0c076522e	3b6e1888-6d06-419c-aab4-60e42d8261fa	bd5e67fe-72cf-4c3d-b493-98c60ba3e2c9	SKU-316	\N	MEHFIL SPECIAL FALOODA	0.00	500.00	999	10	t	2026-06-22 14:04:43.293614	\N	0.00	2026-06-22 14:04:43.293614	\N
e4fb16e1-1f36-4d94-90ac-ca2948f7a919	3b6e1888-6d06-419c-aab4-60e42d8261fa	bd5e67fe-72cf-4c3d-b493-98c60ba3e2c9	SKU-317	\N	MEHFIL SPECIAL DRY FRUIT FALOODA	0.00	550.00	999	10	t	2026-06-22 14:04:43.294218	\N	0.00	2026-06-22 14:04:43.294218	\N
308dee6c-f110-49ee-b88b-3c1106290537	3b6e1888-6d06-419c-aab4-60e42d8261fa	c649c27b-5270-4eaf-84fb-044cd17793e9	SKU-318	\N	KISSES	0.00	399.00	999	10	t	2026-06-22 14:04:43.294823	\N	0.00	2026-06-22 14:04:43.294823	\N
39e46e4f-ab2f-4d73-be24-4001e17b704b	3b6e1888-6d06-419c-aab4-60e42d8261fa	c649c27b-5270-4eaf-84fb-044cd17793e9	SKU-319	\N	WHITE COLADA	0.00	400.00	999	10	t	2026-06-22 14:04:43.295427	\N	0.00	2026-06-22 14:04:43.295427	\N
6c59483e-fe65-459e-b90d-0281b93187e4	3b6e1888-6d06-419c-aab4-60e42d8261fa	c649c27b-5270-4eaf-84fb-044cd17793e9	SKU-320	\N	BLUE COLADA	0.00	400.00	999	10	t	2026-06-22 14:04:43.296032	\N	0.00	2026-06-22 14:04:43.296032	\N
2eceaa1c-2537-4392-a0e8-6d492b0f3727	3b6e1888-6d06-419c-aab4-60e42d8261fa	c649c27b-5270-4eaf-84fb-044cd17793e9	SKU-321	\N	MINT MARGRITA	0.00	400.00	999	10	t	2026-06-22 14:04:43.296631	\N	0.00	2026-06-22 14:04:43.296631	\N
7043cd9a-8cf6-4543-9b18-2353f7e3a2e6	3b6e1888-6d06-419c-aab4-60e42d8261fa	c649c27b-5270-4eaf-84fb-044cd17793e9	SKU-322	\N	ANGEL MIST	0.00	350.00	999	10	t	2026-06-22 14:04:43.297219	\N	0.00	2026-06-22 14:04:43.297219	\N
74176bf4-6898-4e04-b98f-817ee471a9ff	3b6e1888-6d06-419c-aab4-60e42d8261fa	c649c27b-5270-4eaf-84fb-044cd17793e9	SKU-323	\N	MINERAL WATER LARGE	0.00	160.00	999	10	t	2026-06-22 14:04:43.297814	\N	0.00	2026-06-22 14:04:43.297814	\N
0c974379-4d06-4e36-8f67-c9c6fe0de63a	3b6e1888-6d06-419c-aab4-60e42d8261fa	c649c27b-5270-4eaf-84fb-044cd17793e9	SKU-324	\N	MINERAL WATER SMALL	0.00	100.00	999	10	t	2026-06-22 14:04:43.298672	\N	0.00	2026-06-22 14:04:43.298672	\N
e4ae5641-911d-45c7-a9a4-b6615eb9b4d2	3b6e1888-6d06-419c-aab4-60e42d8261fa	c649c27b-5270-4eaf-84fb-044cd17793e9	SKU-325	\N	SOFT DRINK	0.00	190.00	999	10	t	2026-06-22 14:04:43.299391	\N	0.00	2026-06-22 14:04:43.299391	\N
569e94fc-8720-40da-9df5-7f0ac0a8bb35	3b6e1888-6d06-419c-aab4-60e42d8261fa	50811666-5308-43c1-8cea-b0c77b8e8e7c	SKU-326	\N	GREEN TEA	0.00	160.00	999	10	t	2026-06-22 14:04:43.300022	\N	0.00	2026-06-22 14:04:43.300022	\N
6ed5d19d-d5c6-4c74-8255-06168be4236e	3b6e1888-6d06-419c-aab4-60e42d8261fa	50811666-5308-43c1-8cea-b0c77b8e8e7c	SKU-327	\N	MEHFIL SPECIAL DRY FUIT TEA	0.00	250.00	999	10	t	2026-06-22 14:04:43.300593	\N	0.00	2026-06-22 14:04:43.300593	\N
1ecf809b-043f-4fac-b4b1-d17ebe035da5	3b6e1888-6d06-419c-aab4-60e42d8261fa	50811666-5308-43c1-8cea-b0c77b8e8e7c	SKU-328	\N	STRONG TEA	0.00	200.00	999	10	t	2026-06-22 14:04:43.301164	\N	0.00	2026-06-22 14:04:43.301164	\N
a688d622-5069-4281-97a9-bd72149b59f7	3b6e1888-6d06-419c-aab4-60e42d8261fa	c649c27b-5270-4eaf-84fb-044cd17793e9	SKU-329	\N	LATTE COFFEE	0.00	400.00	999	10	t	2026-06-22 14:04:43.301729	\N	0.00	2026-06-22 14:04:43.301729	\N
b89a7a8f-2e4b-4be4-9ee9-b4cf1971efcf	3b6e1888-6d06-419c-aab4-60e42d8261fa	c649c27b-5270-4eaf-84fb-044cd17793e9	SKU-330	\N	CAPPUCCINO	0.00	400.00	999	10	t	2026-06-22 14:04:43.302546	\N	0.00	2026-06-22 14:04:43.302546	\N
8704722c-40a5-4d10-a855-ca37fa84564d	3b6e1888-6d06-419c-aab4-60e42d8261fa	c649c27b-5270-4eaf-84fb-044cd17793e9	SKU-331	\N	CHOCLATE COLD COFFE	0.00	550.00	999	10	t	2026-06-22 14:04:43.303967	\N	0.00	2026-06-22 14:04:43.303967	\N
e7acdce4-cf74-46f3-881b-7276aa33357f	3b6e1888-6d06-419c-aab4-60e42d8261fa	c649c27b-5270-4eaf-84fb-044cd17793e9	SKU-332	\N	VANILLA COLD COFFE	0.00	550.00	999	10	t	2026-06-22 14:04:43.30521	\N	0.00	2026-06-22 14:04:43.30521	\N
0d7234c5-2b06-4324-97d1-c16b12917d8c	3b6e1888-6d06-419c-aab4-60e42d8261fa	c649c27b-5270-4eaf-84fb-044cd17793e9	SKU-333	\N	CAREMIL COLD COFFEE	0.00	550.00	999	10	t	2026-06-22 14:04:43.305949	\N	0.00	2026-06-22 14:04:43.305949	\N
e52c2b5d-f28e-4a4a-8786-2a9a93f2c5f4	3b6e1888-6d06-419c-aab4-60e42d8261fa	c8cd544f-670d-48dc-a749-cdd86fe1946f	SKU-334	\N	BANANA MILK SHAKE	0.00	400.00	999	10	t	2026-06-22 14:04:43.306768	\N	0.00	2026-06-22 14:04:43.306768	\N
09070326-d46e-41b3-919c-aaeac8909857	3b6e1888-6d06-419c-aab4-60e42d8261fa	c8cd544f-670d-48dc-a749-cdd86fe1946f	SKU-335	\N	MANGO MILK SHAKE	0.00	400.00	999	10	t	2026-06-22 14:04:43.307478	\N	0.00	2026-06-22 14:04:43.307478	\N
bdce83fb-052b-476b-a027-6bbae0a14fd2	3b6e1888-6d06-419c-aab4-60e42d8261fa	c8cd544f-670d-48dc-a749-cdd86fe1946f	SKU-336	\N	VANILLA MILK SHAKE	0.00	400.00	999	10	t	2026-06-22 14:04:43.308113	\N	0.00	2026-06-22 14:04:43.308113	\N
bac91f1c-19c4-4568-8e78-2fa6bc5fafff	3b6e1888-6d06-419c-aab4-60e42d8261fa	c8cd544f-670d-48dc-a749-cdd86fe1946f	SKU-337	\N	STRAWBERRY MILK SHAKE	0.00	400.00	999	10	t	2026-06-22 14:04:43.308811	\N	0.00	2026-06-22 14:04:43.308811	\N
f9f42335-56e0-42e7-8c2d-5d6b18f43604	3b6e1888-6d06-419c-aab4-60e42d8261fa	c8cd544f-670d-48dc-a749-cdd86fe1946f	SKU-338	\N	CHIKOO MILK SHAKE	0.00	400.00	999	10	t	2026-06-22 14:04:43.309521	\N	0.00	2026-06-22 14:04:43.309521	\N
5a7b911f-954e-48df-9578-50518451943f	3b6e1888-6d06-419c-aab4-60e42d8261fa	c8cd544f-670d-48dc-a749-cdd86fe1946f	SKU-339	\N	CHOCLATE MILK SHAKE	0.00	550.00	999	10	t	2026-06-22 14:04:43.310327	\N	0.00	2026-06-22 14:04:43.310327	\N
d63c566f-f55c-4dc1-92d8-415575878902	3b6e1888-6d06-419c-aab4-60e42d8261fa	c8cd544f-670d-48dc-a749-cdd86fe1946f	SKU-340	\N	OREO MILK SHAKE	0.00	550.00	999	10	t	2026-06-22 14:04:43.311224	\N	0.00	2026-06-22 14:04:43.311224	\N
17fe2807-c4e2-4985-be89-2e3fae809c8e	3b6e1888-6d06-419c-aab4-60e42d8261fa	c8cd544f-670d-48dc-a749-cdd86fe1946f	SKU-341	\N	CHOCO MILK SHAKE	0.00	550.00	999	10	t	2026-06-22 14:04:43.311892	\N	0.00	2026-06-22 14:04:43.311892	\N
3832ffcb-98fb-4a95-9a79-65f799e4a3fc	3b6e1888-6d06-419c-aab4-60e42d8261fa	c8cd544f-670d-48dc-a749-cdd86fe1946f	SKU-342	\N	BLUE BERRY SHAKE	0.00	550.00	999	10	t	2026-06-22 14:04:43.312552	\N	0.00	2026-06-22 14:04:43.312552	\N
0a9eb837-68ce-4f31-8581-e0c1c395409e	3b6e1888-6d06-419c-aab4-60e42d8261fa	c8cd544f-670d-48dc-a749-cdd86fe1946f	SKU-343	\N	CHOCO VANILLA MILK SHAKE	0.00	550.00	999	10	t	2026-06-22 14:04:43.313226	\N	0.00	2026-06-22 14:04:43.313226	\N
77b98e56-222b-4326-9bae-694c805a5dc1	3b6e1888-6d06-419c-aab4-60e42d8261fa	c8cd544f-670d-48dc-a749-cdd86fe1946f	SKU-344	\N	KITKAT MILK SHAKE	0.00	550.00	999	10	t	2026-06-22 14:04:43.313904	\N	0.00	2026-06-22 14:04:43.313904	\N
be525e07-4b81-4c9d-a410-e84aaf6e8e60	3b6e1888-6d06-419c-aab4-60e42d8261fa	c8cd544f-670d-48dc-a749-cdd86fe1946f	SKU-345	\N	MEHFIL SPECIAL SHAKE	0.00	650.00	999	10	t	2026-06-22 14:04:43.314645	\N	0.00	2026-06-22 14:04:43.314645	\N
643ca2ee-2c1a-4070-ac4d-ef9745759a82	3b6e1888-6d06-419c-aab4-60e42d8261fa	c8cd544f-670d-48dc-a749-cdd86fe1946f	SKU-346	\N	KING KULFA SHAKE	0.00	650.00	999	10	t	2026-06-22 14:04:43.315512	\N	0.00	2026-06-22 14:04:43.315512	\N
c4f7cb48-f8a8-42bc-b124-87c01c123d11	3b6e1888-6d06-419c-aab4-60e42d8261fa	05ead203-02a0-4214-a4d7-998bfd4b4a65	SKU-347	\N	ABC JUICE	0.00	500.00	999	10	t	2026-06-22 14:04:43.316174	\N	0.00	2026-06-22 14:04:43.316174	\N
d6e5bf96-ed73-4992-880d-a7873fa70157	3b6e1888-6d06-419c-aab4-60e42d8261fa	05ead203-02a0-4214-a4d7-998bfd4b4a65	SKU-348	\N	ORANGE JUICE	0.00	500.00	999	10	t	2026-06-22 14:04:43.316848	\N	0.00	2026-06-22 14:04:43.316848	\N
beb29ff3-cc9d-4e75-988e-b16588bde753	3b6e1888-6d06-419c-aab4-60e42d8261fa	1797f656-4a12-408d-acfb-ba0f9f57e88b	SKU-351	\N	ICE CREAM SINGLE SCOUPE	0.00	200.00	999	10	t	2026-06-22 14:04:43.31959	\N	0.00	2026-06-22 14:04:43.31959	\N
77da81eb-af04-4553-b78b-4087cf96bfff	3b6e1888-6d06-419c-aab4-60e42d8261fa	d4e81bcc-71fb-4536-bfa2-b895a285ffde	SKU-354	\N	LASSI SALTY	0.00	200.00	999	10	t	2026-06-22 14:04:43.322095	\N	0.00	2026-06-22 14:04:43.322095	\N
b313ce35-a7a0-4001-aa7c-bca1a6e4899e	3b6e1888-6d06-419c-aab4-60e42d8261fa	76dbfbcc-12b2-4402-bb96-ea94658e46a5	SKU-357	\N	SWEET DAHI PHULKI	0.00	300.00	999	10	t	2026-06-22 14:04:43.324303	\N	0.00	2026-06-22 14:04:43.324303	\N
960137ac-8855-49a8-9f45-f99bf56cfcc1	3b6e1888-6d06-419c-aab4-60e42d8261fa	76dbfbcc-12b2-4402-bb96-ea94658e46a5	SKU-360	\N	SWEET PANI PURI	0.00	300.00	997	10	t	2026-06-22 14:04:43.326458	\N	0.00	2026-06-22 14:04:43.326458	\N
c6406dae-d575-4bd6-b510-bad956ffbed0	3b6e1888-6d06-419c-aab4-60e42d8261fa	76dbfbcc-12b2-4402-bb96-ea94658e46a5	SKU-359	\N	MASALA PANI PURI	0.00	300.00	975	10	t	2026-06-22 14:04:43.325736	\N	0.00	2026-06-22 14:04:43.325736	\N
99fbad21-c02f-4c51-953c-907ee03e4fad	3b6e1888-6d06-419c-aab4-60e42d8261fa	05ead203-02a0-4214-a4d7-998bfd4b4a65	SKU-350	\N	PEACH JUICE	0.00	500.00	998	10	t	2026-06-22 14:04:43.318403	\N	0.00	2026-06-22 14:04:43.318403	\N
5b3afb3f-6c37-49f2-b03d-6d05cfb6ca9e	3b6e1888-6d06-419c-aab4-60e42d8261fa	76dbfbcc-12b2-4402-bb96-ea94658e46a5	SKU-356	\N	MIX CHANA CHAT	0.00	300.00	997	10	t	2026-06-22 14:04:43.323566	\N	0.00	2026-06-22 14:04:43.323566	\N
4865ea0e-b80e-43ab-bcba-89d8d8e3ea09	3b6e1888-6d06-419c-aab4-60e42d8261fa	76dbfbcc-12b2-4402-bb96-ea94658e46a5	SKU-358	\N	MACRONI MIX CHAT	0.00	300.00	978	10	t	2026-06-22 14:04:43.325037	\N	0.00	2026-06-22 14:04:43.325037	\N
9d5a7c39-b183-47aa-885a-5c09328c49dc	3b6e1888-6d06-419c-aab4-60e42d8261fa	d4e81bcc-71fb-4536-bfa2-b895a285ffde	SKU-355	\N	MANGO LASSI	0.00	250.00	982	10	t	2026-06-22 14:04:43.32284	\N	0.00	2026-06-22 14:04:43.32284	\N
311a310f-d1b8-49c2-a192-2165f96a1ad6	3b6e1888-6d06-419c-aab4-60e42d8261fa	d4e81bcc-71fb-4536-bfa2-b895a285ffde	SKU-353	\N	LASI SWEET	0.00	200.00	997	10	t	2026-06-22 14:04:43.321115	\N	0.00	2026-06-22 14:04:43.321115	\N
6211fc33-4652-4ed5-9914-dde4ade024e6	3b6e1888-6d06-419c-aab4-60e42d8261fa	05ead203-02a0-4214-a4d7-998bfd4b4a65	SKU-349	\N	APPLE JUICE	0.00	500.00	992	10	t	2026-06-22 14:04:43.317594	\N	0.00	2026-06-22 14:04:43.317594	\N
abab49f8-9500-45bf-921a-16d97ee61ad6	3b6e1888-6d06-419c-aab4-60e42d8261fa	1797f656-4a12-408d-acfb-ba0f9f57e88b	SKU-352	\N	ICE CREAM DOUBLE SCOUPE	0.00	400.00	975	10	t	2026-06-22 14:04:43.320349	\N	0.00	2026-06-22 14:04:43.320349	\N
\.


--
-- Data for Name: restaurant_tables; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.restaurant_tables (id, business_id, table_number, capacity, status, current_order_id, created_at) FROM stdin;
209e02cc-7674-4266-8413-04ae41d4c8ab	3b6e1888-6d06-419c-aab4-60e42d8261fa	Table 1	4	available	\N	2026-06-22 14:34:48.441312
\.


--
-- Data for Name: super_admins; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.super_admins (id, username, password_hash, full_name, email, is_active, created_at) FROM stdin;
252b2111-b176-41b8-9677-80529abf7404	superadmin	$2b$10$HX03nHzm3vT.5xghEVT4feGVtZHxBOwedHQxO0Xn359oJUJZrBTnG	Super Admin	\N	t	2026-06-22 22:02:09.105082
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, business_id, username, password_hash, full_name, role, is_active, last_login, created_at, permissions) FROM stdin;
b3dd108f-48f2-4945-9ef5-ca2df2203ca7	3b6e1888-6d06-419c-aab4-60e42d8261fa	admin	$2b$10$22UjTW/5O56gQgl/Dc0tX.Tq7k5jvd.L7xVR/nVjbU.ZFU0ZN3lPO	Store Owner	admin	t	2026-06-22 23:30:19.618427	2026-06-22 12:34:53.783183	[]
cfa8f87d-30ec-49a7-a5b3-295cdf7b24e5	91889946-38b8-4487-9974-f3d3e6011acf	cashier1	$2b$10$CdgfgRVIDuxMWnR3uHKyj.M14J1wW1qtNNd2mRX1PBt8GoF1sc28S	Cashier One	cashier	t	2026-06-22 17:08:24.600135	2026-06-22 17:06:28.725684	[]
67c88a83-cf51-495b-8930-9ce3630a2355	a5defc17-8b29-487b-b998-13452fd546db	manager1	$2b$10$FVU0frxv98dXE3jw/MBDK.RdmLEptFdoF.L2/XIP.SsCccqhzW4VG	Manager One	manager	t	2026-06-22 17:16:16.569822	2026-06-22 17:06:54.650963	[]
\.


--
-- Name: branches branches_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.branches
    ADD CONSTRAINT branches_pkey PRIMARY KEY (id);


--
-- Name: businesses businesses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.businesses
    ADD CONSTRAINT businesses_pkey PRIMARY KEY (id);


--
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (id);


--
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (id);


--
-- Name: kitchen_orders kitchen_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.kitchen_orders
    ADD CONSTRAINT kitchen_orders_pkey PRIMARY KEY (id);


--
-- Name: licenses licenses_license_key_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.licenses
    ADD CONSTRAINT licenses_license_key_key UNIQUE (license_key);


--
-- Name: licenses licenses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.licenses
    ADD CONSTRAINT licenses_pkey PRIMARY KEY (id);


--
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (id);


--
-- Name: orders orders_order_number_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_order_number_key UNIQUE (order_number);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- Name: parked_orders parked_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.parked_orders
    ADD CONSTRAINT parked_orders_pkey PRIMARY KEY (id);


--
-- Name: payments payments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_pkey PRIMARY KEY (id);


--
-- Name: products products_business_id_sku_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_business_id_sku_key UNIQUE (business_id, sku);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: restaurant_tables restaurant_tables_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_tables
    ADD CONSTRAINT restaurant_tables_pkey PRIMARY KEY (id);


--
-- Name: super_admins super_admins_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.super_admins
    ADD CONSTRAINT super_admins_pkey PRIMARY KEY (id);


--
-- Name: super_admins super_admins_username_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.super_admins
    ADD CONSTRAINT super_admins_username_key UNIQUE (username);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: users users_username_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_username_key UNIQUE (username);


--
-- Name: branches branches_business_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.branches
    ADD CONSTRAINT branches_business_id_fkey FOREIGN KEY (business_id) REFERENCES public.businesses(id);


--
-- Name: categories categories_business_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_business_id_fkey FOREIGN KEY (business_id) REFERENCES public.businesses(id);


--
-- Name: customers customers_business_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_business_id_fkey FOREIGN KEY (business_id) REFERENCES public.businesses(id);


--
-- Name: kitchen_orders kitchen_orders_business_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.kitchen_orders
    ADD CONSTRAINT kitchen_orders_business_id_fkey FOREIGN KEY (business_id) REFERENCES public.businesses(id);


--
-- Name: kitchen_orders kitchen_orders_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.kitchen_orders
    ADD CONSTRAINT kitchen_orders_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id);


--
-- Name: kitchen_orders kitchen_orders_waiter_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.kitchen_orders
    ADD CONSTRAINT kitchen_orders_waiter_id_fkey FOREIGN KEY (waiter_id) REFERENCES public.users(id);


--
-- Name: licenses licenses_business_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.licenses
    ADD CONSTRAINT licenses_business_id_fkey FOREIGN KEY (business_id) REFERENCES public.businesses(id);


--
-- Name: order_items order_items_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: order_items order_items_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id);


--
-- Name: orders orders_business_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_business_id_fkey FOREIGN KEY (business_id) REFERENCES public.businesses(id);


--
-- Name: orders orders_cashier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_cashier_id_fkey FOREIGN KEY (cashier_id) REFERENCES public.users(id);


--
-- Name: orders orders_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.customers(id);


--
-- Name: parked_orders parked_orders_business_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.parked_orders
    ADD CONSTRAINT parked_orders_business_id_fkey FOREIGN KEY (business_id) REFERENCES public.businesses(id);


--
-- Name: parked_orders parked_orders_cashier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.parked_orders
    ADD CONSTRAINT parked_orders_cashier_id_fkey FOREIGN KEY (cashier_id) REFERENCES public.users(id);


--
-- Name: payments payments_business_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_business_id_fkey FOREIGN KEY (business_id) REFERENCES public.businesses(id);


--
-- Name: payments payments_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payments
    ADD CONSTRAINT payments_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: products products_business_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_business_id_fkey FOREIGN KEY (business_id) REFERENCES public.businesses(id);


--
-- Name: products products_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(id);


--
-- Name: restaurant_tables restaurant_tables_business_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.restaurant_tables
    ADD CONSTRAINT restaurant_tables_business_id_fkey FOREIGN KEY (business_id) REFERENCES public.businesses(id);


--
-- Name: users users_business_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_business_id_fkey FOREIGN KEY (business_id) REFERENCES public.businesses(id);


--
-- PostgreSQL database dump complete
--

\unrestrict 1DY3b3ejQ3aoE3EB1nyvRqfCVRRbSdazrlFhSVSOkSmuCyjzIdM0ZLzRnZwi9f4

