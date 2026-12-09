-- ============================================
-- SOURCE OLTP Database - Boutique Chain
-- Chaîne de boutiques en Afrique de l'Ouest
-- ============================================

-- ──────────────────────────────────────────
-- SCHEMA & TABLES
-- ──────────────────────────────────────────

CREATE TABLE products (
    product_id      VARCHAR(20) PRIMARY KEY,
    product_name    VARCHAR(150) NOT NULL,
    category        VARCHAR(50) NOT NULL,
    subcategory     VARCHAR(50),
    brand           VARCHAR(80),
    unit_price      NUMERIC(12,2) NOT NULL,
    unit_cost       NUMERIC(12,2),
    created_at      TIMESTAMP DEFAULT NOW(),
    updated_at      TIMESTAMP DEFAULT NOW()
);

CREATE TABLE stores (
    store_id        VARCHAR(10) PRIMARY KEY,
    store_name      VARCHAR(100) NOT NULL,
    city            VARCHAR(50) NOT NULL,
    country         VARCHAR(50) NOT NULL,
    region          VARCHAR(50),
    store_type      VARCHAR(30) DEFAULT 'standard',
    opened_date     DATE,
    created_at      TIMESTAMP DEFAULT NOW()
);

CREATE TABLE customers (
    customer_id     VARCHAR(20) PRIMARY KEY,
    first_name      VARCHAR(50) NOT NULL,
    last_name       VARCHAR(50) NOT NULL,
    email           VARCHAR(100),
    city            VARCHAR(50),
    country         VARCHAR(50),
    gender          VARCHAR(10),
    birth_date      DATE,
    registration_date DATE DEFAULT CURRENT_DATE,
    created_at      TIMESTAMP DEFAULT NOW()
);

CREATE TABLE sales (
    sale_id         VARCHAR(20) PRIMARY KEY,
    sale_date       DATE NOT NULL,
    product_id      VARCHAR(20) REFERENCES products(product_id),
    store_id        VARCHAR(10) REFERENCES stores(store_id),
    customer_id     VARCHAR(20) REFERENCES customers(customer_id),
    quantity        INT NOT NULL CHECK (quantity > 0),
    unit_price      NUMERIC(12,2) NOT NULL,
    discount_pct    NUMERIC(5,2) DEFAULT 0,
    payment_method  VARCHAR(30) NOT NULL,
    created_at      TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_sales_date ON sales(sale_date);
CREATE INDEX idx_sales_product ON sales(product_id);
CREATE INDEX idx_sales_store ON sales(store_id);

-- ──────────────────────────────────────────
-- SEED DATA: PRODUCTS (40 produits)
-- ──────────────────────────────────────────

INSERT INTO products (product_id, product_name, category, subcategory, brand, unit_price, unit_cost) VALUES
-- Alimentaire
('PRD001', 'Riz brisé 25kg',          'Alimentaire', 'Céréales',     'Uncle Sam',      14500, 11000),
('PRD002', 'Riz brisé 5kg',           'Alimentaire', 'Céréales',     'Uncle Sam',      3500,  2600),
('PRD003', 'Huile Dinor 20L',         'Alimentaire', 'Huiles',       'Dinor',          22000, 17500),
('PRD004', 'Huile Dinor 5L',          'Alimentaire', 'Huiles',       'Dinor',          6500,  5000),
('PRD005', 'Sucre en poudre 50kg',    'Alimentaire', 'Sucres',       'CSS',            28000, 22000),
('PRD006', 'Sucre en morceaux 5kg',   'Alimentaire', 'Sucres',       'Saint-Louis',    4200,  3200),
('PRD007', 'Lait Nido 900g',          'Alimentaire', 'Produits laitiers', 'Nestlé',    5800,  4200),
('PRD008', 'Lait Nido 400g',          'Alimentaire', 'Produits laitiers', 'Nestlé',    3200,  2300),
('PRD009', 'Thé Lipton 100 sachets',  'Alimentaire', 'Boissons',     'Lipton',         2500,  1800),
('PRD010', 'Café Touba 500g',         'Alimentaire', 'Boissons',     'Touba',          2000,  1200),
('PRD011', 'Pâtes Tria 500g',         'Alimentaire', 'Céréales',     'Tria',           800,   550),
('PRD012', 'Tomate concentrée 800g',  'Alimentaire', 'Conserves',    'Gino',           1500,  1050),
('PRD013', 'Bouillon Maggi x100',     'Alimentaire', 'Condiments',   'Maggi',          3000,  2200),
('PRD014', 'Sel iodé 1kg',            'Alimentaire', 'Condiments',   'La Baleine',     500,   300),
('PRD015', 'Farine de blé 50kg',      'Alimentaire', 'Céréales',     'GMD',            22000, 17000),
-- Boissons
('PRD016', 'Eau Kirène pack 6x1.5L',  'Boissons',   'Eau',          'Kirène',         2400,  1700),
('PRD017', 'Coca-Cola 1.5L',          'Boissons',   'Sodas',        'Coca-Cola',       1200,  850),
('PRD018', 'Fanta Orange 1.5L',       'Boissons',   'Sodas',        'Coca-Cola',       1200,  850),
('PRD019', 'Bissap concentré 1L',     'Boissons',   'Jus locaux',   'Zena',           1500,  900),
('PRD020', 'Jus de gingembre 1L',     'Boissons',   'Jus locaux',   'Zena',           1500,  900),
-- Hygiène
('PRD021', 'Savon OMO 5kg',           'Hygiène',    'Lessive',      'OMO',            5500,  3800),
('PRD022', 'Javel Lacroix 2L',        'Hygiène',    'Nettoyants',   'Lacroix',        1800,  1200),
('PRD023', 'Savon de Marseille 400g',  'Hygiène',   'Savons',       'Le Chat',        800,   500),
('PRD024', 'Dentifrice Signal 100ml',  'Hygiène',   'Soins',        'Signal',         1200,  750),
('PRD025', 'Couches Pampers x30',     'Hygiène',    'Bébé',         'Pampers',        8500,  6000),
-- Électronique
('PRD026', 'Lampe solaire LED',        'Électronique', 'Éclairage',  'Greenlight',    7500,  4500),
('PRD027', 'Chargeur solaire USB',     'Électronique', 'Énergie',    'Greenlight',    12000, 7000),
('PRD028', 'Radio FM à manivelle',     'Électronique', 'Audio',      'Kaito',         8000,  4800),
('PRD029', 'Ventilateur solaire 12V',  'Électronique', 'Confort',    'SolarVent',     25000, 15000),
('PRD030', 'Multiprise 4 prises',      'Électronique', 'Accessoires','Legrand',       3500,  2000),
-- Télécom
('PRD031', 'Carte Orange 5000 XOF',   'Télécom',    'Recharges',    'Orange',        5000,  4500),
('PRD032', 'Carte Orange 10000 XOF',  'Télécom',    'Recharges',    'Orange',        10000, 9000),
('PRD033', 'Carte Free 5000 XOF',     'Télécom',    'Recharges',    'Free',          5000,  4500),
('PRD034', 'Forfait Internet 5Go',    'Télécom',    'Data',         'Orange',        5000,  3800),
-- Matériaux
('PRD035', 'Ciment CIM 50kg',         'Matériaux',  'Construction', 'SOCOCIM',       4800,  3800),
('PRD036', 'Fer à béton 10mm (barre)','Matériaux',  'Construction', 'SOSEFIM',       4500,  3500),
('PRD037', 'Peinture murale 20L',     'Matériaux',  'Peinture',     'Seigneurie',    35000, 25000),
-- Divers
('PRD038', 'Gaz butane 6kg',          'Énergie',    'Gaz',          'Total',         3450,  3000),
('PRD039', 'Gaz butane 12.5kg',       'Énergie',    'Gaz',          'Total',         6600,  5800),
('PRD040', 'Charbon de bois 50kg',    'Énergie',    'Combustible',  'Local',         5000,  3000);


-- ──────────────────────────────────────────
-- SEED DATA: STORES (12 magasins)
-- ──────────────────────────────────────────

INSERT INTO stores (store_id, store_name, city, country, region, store_type, opened_date) VALUES
-- Sénégal
('STR001', 'Boutique Médina',       'Dakar',       'Sénégal',  'Dakar',           'standard',  '2020-03-15'),
('STR002', 'Boutique Parcelles',    'Dakar',       'Sénégal',  'Dakar',           'standard',  '2020-06-01'),
('STR003', 'Super Touba',           'Touba',       'Sénégal',  'Diourbel',        'grande surface', '2021-01-10'),
('STR004', 'Boutique Ziguinchor',   'Ziguinchor',  'Sénégal',  'Ziguinchor',      'standard',  '2021-09-20'),
('STR005', 'Boutique Saint-Louis',  'Saint-Louis', 'Sénégal',  'Saint-Louis',     'standard',  '2022-02-14'),
('STR006', 'Boutique Thiès Centre', 'Thiès',       'Sénégal',  'Thiès',           'standard',  '2022-07-01'),
-- Guinée
('STR007', 'Boutique Madina',       'Conakry',     'Guinée',   'Conakry',         'standard',  '2021-04-01'),
('STR008', 'Boutique Kipé',         'Conakry',     'Guinée',   'Conakry',         'standard',  '2022-01-15'),
('STR009', 'Boutique Labé Centre',  'Labé',        'Guinée',   'Moyenne Guinée',  'standard',  '2023-03-01'),
('STR010', 'Boutique Kankan',       'Kankan',      'Guinée',   'Haute Guinée',    'standard',  '2023-06-15'),
-- Djibouti
('STR011', 'Boutique Djibouti PK',  'Djibouti',    'Djibouti', 'Djibouti-Ville',  'standard',  '2024-01-10'),
('STR012', 'Boutique Ali Sabieh',   'Ali Sabieh',  'Djibouti', 'Ali Sabieh',      'standard',  '2024-06-01');


-- ──────────────────────────────────────────
-- SEED DATA: CUSTOMERS (200 clients, generated)
-- ──────────────────────────────────────────

-- West African first & last names
DO $$
DECLARE
    first_names TEXT[] := ARRAY[
        'Mamadou','Fatou','Ibrahima','Aissatou','Ousmane','Mariama','Abdoulaye','Aminata',
        'Moussa','Fatoumata','Alpha','Kadiatou','Boubacar','Djénéba','Seydou','Nana',
        'Cheikh','Binta','Tidiane','Hawa','Saliou','Oumou','Lamine','Coumba',
        'Aliou','Mariam','Daouda','Safiatou','Modou','Adama','Pape','Khady',
        'Babacar','Mame','Thierno','Djeneba','Alassane','Rokia','Demba','Awa'
    ];
    last_names TEXT[] := ARRAY[
        'Diallo','Ba','Sow','Diop','Ndiaye','Fall','Sy','Camara',
        'Barry','Bah','Keita','Cissé','Traoré','Touré','Koné','Faye',
        'Diouf','Mbaye','Kane','Guèye','Sarr','Thiam','Sané','Baldé',
        'Coulibaly','Niang','Diakité','Dramé','Sidibé','Kouyaté'
    ];
    cities TEXT[] := ARRAY[
        'Dakar','Dakar','Dakar','Touba','Thiès','Saint-Louis','Ziguinchor',
        'Conakry','Conakry','Labé','Kankan','Djibouti','Djibouti','Ali Sabieh'
    ];
    countries TEXT[] := ARRAY[
        'Sénégal','Sénégal','Sénégal','Sénégal','Sénégal','Sénégal','Sénégal',
        'Guinée','Guinée','Guinée','Guinée','Djibouti','Djibouti','Djibouti'
    ];
    genders TEXT[] := ARRAY['M','F'];
    i INT;
    fn TEXT;
    ln TEXT;
    ci INT;
    g TEXT;
BEGIN
    FOR i IN 1..200 LOOP
        fn := first_names[1 + floor(random() * array_length(first_names, 1))::int];
        ln := last_names[1 + floor(random() * array_length(last_names, 1))::int];
        ci := 1 + floor(random() * array_length(cities, 1))::int;
        g  := genders[1 + floor(random() * 2)::int];

        INSERT INTO customers (customer_id, first_name, last_name, email, city, country, gender, birth_date, registration_date)
        VALUES (
            'CUS' || lpad(i::text, 4, '0'),
            fn,
            ln,
            lower(fn) || '.' || lower(ln) || i || '@email.com',
            cities[ci],
            countries[ci],
            g,
            '1970-01-01'::date + (random() * 15000)::int,  -- born between 1970-2011
            '2020-01-01'::date + (random() * 1800)::int     -- registered 2020-2024
        );
    END LOOP;
END $$;


-- ──────────────────────────────────────────
-- SEED DATA: SALES (~15000 transactions, 2022-2024)
-- ──────────────────────────────────────────

DO $$
DECLARE
    product_ids TEXT[] := ARRAY[
        'PRD001','PRD002','PRD003','PRD004','PRD005','PRD006','PRD007','PRD008',
        'PRD009','PRD010','PRD011','PRD012','PRD013','PRD014','PRD015','PRD016',
        'PRD017','PRD018','PRD019','PRD020','PRD021','PRD022','PRD023','PRD024',
        'PRD025','PRD026','PRD027','PRD028','PRD029','PRD030','PRD031','PRD032',
        'PRD033','PRD034','PRD035','PRD036','PRD037','PRD038','PRD039','PRD040'
    ];
    store_ids TEXT[] := ARRAY[
        'STR001','STR002','STR003','STR004','STR005','STR006',
        'STR007','STR008','STR009','STR010','STR011','STR012'
    ];
    payment_methods TEXT[] := ARRAY['Espèces','Espèces','Espèces','Orange Money','Orange Money','Wave','Free Money','Carte bancaire'];
    i INT;
    p_id TEXT;
    s_id TEXT;
    c_id TEXT;
    s_date DATE;
    qty INT;
    disc NUMERIC;
    p_price NUMERIC;
    pay TEXT;
BEGIN
    FOR i IN 1..15000 LOOP
        p_id  := product_ids[1 + floor(random() * array_length(product_ids, 1))::int];
        s_id  := store_ids[1 + floor(random() * array_length(store_ids, 1))::int];
        c_id  := 'CUS' || lpad((1 + floor(random() * 200))::text, 4, '0');
        s_date := '2022-01-01'::date + (random() * 1095)::int;  -- 2022-2024 (3 years)
        qty   := 1 + floor(random() * 10)::int;
        disc  := CASE WHEN random() < 0.15 THEN round((random() * 15)::numeric, 2) ELSE 0 END;
        pay   := payment_methods[1 + floor(random() * array_length(payment_methods, 1))::int];

        SELECT unit_price INTO p_price FROM products WHERE product_id = p_id;

        INSERT INTO sales (sale_id, sale_date, product_id, store_id, customer_id, quantity, unit_price, discount_pct, payment_method)
        VALUES (
            'SAL' || lpad(i::text, 6, '0'),
            s_date,
            p_id,
            s_id,
            c_id,
            qty,
            p_price,
            disc,
            pay
        );
    END LOOP;
END $$;

-- ──────────────────────────────────────────
-- Verify counts
-- ──────────────────────────────────────────
DO $$
BEGIN
    RAISE NOTICE '=== SOURCE DB SEED COMPLETE ===';
    RAISE NOTICE 'Products: %', (SELECT count(*) FROM products);
    RAISE NOTICE 'Stores: %', (SELECT count(*) FROM stores);
    RAISE NOTICE 'Customers: %', (SELECT count(*) FROM customers);
    RAISE NOTICE 'Sales: %', (SELECT count(*) FROM sales);
END $$;
