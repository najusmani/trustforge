-- OBBRN screen clone rollback - Transaction (row created by c30; the backed-up pre-existing row is restored).
@@params.sql
DELETE FROM srv_tb_tx_static_tags WHERE function_code = '&fc_new' OR id = '&fc_new';
INSERT INTO srv_tb_tx_static_tags SELECT * FROM srv_tb_tx_static_tags_bk&fc_new;
COMMIT;
-- Once the new screen is live:  DROP TABLE srv_tb_tx_static_tags_bk&fc_new;
