-- ============================================================
-- AgriBuild Rental v6 – Location (Lat/Lng) Migration
-- Run this ONCE against an existing v5 schema.
-- ============================================================

-- Add latitude / longitude to machines
ALTER TABLE machines ADD (latitude  NUMBER(10,7), longitude NUMBER(10,7));
/

-- Add latitude / longitude to workers
ALTER TABLE workers  ADD (latitude  NUMBER(10,7), longitude NUMBER(10,7));
/

-- Seed sample coordinates (Hyderabad region) for demo data
-- machines row 1: Mahindra Tractor 575 DI  – Rangareddy
UPDATE machines SET latitude=17.3260, longitude=78.3496 WHERE machine_id=1;
-- machines row 2: JCB 3CX Backhoe – Hyderabad
UPDATE machines SET latitude=17.3850, longitude=78.4867 WHERE machine_id=2;
-- machines row 3: Combine Harvester – Ibrahimpatnam
UPDATE machines SET latitude=17.2113, longitude=78.6767 WHERE machine_id=3;

-- workers row 1 – Ibrahimpatnam
UPDATE workers  SET latitude=17.2113, longitude=78.6767 WHERE worker_id=1;

COMMIT;
/
