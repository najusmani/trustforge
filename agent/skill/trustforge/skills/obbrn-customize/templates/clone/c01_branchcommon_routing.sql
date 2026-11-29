/*
  OBBRN screen clone - Branch Common part 2 (Routing Hub and the other tables the OBX guide does not list, lesson L21).
  Run as the Branch Common owner after c00. Without the routes, the screen fails with
  "RM-AD-RH-01 Routing hub details are not maintained" when the source has IS_ROUTING_ENABLED = Y.
    SRV_TM_BC_FUNCTION_INDICATOR_ROUTE_DTLS  Routing Hub route per service sub-type (QUERY_CUSSIG, QUERY_GETBALANCE,
                                             VAM_ACCOUNTING, VAM_EAC, CREATE_ACCOUNTING, OBCA_*, ...)
    SRV_TM_BC_EXT_API_SYS                    external initiation settings (same parents)
    SRV_TM_BC_ACC_ENT_RESTRICTION_DTLS       account restriction (same parent)
    SRV_TM_BRANCH_STATIC_ACCOUNTING          mandatory accounting fields (key FUNCTION_ID)
  IDs containing the code are renamed, GUID IDs regenerated, everything else copied. Rollback: r01_branchcommon_routing.sql
*/
@@params.sql
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT ROLLBACK
DECLARE
   l_cnt NUMBER;
BEGIN
   SELECT COUNT(*) INTO l_cnt FROM (
      SELECT id FROM srv_tm_bc_function_indicator_route_dtls WHERE function_code = '&fc_new'
      UNION ALL SELECT id FROM srv_tm_bc_ext_api_sys              WHERE function_code = '&fc_new'
      UNION ALL SELECT id FROM srv_tm_bc_acc_ent_restriction_dtls WHERE function_code = '&fc_new'
      UNION ALL SELECT id FROM srv_tm_branch_static_accounting    WHERE function_id = '&fc_new');
   IF l_cnt > 0 THEN
      RAISE_APPLICATION_ERROR(-20001, '&fc_new routing / API rows already exist - nothing done.');
   END IF;

   INSERT INTO srv_tm_bc_function_indicator_route_dtls
         (id, function_code, service_sub_type, service_consumer, service_consumer_service, host_server, url_value, bridge_gl)
   SELECT CASE WHEN id LIKE '%&fc_src%' THEN REPLACE(id, '&fc_src', '&fc_new')
               ELSE LOWER(REGEXP_REPLACE(RAWTOHEX(SYS_GUID()), '(.{8})(.{4})(.{4})(.{4})(.{12})', '\1-\2-\3-\4-\5')) END,
          '&fc_new', service_sub_type, service_consumer, service_consumer_service, host_server, url_value, bridge_gl
   FROM   srv_tm_bc_function_indicator_route_dtls WHERE function_code = '&fc_src';
   DBMS_OUTPUT.PUT_LINE('Routing Hub routes: ' || SQL%ROWCOUNT);

   INSERT INTO srv_tm_bc_ext_api_sys
         (id, parent_id, function_code, on_warning, on_approval, incoming_user_type, default_user, external_initiation,
          till_update, ovd_default, record_stat, auth_stat, mod_no, maker_id, maker_dt_stamp, checker_id,
          checker_dt_stamp, once_auth, default_role)
   SELECT LOWER(REGEXP_REPLACE(RAWTOHEX(SYS_GUID()), '(.{8})(.{4})(.{4})(.{4})(.{12})', '\1-\2-\3-\4-\5')),
          parent_id, '&fc_new', on_warning, on_approval, incoming_user_type, default_user, external_initiation,
          till_update, ovd_default, record_stat, auth_stat, mod_no, maker_id, maker_dt_stamp, checker_id,
          checker_dt_stamp, once_auth, default_role
   FROM   srv_tm_bc_ext_api_sys WHERE function_code = '&fc_src';
   DBMS_OUTPUT.PUT_LINE('External API rows: ' || SQL%ROWCOUNT);

   INSERT INTO srv_tm_bc_acc_ent_restriction_dtls (id, parent_id, function_code)
   SELECT LOWER(REGEXP_REPLACE(RAWTOHEX(SYS_GUID()), '(.{8})(.{4})(.{4})(.{4})(.{12})', '\1-\2-\3-\4-\5')),
          parent_id, '&fc_new'
   FROM   srv_tm_bc_acc_ent_restriction_dtls WHERE function_code = '&fc_src';
   DBMS_OUTPUT.PUT_LINE('Account restriction rows: ' || SQL%ROWCOUNT);

   INSERT INTO srv_tm_branch_static_accounting
         (id, function_id, txn_account, offset_account, dr_txncode, cr_txncode, main_leg_acc_reqd, apply_charge,
          netting_reqd, charge_dr_acc)
   SELECT REPLACE(id, '&fc_src', '&fc_new'), '&fc_new', txn_account, offset_account, dr_txncode, cr_txncode,
          main_leg_acc_reqd, apply_charge, netting_reqd, charge_dr_acc
   FROM   srv_tm_branch_static_accounting WHERE function_id = '&fc_src';
   DBMS_OUTPUT.PUT_LINE('Static accounting rows: ' || SQL%ROWCOUNT);
END;
/
COMMIT;
PROMPT Branch Common routing for &fc_new created. Restart the adapter service (obremo-srv-adp-adapter-services) later.
