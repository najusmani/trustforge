-- OBBRN screen clone rollback - Common Core (rows created by c10).
@@params.sql
DELETE FROM cmc_tm_screen_ds_mapping
WHERE  screen_class_id IN (SELECT id FROM cmc_tm_screen_class WHERE screen_class_code = '&fc_new');
DELETE FROM cmc_tm_screen_class WHERE screen_class_code = '&fc_new';
COMMIT;
