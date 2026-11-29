-- OBBRN screen clone rollback - Branch Common, part 1. Removes the new-code rows of c00 and restores the backed-up
-- pre-existing action URLs. Run r01 first if c01 ran.
@@params.sql
DELETE FROM srv_tm_bc_function_pref_dtls
WHERE  parent_id IN (SELECT id FROM srv_tm_bc_function_pref WHERE function_code = '&fc_new');
DELETE FROM srv_tm_bc_function_pref      WHERE function_code = '&fc_new';
DELETE FROM srv_tm_bc_function_code      WHERE function_code = '&fc_new';
DELETE FROM srv_tm_bc_function_indicator WHERE function_code = '&fc_new';
DELETE FROM srv_tm_bc_branch_accounting  WHERE function_code = '&fc_new';
DELETE FROM srv_tm_menu_config           WHERE function_code = '&fc_new';
DELETE FROM srv_tb_bc_actions_url        WHERE function_code IN ('&fc_new', '&fc_new.CH');
INSERT INTO srv_tb_bc_actions_url SELECT * FROM srv_tb_bc_actions_url_bk&fc_new;
COMMIT;
-- Once the new screen is live:  DROP TABLE srv_tb_bc_actions_url_bk&fc_new;
