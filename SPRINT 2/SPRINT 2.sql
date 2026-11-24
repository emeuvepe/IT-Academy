-- Creamos la base de datos
DROP DATABASE IF EXISTS transactions;
CREATE DATABASE IF NOT EXISTS transactions;
USE transactions;


-- Creamos la tabla company
CREATE TABLE IF NOT EXISTS company (
    id VARCHAR(15) PRIMARY KEY,
    company_name VARCHAR(255),
    phone VARCHAR(15),
    email VARCHAR(100),
    country VARCHAR(100),
    website VARCHAR(255)
);

-- Creamos la tabla transaction
    CREATE TABLE IF NOT EXISTS transaction (
        id VARCHAR(255) PRIMARY KEY,
        credit_card_id VARCHAR(15) REFERENCES credit_card(id),
        company_id VARCHAR(20), 
        user_id INT REFERENCES user(id),
        lat FLOAT,
        longitude FLOAT,
        timestamp TIMESTAMP,
        amount DECIMAL(10, 2),
        declined BOOLEAN,
        FOREIGN KEY (company_id) REFERENCES company(id) 
    );
    
    USE transactions;
    
    
    
-- AQUÍ EJECUTAMOS EL ARCHIVO SQL N1.EX.1_dades_introduir --

-- EXERCICI 2
-- Llistat dels països que estan generant vendes.
SELECT DISTINCT
    c.country
FROM
    company c
        INNER JOIN
    transaction t ON c.id = t.company_id
WHERE
    t.declined = 0;


    

-- Des de quants països es generen les vendes.
SELECT 
    COUNT(DISTINCT c.country) AS paises_con_ventas
FROM
    company c
        INNER JOIN
    transaction t ON c.id = t.company_id
WHERE
    t.declined = 0;
    
    
-- Identifica la companyia amb la mitjana més gran de vendes.
SELECT 
    c.company_name, ROUND(AVG(t.amount), 2) AS media_de_ventas
FROM
    company c
        INNER JOIN
    transaction t ON c.id = t.company_id
WHERE
    t.declined = 0
GROUP BY c.company_name
ORDER BY media_de_ventas DESC
LIMIT 1;

-- EXERCICI 3
-- Mostra totes les transaccions realitzades per empreses d'Alemanya.
SELECT 
    *
FROM
    transaction t
WHERE
    EXISTS( SELECT 
            id
        FROM
            company C
        WHERE
            c.id = t.company_id
                AND country = 'Germany');
            

-- Llista les empreses que han realitzat transaccions per un amount superior a la mitjana de totes les transaccions.
SELECT 
    c.company_name
FROM
    company c
WHERE
    EXISTS( SELECT 
            t.company_id
        FROM
            transaction t
        WHERE
            t.company_id = c.id
                AND t.amount > (SELECT 
                    AVG(amount)
                FROM
                    transaction));



-- Eliminaran del sistema les empreses que no tenen transaccions registrades, entrega el llistat d'aquestes empreses.
SELECT 
    c.id, c.company_name
FROM
    company c
WHERE
     NOT EXISTS (SELECT 
            t.company_id
        FROM
            transaction t
		WHERE
        c.id = t.company_id
       );
       
-- EXERCICI 4
/*La teva tasca és dissenyar i crear una taula anomenada "credit_card" que emmagatzemi detalls crucials 
sobre les targetes de crèdit. La nova taula ha de ser capaç d'identificar de manera única cada targeta i establir una relació adequada 
amb les altres dues taules ("transaction" i "company"). Després de crear la taula serà necessari que ingressis la informació del document denominat "dades_introduir_credit". 
Recorda mostrar el diagrama i realitzar una breu descripció d'aquest. */


  CREATE TABLE IF NOT EXISTS credit_card (
        id VARCHAR(255) PRIMARY KEY,
        iban VARCHAR(40),
        cvv VARCHAR (3),
        pan VARCHAR(20), 
        pin VARCHAR(20),
        expiring_date VARCHAR(10));

-- INTRODUCIMOS DATOS DE CREDIT_CARD: N1_EX4_datos_introducir_credit

-- LA FECHA VIENE COMO TEXTO, POR ESO LA COLUMNA LA HE CREADO COMO VARCHAR
-- SE CONVIERTE EN STR_TO_DATE Y DESPUÉS SE CAMBIA EL TIPO A DATE
-- EL WHERE ID > '' INCLUYE TODAS LAS FILAS PORQUE LA PK NUNCA ESTÁ VACÍA
-- SE USA PARA CUMPLIR EL MODO SEGURO SIN DESACTIVARLO CON EL SET SQL_UPDATES = 0
UPDATE credit_card
SET expiring_date = STR_TO_DATE(expiring_date, '%m/%d/%y')
WHERE id > '';

ALTER TABLE credit_card
MODIFY expiring_date DATE;   

ALTER TABLE transaction
ADD CONSTRAINT fk_transaction_credit_card
FOREIGN KEY (credit_card_id) REFERENCES credit_card(id);




-- EXERCICI 5
/* El departament de Recursos Humans ha identificat un error en el número de compte associat a la targeta de crèdit amb ID CcU-2938. 
La informació que ha de mostrar-se per a aquest registre és: TR323456312213576817699999. Recorda mostrar que el canvi es va realitzar.*/
SELECT 
    *
FROM
    credit_card
WHERE
    id = 'CcU-2938';

UPDATE credit_card 
SET 
    iban = 'TR323456312213576817699999'
WHERE
    id = 'CcU-2938';

SELECT 
    *
FROM
    credit_card
WHERE
    id = 'CcU-2938';



-- EXERCICI 6
INSERT INTO credit_card (id, iban, pan, pin, cvv, expiring_date) VALUES ('CcU-9999', 'TR000000000000000000000000', '1234123412341234', '0000', '213', '2022-10-30');
INSERT INTO company (id, company_name, phone, email, country, website) VALUES (        'b-9999', 'Non Institute', '06 22 22 22 22', 'hola@hola.com', 'United Kingdom', 'https://google.com');
INSERT INTO transaction (id, credit_card_id, company_id, user_id, lat, longitude, timestamp, amount, declined) VALUES ('108B1D1D-5B23-A76C-55EF-C568E49A99DD', 'CcU-9999', 'b-9999', '9999', '829.999', '-117.999', '2026-11-19 12:02:17', '111.11', '0');

SELECT 
    *
FROM
    transaction
WHERE
    company_id = 'b-9999';
    
SELECT 
    *
FROM
    credit_card
WHERE
    id = 'CcU-9999';


-- Exercici 7
-- Des de recursos humans et sol·liciten eliminar la columna "pan" de la taula credit_card. Recorda mostrar el canvi realitzat.
DESCRIBE credit_card;

ALTER TABLE credit_card
DROP COLUMN pan;

DESCRIBE credit_card;

    

-- EXERCICI 8
-- Creamos la base de datos
    DROP DATABASE IF EXISTS transactions_estrella;
    CREATE DATABASE IF NOT EXISTS transactions_estrella;
    USE transactions_estrella;
    
-- Creamos la tabla users   --------------------- CREAMOS TABLA USERS, YA QUE AMERICAN Y EUROPEAN, SON LOS MISMOS DATOS Y PARA LUEGO VINCULAR FK, SOLO SE PERMITE UNA TABLA
    CREATE TABLE IF NOT EXISTS users (
        id INT PRIMARY KEY,
        name VARCHAR(50),
        surname VARCHAR(50),
        phone VARCHAR(100),
        email VARCHAR(100),
        birth_date VARCHAR(30),
        country VARCHAR(100),
        city VARCHAR(50),
        postal_code VARCHAR(20),
        address VARCHAR(100),
        signup_date DATE,
        user_segment VARCHAR(50),
        income_band VARCHAR(50),
        region VARCHAR(10)
    );
    
-- Creamos la tabla companies
    CREATE TABLE IF NOT EXISTS companies (
        company_id VARCHAR(20) PRIMARY KEY,
        company_name VARCHAR(50),
        phone VARCHAR(100),
        email VARCHAR(100),
        country VARCHAR(100),
        website VARCHAR(500),
        merchant_category VARCHAR(20),
        merchant_price_position VARCHAR(50)
        );
        

-- Creamos la tabla credit_cards
    CREATE TABLE IF NOT EXISTS credit_cards (
        id VARCHAR(50) PRIMARY KEY,
        user_id INT,
        iban VARCHAR(100),
        pan VARCHAR(100),
        pin VARCHAR(4),
        cvv VARCHAR(3),
        track1 VARCHAR(100),
        track2 VARCHAR(100),
        expiring_date VARCHAR(10),
        card_type VARCHAR(20),
        card_renewal_flag int
        );

-- Creamos la tabla transacitons
    CREATE TABLE IF NOT EXISTS transactions (
        id VARCHAR(200) PRIMARY KEY,
        card_id VARCHAR(50),
        business_id VARCHAR(20),
        timestamp timestamp,
        amount DECIMAL(10,2),
        declined int,
        products_ids VARCHAR(100),
        user_id INT,
        lat FLOAT,
        longitude FLOAT,
        discount_amount float,
        tax_amount float,
        shipping_amount float,
        channel VARCHAR(15),
        campaign_id VARCHAR(20),
        device_type VARCHAR(20),
        is_international INT,
        decline_reason VARCHAR(100),
        distance_km FLOAT
        );
        
	

LOAD DATA
INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/american_users.csv'
INTO TABLE users
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
IGNORE 1 ROWS
(id, name, surname, phone, email, birth_date, country, city, postal_code, address, signup_date, user_segment, income_band)
SET region = 'America';



LOAD DATA
INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/european_users.csv'
INTO TABLE users
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
IGNORE 1 ROWS
(id, name, surname, phone, email, birth_date, country, city, postal_code, address, signup_date, user_segment, income_band)
SET region = 'Europa';

LOAD DATA
INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/transactions.csv'
INTO TABLE transactions
FIELDS TERMINATED BY ';'
ENCLOSED BY '"'
IGNORE 1 ROWS;

LOAD DATA
INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/companies.csv'
INTO TABLE companies
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
IGNORE 1 ROWS;


LOAD DATA
INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/credit_cards.csv'
INTO TABLE credit_cards
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
IGNORE 1 ROWS;


-- birth_date viene como texto ; WHERE sobre la PK para cumplir el modo seguro sin desactivarlo
UPDATE users
SET birth_date = STR_TO_DATE(birth_date, '%b %d, %Y')
WHERE id > 0;

-- expiring_date viene como texto (MM/DD/YY)
UPDATE credit_cards
SET expiring_date = STR_TO_DATE(expiring_date, '%m/%d/%y')
WHERE id > '';

ALTER TABLE users MODIFY birth_date DATE;


ALTER TABLE credit_cards MODIFY expiring_date DATE;


-- AÑADIMOS LAS FK a las tablas
ALTER TABLE transactions
ADD CONSTRAINT fk_transactions_cc
FOREIGN KEY (card_id) REFERENCES credit_cards(id);

ALTER TABLE transactions
ADD CONSTRAINT fk_users_transact
FOREIGN KEY (user_id) REFERENCES users(id);

ALTER TABLE transactions
ADD CONSTRAINT fk_transactions_comp
FOREIGN KEY (business_id) REFERENCES companies(company_id);



-- EJERCICIO 9
-- Realitza una subconsulta que mostri tots els usuaris amb més de 80 transaccions utilitzant almenys 2 taules.
SELECT 
    u.*
FROM
    users u
WHERE
    EXISTS (SELECT
            t.user_id
        FROM
            transactions t
		WHERE u.id = t.user_id
        GROUP BY user_id
        HAVING COUNT(id) > 80);
        

-- EJERCICIO 10
-- Mostra la mitjana d'amount per IBAN de les targetes de crèdit a la companyia Donec Ltd, utilitza almenys 2 taules.
SELECT 
    ROUND(AVG(t.amount), 2) AS media_amount, cc.iban
FROM
    transactions t
        INNER JOIN
    credit_cards cc ON t.card_id = cc.id
        INNER JOIN
    companies c ON c.company_id = t.business_id
WHERE
    c.company_name = 'Donec Ltd'
GROUP BY cc.iban;



-- NIVELL 2 --
-- EXERCICI 1
-- Identifica els cinc dies que es va generar la quantitat més gran d'ingressos a l'empresa per vendes. Mostra la data de cada transacció juntament amb el total de les vendes.

SELECT 
    SUM(amount) AS cantidad_ingresos, DATE(timestamp) AS fecha
FROM
    transactions
WHERE
    declined = 0
GROUP BY DATE(timestamp)
ORDER BY SUM(amount) DESC
LIMIT 5;


-- EXERCICI 2
/* Presenta el nom, telèfon, país, data i amount, d'aquelles empreses que van realitzar 
transaccions amb un valor comprès entre 350 i 400 euros i en alguna d'aquestes dates: 29 d'abril del 
2015, 20 de juliol del 2018 i 13 de març del 2024. Ordena els resultats de major a menor quantitat. */
SELECT 
    c.company_name,
    c.phone,
    c.country,
    DATE(t.timestamp) AS fecha,
    t.amount
FROM
    companies c
        INNER JOIN
    transactions t ON c.company_id = t.business_id
WHERE
    t.amount BETWEEN 350 AND 400
        AND DATE(t.timestamp) IN ('2015-04-29' , '2018-07-20', '2024-03-13')
ORDER BY t.amount DESC;



-- EXERCICI 3
/*Necessitem optimitzar l'assignació dels recursos i dependrà de la capacitat operativa que es requereixi, per la qual cosa et demanen la informació sobre la quantitat de transaccions que realitzen les empreses, 
però el departament de recursos humans és exigent i vol un llistat de les empreses on especifiquis si tenen igual o més de 400 transaccions o menys. */

SELECT c.company_id, c.company_name, COUNT(t.id) as 'transacciones_totales',
    CASE
        WHEN COUNT(t.id) >= 400 THEN 'mayor_igual_que_400'
        ELSE 'menor_que_400'
        
    END AS volumen
FROM
    companies c
        LEFT JOIN
    transactions t ON t.business_id = c.company_id
GROUP BY c.company_id
ORDER BY COUNT(t.id) desc;


-- EXERCICI 4
-- Elimina de la taula transaction el registre amb ID 000447FE-B650-4DCF-85DE-C7ED0EE1CAAD de la base de dades.
SELECT 
    *
FROM
    transactions
WHERE
    id = '000447FE-B650-4DCF-85DE-C7ED0EE1CAAD';

DELETE FROM transactions 
WHERE
    id = '000447FE-B650-4DCF-85DE-C7ED0EE1CAAD';

SELECT 
    *
FROM
    transactions
WHERE
    id = '000447FE-B650-4DCF-85DE-C7ED0EE1CAAD';
    
    
-- EXERCICI 5
/* La secció de màrqueting desitja tenir accés a informació específica per a realitzar anàlisi i estratègies efectives. S'ha sol·licitat crear una vista que
 proporcioni detalls clau sobre les companyies i les seves transaccions. Serà necessària que creïs una vista anomenada VistaMarketing que contingui la següent informació: 
Nom de la companyia. Telèfon de contacte. País de residència. Mitjana de compra realitzat per cada companyia. Presenta la vista creada, ordenant les dades de major a menor mitjana de compra.*/

CREATE VIEW VistaMarketing AS
    SELECT 
        c.company_id,
        c.company_name,
        c.phone,
        c.country,
        ROUND(AVG(t.amount), 2) AS 'Media_compra'
    FROM
        companies c
            INNER JOIN
        transactions t ON t.business_id = c.company_id
    WHERE
        t.declined = 0
    GROUP BY c.company_id
    ORDER BY AVG(t.amount) DESC;

SELECT * FROM VistaMarketing;


-- NIVELL 3 --
-- EXERCICI 1
/* Crea una nova taula que reflecteixi l'estat de les targetes de crèdit basat en si les tres últimes transaccions han estat declinades aleshores és inactiu, 
si almenys una no és rebutjada aleshores és actiu. Partint d’aquesta taula respon:
👉 Quantes targetes estan actives?*/

CREATE TABLE cc_validation AS
WITH ultimas AS (SELECT card_id, declined, ROW_NUMBER() OVER (PARTITION BY card_id ORDER BY timestamp DESC) AS numeracion FROM transactions)
SELECT card_id, CASE WHEN SUM(declined) =3 THEN 'inactiva' ELSE 'activa' END AS estado
FROM ultimas
WHERE numeracion <= 3
GROUP BY card_id;

-- Añadimos PK:
ALTER TABLE cc_validation
ADD PRIMARY KEY (card_id);


-- Añadimos la FK con credit_cards:
ALTER TABLE cc_validation
ADD CONSTRAINT fk_cc_validation_credit_cards
FOREIGN KEY (card_id) REFERENCES credit_cards(id);



SELECT 
    COUNT(card_id) AS cantidad_tarjetas
FROM
    cc_validation
WHERE
    estado = 'activa';
    
    
    
    
/*Exercici 2
Crea una taula amb la qual puguem unir les dades de l'arxiu de products.csv amb la base de dades creada (ja que fins ara no podíem fer-ho), tenint en compte que des de transaction tens product_ids. Genera la següent consulta:

👉 Necessitem conèixer el nombre de vegades que s'ha venut cada producte. */

-- Creamos la tabla products
    DROP TABLE IF EXISTS products;
    CREATE TABLE IF NOT EXISTS products (
        id INT PRIMARY KEY,
        product_name VARCHAR(100),
        price VARCHAR(10),
        colour VARCHAR(10),
        weight FLOAT,
        warehouse_id VARCHAR(10),
        category VARCHAR(20),
        brand VARCHAR(100),
        cost VARCHAR(10),
        launch_date DATE,
        moneda CHAR(3)
        );
 
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/products.csv'
INTO TABLE products
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(id, product_name, price, colour, weight, warehouse_id, category, brand, cost, launch_date)
SET moneda = 'USD';
 
 

UPDATE products
SET price = REPLACE(price, '$', ''),
    cost = REPLACE(cost, '$', '')
WHERE id > 0;

ALTER TABLE products
MODIFY price DECIMAL(12,4),
MODIFY cost DECIMAL(12,4);

CREATE TABLE IF NOT EXISTS transaction_products AS
SELECT t.id AS transaction_id, j.product_id
FROM transactions t,
     JSON_TABLE(
         CONCAT('[', products_ids, ']'),
         '$[*]' COLUMNS (product_id INT PATH '$')
     ) AS j;
    
ALTER TABLE transaction_products
ADD PRIMARY KEY (transaction_id, product_id);

ALTER TABLE transaction_products
ADD CONSTRAINT fk_tp_transaction
FOREIGN KEY (transaction_id) REFERENCES transactions(id);

ALTER TABLE transaction_products
ADD CONSTRAINT fk_tp_product
FOREIGN KEY (product_id) REFERENCES products(id);

SELECT 
    product_id, COUNT(transaction_id) AS cantidad_venta
FROM
    transaction_products
GROUP BY product_id;
