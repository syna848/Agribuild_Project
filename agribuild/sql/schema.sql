-- ============================================================
-- AgriBuild Rental - UPDATED Oracle SQL Schema (v4)
-- ============================================================
BEGIN EXECUTE IMMEDIATE 'DROP TABLE ratings CASCADE CONSTRAINTS';       EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE bookings CASCADE CONSTRAINTS';      EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE machines CASCADE CONSTRAINTS';      EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE workers CASCADE CONSTRAINTS';       EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE users CASCADE CONSTRAINTS';         EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE users_seq';    EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE machines_seq'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE workers_seq';  EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE bookings_seq'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP SEQUENCE ratings_seq';  EXCEPTION WHEN OTHERS THEN NULL; END;
/
CREATE SEQUENCE users_seq    START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE machines_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE workers_seq  START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE bookings_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE ratings_seq  START WITH 1 INCREMENT BY 1;

CREATE TABLE users (
    user_id    NUMBER PRIMARY KEY,
    full_name  VARCHAR2(100) NOT NULL,
    email      VARCHAR2(100) UNIQUE NOT NULL,
    password   VARCHAR2(255) NOT NULL,
    phone      VARCHAR2(15),
    location   VARCHAR2(200),
    user_type  VARCHAR2(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE machines (
    machine_id    NUMBER PRIMARY KEY,
    owner_id      NUMBER NOT NULL REFERENCES users(user_id),
    machine_name  VARCHAR2(100) NOT NULL,
    machine_type  VARCHAR2(100) NOT NULL,
    category      VARCHAR2(20) DEFAULT 'OTHERS',
    description   VARCHAR2(500),
    price_per_day NUMBER(10,2) NOT NULL,
    location      VARCHAR2(200),
    availability  VARCHAR2(20) DEFAULT 'AVAILABLE',
    image_path    VARCHAR2(500),
    booking_count NUMBER DEFAULT 0,
    avg_rating    NUMBER(3,2) DEFAULT 0,
    latitude      NUMBER(10,7),
    longitude     NUMBER(10,7),
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE workers (
    worker_id      NUMBER PRIMARY KEY,
    user_id        NUMBER NOT NULL REFERENCES users(user_id),
    skill          VARCHAR2(500) NOT NULL,
    category       VARCHAR2(20) DEFAULT 'OTHERS',
    experience_yrs NUMBER(3),
    price_per_day  NUMBER(10,2) NOT NULL,
    location       VARCHAR2(200),
    availability   VARCHAR2(20) DEFAULT 'AVAILABLE',
    bio            VARCHAR2(500),
    image_path     VARCHAR2(500),
    booking_count  NUMBER DEFAULT 0,
    avg_rating     NUMBER(3,2) DEFAULT 0,
    latitude       NUMBER(10,7),
    longitude      NUMBER(10,7),
    created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE bookings (
    booking_id   NUMBER PRIMARY KEY,
    client_id    NUMBER NOT NULL REFERENCES users(user_id),
    booking_type VARCHAR2(10) NOT NULL,
    machine_id   NUMBER REFERENCES machines(machine_id),
    worker_id    NUMBER REFERENCES workers(worker_id),
    start_date   DATE NOT NULL,
    end_date     DATE NOT NULL,
    total_cost   NUMBER(12,2),
    status       VARCHAR2(20) DEFAULT 'PENDING',
    notes        VARCHAR2(500),
    created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE ratings (
    rating_id    NUMBER PRIMARY KEY,
    booking_id   NUMBER NOT NULL REFERENCES bookings(booking_id),
    client_id    NUMBER NOT NULL REFERENCES users(user_id),
    booking_type VARCHAR2(10) NOT NULL,
    machine_id   NUMBER REFERENCES machines(machine_id),
    worker_id    NUMBER REFERENCES workers(worker_id),
    rating       NUMBER(2,1) NOT NULL,
    review       VARCHAR2(500),
    created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO users VALUES (users_seq.NEXTVAL,'Ravi Kumar','ravi@agribuild.com','Password@1','9876543210','Hyderabad','CLIENT',CURRENT_TIMESTAMP);
INSERT INTO users VALUES (users_seq.NEXTVAL,'Suresh Reddy','suresh@agribuild.com','Password@1','9123456789','Rangareddy','OWNER',CURRENT_TIMESTAMP);
INSERT INTO users VALUES (users_seq.NEXTVAL,'Lakshmi Devi','lakshmi@agribuild.com','Password@1','9988776655','Ibrahimpatnam','WORKER',CURRENT_TIMESTAMP);
INSERT INTO machines VALUES (machines_seq.NEXTVAL,2,'Mahindra Tractor 575 DI','Tractor','AGRICULTURE','Heavy duty 48HP tractor',2500.00,'Rangareddy','AVAILABLE',NULL,0,0,17.3260,78.3496,CURRENT_TIMESTAMP);
INSERT INTO machines VALUES (machines_seq.NEXTVAL,2,'JCB 3CX Backhoe Loader','Excavator','CONSTRUCTION','Construction grade backhoe',5000.00,'Hyderabad','AVAILABLE',NULL,0,0,17.3850,78.4867,CURRENT_TIMESTAMP);
INSERT INTO machines VALUES (machines_seq.NEXTVAL,2,'Combine Harvester','Harvester','AGRICULTURE','Full crop harvesting machine',7000.00,'Ibrahimpatnam','AVAILABLE',NULL,0,0,17.2113,78.6767,CURRENT_TIMESTAMP);
INSERT INTO workers VALUES (workers_seq.NEXTVAL,3,'Tractor Operator,Irrigation','AGRICULTURE',8,800.00,'Ibrahimpatnam','AVAILABLE','Experienced tractor operator.',NULL,0,0,17.2113,78.6767,CURRENT_TIMESTAMP);
COMMIT;

SELECT 'USERS' tbl,COUNT(*) rows FROM users UNION ALL
SELECT 'MACHINES',COUNT(*) FROM machines UNION ALL
SELECT 'WORKERS',COUNT(*) FROM workers UNION ALL
SELECT 'BOOKINGS',COUNT(*) FROM bookings UNION ALL
SELECT 'RATINGS',COUNT(*) FROM ratings;
