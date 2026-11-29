/*
  OBBRN screen clone - Branch Common (product default schema SRVBRANCHCOMMON). Run as its owner FIRST.
  Copies every row of the source function code as the new code; every column comes from the source rows:
    SRV_TM_BC_FUNCTION_INDICATOR (ID = code -> new code), SRV_TM_BC_FUNCTION_CODE (latest MOD_NO of each ID, new GUIDs,
    MOD_NO 1), SRV_TM_BC_FUNCTION_PREF (new GUIDs) + SRV_TM_BC_FUNCTION_PREF_DTLS (re-pointed to the new pref),
    SRV_TM_BC_BRANCH_ACCOUNTING (ID = code -> new code), SRV_TM_MENU_CONFIG (numeric IDs continued, screen name = new
    name), SRV_TB_BC_ACTIONS_URL (code and code+'CH'; the code in URL paths such as /open/<code> rewritten).
  Kept as in the source: advice / input-slip names, orchestrator, accounting GL and transaction codes, roles.
  Pre-seeded action URLs for the new code (the OBX example code 1499 often has some, lesson L22) are saved to
  SRV_TB_BC_ACTIONS_URL_BK<new> and replaced. Any other existing new-code row stops the script with nothing changed.
  Rollback: r00_branchcommon.sql. Next: c01_branchcommon_routing.sql.
*/
@@params.sql
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT ROLLBACK

DECLARE
   l_cnt NUMBER;
BEGIN
   SELECT COUNT(*) INTO l_cnt FROM user_tables WHERE table_name = 'SRV_TB_BC_ACTIONS_URL_BK&fc_new';
   IF l_cnt = 0 THEN
      EXECUTE IMMEDIATE 'CREATE TABLE srv_tb_bc_actions_url_bk&fc_new AS SELECT * FROM srv_tb_bc_actions_url ' ||
                        'WHERE function_code IN (''&fc_new'', ''&fc_new.CH'')';
      EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM srv_tb_bc_actions_url_bk&fc_new' INTO l_cnt;
      DBMS_OUTPUT.PUT_LINE('Backed up ' || l_cnt || ' pre-existing &fc_new action URL row(s)');
   END IF;
END;
/

DECLARE
   l_cnt    NUMBER;
   l_new_id VARCHAR2(64);
   l_menu   NUMBER;
   FUNCTION new_guid RETURN VARCHAR2 IS   -- PL/SQL only: SQL statements below write the expression inline (PLS-00231)
   BEGIN
      RETURN LOWER(REGEXP_REPLACE(RAWTOHEX(SYS_GUID()), '(.{8})(.{4})(.{4})(.{4})(.{12})', '\1-\2-\3-\4-\5'));
   END;
BEGIN
   SELECT COUNT(*) INTO l_cnt FROM (
      SELECT id FROM srv_tm_bc_function_indicator WHERE function_code = '&fc_new'
      UNION ALL SELECT id FROM srv_tm_bc_function_code     WHERE function_code = '&fc_new'
      UNION ALL SELECT id FROM srv_tm_bc_function_pref     WHERE function_code = '&fc_new'
      UNION ALL SELECT id FROM srv_tm_bc_branch_accounting WHERE function_code = '&fc_new'
      UNION ALL SELECT id FROM srv_tm_menu_config          WHERE function_code = '&fc_new');
   IF l_cnt > 0 THEN
      RAISE_APPLICATION_ERROR(-20001, '&fc_new already exists in Branch Common - nothing done.');
   END IF;

   INSERT INTO srv_tm_bc_function_indicator
         (id, function_code, txn_type, cash_indicator, is_off_support, ej_txn_amt, ej_txn_ccy, is_teller_seq_req,
          is_reversal_supp, orchestrator_id, function_code_desc, is_routing_enabled, cross_ccy_enabled,
          is_tot_charges_req, is_new_charges_enabled, fetch_acc_images, is_customer_panel_required, denom_variance,
          is_negotiated_rate_enabled)
   SELECT REPLACE(id, '&fc_src', '&fc_new'), '&fc_new', txn_type, cash_indicator, is_off_support, ej_txn_amt, ej_txn_ccy,
          is_teller_seq_req, is_reversal_supp, orchestrator_id, function_code_desc, is_routing_enabled, cross_ccy_enabled,
          is_tot_charges_req, is_new_charges_enabled, fetch_acc_images, is_customer_panel_required, denom_variance,
          is_negotiated_rate_enabled
   FROM   srv_tm_bc_function_indicator WHERE function_code = '&fc_src';
   IF SQL%ROWCOUNT <> 1 THEN RAISE_APPLICATION_ERROR(-20002, 'Function indicator &fc_src not found'); END IF;

   INSERT INTO srv_tm_bc_function_code
         (id, function_code, txn_limit, txn_currency, rev_allowed, rev_auth_req, rev_inc_charge, amendment_allowed,
          amendment_auth_req, offline_support, apply_charges, advice_name, rev_advice_name, rate_type, rate_code,
          override_limit, stop_limit, record_stat, auth_stat, mod_no, maker_id, maker_dt_stamp, checker_id,
          checker_dt_stamp, once_auth, input_slip_name, input_slip_confirmation, supports_child_fid, parent_fid,
          notification, next_date_txn_allowed, apply_gst, reversal_allowed_days)
   SELECT LOWER(REGEXP_REPLACE(RAWTOHEX(SYS_GUID()), '(.{8})(.{4})(.{4})(.{4})(.{12})', '\1-\2-\3-\4-\5')), '&fc_new',
          txn_limit, txn_currency, rev_allowed, rev_auth_req, rev_inc_charge, amendment_allowed,
          amendment_auth_req, offline_support, apply_charges, advice_name, rev_advice_name, rate_type, rate_code,
          override_limit, stop_limit, record_stat, auth_stat, 1, maker_id, SYSDATE, checker_id,
          SYSDATE, once_auth, input_slip_name, input_slip_confirmation, supports_child_fid,
          REPLACE(parent_fid, '&fc_src', '&fc_new'), notification, next_date_txn_allowed, apply_gst, reversal_allowed_days
   FROM   srv_tm_bc_function_code f
   WHERE  function_code = '&fc_src'
   AND    mod_no = (SELECT MAX(mod_no) FROM srv_tm_bc_function_code WHERE id = f.id);
   DBMS_OUTPUT.PUT_LINE('Function code rows: ' || SQL%ROWCOUNT);

   FOR p IN (SELECT * FROM srv_tm_bc_function_pref WHERE function_code = '&fc_src') LOOP
      l_new_id := new_guid;
      INSERT INTO srv_tm_bc_function_pref
            (id, branch_code, function_code, charge_amendable, exch_rate_amendable, ovd_for_ib, ovd_for_charge_amnd,
             ovd_for_xrate_amnd, ovd_default, assignment_mode, record_stat, auth_stat, mod_no, maker_id,
             maker_dt_stamp, checker_id, checker_dt_stamp, once_auth, rule_based_auth, teller_seq_req,
             teller_seq_prefix, mandatory_sign_flag, authorization_role, email_approval, ovd_for_txn_limit,
             mandatory_memo_flag)
      VALUES (l_new_id, p.branch_code, '&fc_new', p.charge_amendable, p.exch_rate_amendable, p.ovd_for_ib,
             p.ovd_for_charge_amnd, p.ovd_for_xrate_amnd, p.ovd_default, p.assignment_mode, p.record_stat,
             p.auth_stat, 1, p.maker_id, SYSDATE, p.checker_id, SYSDATE, p.once_auth, p.rule_based_auth,
             p.teller_seq_req, p.teller_seq_prefix, p.mandatory_sign_flag, p.authorization_role, p.email_approval,
             p.ovd_for_txn_limit, p.mandatory_memo_flag);
      INSERT INTO srv_tm_bc_function_pref_dtls
            (id, parent_id, rule_currency_code, rule_limit_from_amt, rule_limit_to_amt, rule_priority,
             rule_transaction_mode, rule_ovd_for_ib, rule_ovd_for_charge_amnd, rule_ovd_for_xrate_amnd,
             rule_teller_role_id, rule_sup_role_id, rule_alt_sup_role_id, rule_sup_role_logical_opt,
             rule_alt_sup_role_logical_opt)
      SELECT LOWER(REGEXP_REPLACE(RAWTOHEX(SYS_GUID()), '(.{8})(.{4})(.{4})(.{4})(.{12})', '\1-\2-\3-\4-\5')), l_new_id,
             rule_currency_code, rule_limit_from_amt, rule_limit_to_amt, rule_priority,
             rule_transaction_mode, rule_ovd_for_ib, rule_ovd_for_charge_amnd, rule_ovd_for_xrate_amnd,
             rule_teller_role_id, rule_sup_role_id, rule_alt_sup_role_id, rule_sup_role_logical_opt,
             rule_alt_sup_role_logical_opt
      FROM   srv_tm_bc_function_pref_dtls WHERE parent_id = p.id;
      DBMS_OUTPUT.PUT_LINE('Pref branch ' || p.branch_code || ': ' || SQL%ROWCOUNT || ' rule row(s)');
   END LOOP;

   INSERT INTO srv_tm_bc_branch_accounting
         (id, function_code, txn_account, offset_account, dr_txncode, cr_txncode, main_leg_acc_reqd, netting_reqd,
          record_stat, auth_stat, mod_no, maker_id, maker_dt_stamp, checker_id, checker_dt_stamp, once_auth,
          txn_branch, txn_currency, profit_reval_gl, loss_reval_gl)
   SELECT REPLACE(id, '&fc_src', '&fc_new'), '&fc_new', txn_account, offset_account, dr_txncode, cr_txncode,
          main_leg_acc_reqd, netting_reqd, record_stat, auth_stat, 1, maker_id, SYSDATE, checker_id, SYSDATE, once_auth,
          txn_branch, txn_currency, profit_reval_gl, loss_reval_gl
   FROM   srv_tm_bc_branch_accounting WHERE function_code = '&fc_src';
   DBMS_OUTPUT.PUT_LINE('Branch accounting rows: ' || SQL%ROWCOUNT);

   SELECT NVL(MAX(TO_NUMBER(id)), 0) INTO l_menu FROM srv_tm_menu_config WHERE REGEXP_LIKE(id, '^[0-9]+$');
   INSERT INTO srv_tm_menu_config (id, function_code, router_id, screen_name, is_inquiry)
   SELECT TO_CHAR(l_menu + ROWNUM), '&fc_new', router_id, '&new_name', is_inquiry
   FROM  (SELECT router_id, is_inquiry FROM srv_tm_menu_config WHERE function_code = '&fc_src' ORDER BY id);
   DBMS_OUTPUT.PUT_LINE('Menu config rows: ' || SQL%ROWCOUNT);

   DELETE FROM srv_tb_bc_actions_url WHERE function_code IN ('&fc_new', '&fc_new.CH');
   DBMS_OUTPUT.PUT_LINE('Pre-existing &fc_new action URLs removed (backed up): ' || SQL%ROWCOUNT);
   INSERT INTO srv_tb_bc_actions_url (id, function_code, action, url)
   SELECT CASE WHEN id LIKE '%&fc_src%' THEN REPLACE(id, '&fc_src', '&fc_new') ELSE '&fc_new._' || id END,
          REPLACE(function_code, '&fc_src', '&fc_new'), action, REPLACE(url, '/&fc_src', '/&fc_new')
   FROM   srv_tb_bc_actions_url WHERE function_code IN ('&fc_src', '&fc_src.CH');
   DBMS_OUTPUT.PUT_LINE('Action URLs: ' || SQL%ROWCOUNT);
END;
/
COMMIT;
PROMPT Branch Common: &fc_new created. Next: c01_branchcommon_routing.sql
