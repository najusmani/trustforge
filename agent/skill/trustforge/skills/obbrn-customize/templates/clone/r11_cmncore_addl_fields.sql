-- OBBRN screen clone rollback - Common Core part 2 (definition created by c11). Saved values are not touched.
@@params.sql
DELETE FROM cmc_tw_addt_attr_master WHERE ui_key = 'fsgbu-ob-cmn-ds-additional-fields@&fc_new';
DELETE FROM cmc_tm_addt_attr_master WHERE ui_key = 'fsgbu-ob-cmn-ds-additional-fields@&fc_new';
COMMIT;
