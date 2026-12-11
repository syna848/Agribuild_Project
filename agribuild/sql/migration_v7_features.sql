-- ============================================================
-- AgriBuild Rental - Migration v7: New Booking Features
-- ============================================================
-- No schema changes required for v7.
-- All new features (earlyComplete, extendBooking, conflict chooser,
-- start-date enforcement, Near Me auto-locate) are handled at the
-- application layer using existing columns:
--   bookings.end_date   — updated by earlyComplete / extendBooking
--   bookings.total_cost — recalculated on earlyComplete / extendBooking
--   bookings.status     — existing lifecycle: PENDING→CONFIRMED→IN_PROGRESS→COMPLETED
--   bookings.start_date — checked server-side before allowing IN_PROGRESS
--
-- Run this script only to verify your schema is up to date:
SELECT
    column_name,
    data_type
FROM
    user_tab_columns
WHERE
    table_name = 'BOOKINGS'
ORDER BY
    column_id;
