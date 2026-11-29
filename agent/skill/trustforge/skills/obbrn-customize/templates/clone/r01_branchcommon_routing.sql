-- OBBRN screen clone rollback - Branch Common, part 2 (rows created by c01).
@@params.sql
DELETE FROM srv_tm_bc_function_indicator_route_dtls WHERE function_code = '&fc_new';
DELETE FROM srv_tm_bc_ext_api_sys                   WHERE function_code = '&fc_new';
DELETE FROM srv_tm_bc_acc_ent_restriction_dtls      WHERE function_code = '&fc_new';
DELETE FROM srv_tm_branch_static_accounting         WHERE function_id = '&fc_new';
COMMIT;
