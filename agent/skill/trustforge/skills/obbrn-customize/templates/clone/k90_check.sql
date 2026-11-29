/*
  OBBRN screen clone - checks. Run the whole file once in EACH schema (Branch Common, Common Core, SMS, Transaction);
  blocks for the other schemas fail with ORA-00942 there, which is expected. Every line should say OK.
  Writes k90_<SCHEMA>.log.
*/
@@params.sql
SET LINESIZE 200
SET PAGESIZE 500
COLUMN sch NEW_VALUE sch NOPRINT
SELECT SYS_CONTEXT('USERENV', 'CURRENT_SCHEMA') sch FROM dual;
SPOOL k90_&sch..log
PROMPT == Branch Common ==
SELECT t, CASE WHEN n_src = n_new AND n_new > 0 THEN 'OK' WHEN n_src = 0 AND n_new = 0 THEN 'OK (none)' ELSE 'FAIL' END
          || ' src=' || n_src || ' new=' || n_new r
FROM (
   SELECT 'FUNCTION_INDICATOR' t, SUM(DECODE(function_code, '&fc_src', 1, 0)) n_src, SUM(DECODE(function_code, '&fc_new', 1, 0)) n_new
   FROM srv_tm_bc_function_indicator WHERE function_code IN ('&fc_src', '&fc_new')
   UNION ALL
   SELECT 'FUNCTION_CODE', COUNT(DISTINCT DECODE(function_code, '&fc_src', id)), COUNT(DISTINCT DECODE(function_code, '&fc_new', id))
   FROM srv_tm_bc_function_code WHERE function_code IN ('&fc_src', '&fc_new')
   UNION ALL
   SELECT 'FUNCTION_PREF', SUM(DECODE(function_code, '&fc_src', 1, 0)), SUM(DECODE(function_code, '&fc_new', 1, 0))
   FROM srv_tm_bc_function_pref WHERE function_code IN ('&fc_src', '&fc_new')
   UNION ALL
   SELECT 'BRANCH_ACCOUNTING', SUM(DECODE(function_code, '&fc_src', 1, 0)), SUM(DECODE(function_code, '&fc_new', 1, 0))
   FROM srv_tm_bc_branch_accounting WHERE function_code IN ('&fc_src', '&fc_new')
   UNION ALL
   SELECT 'MENU_CONFIG', SUM(DECODE(function_code, '&fc_src', 1, 0)), SUM(DECODE(function_code, '&fc_new', 1, 0))
   FROM srv_tm_menu_config WHERE function_code IN ('&fc_src', '&fc_new')
   UNION ALL
   SELECT 'ACTIONS_URL', SUM(CASE WHEN function_code IN ('&fc_src', '&fc_src.CH') THEN 1 ELSE 0 END),
          SUM(CASE WHEN function_code IN ('&fc_new', '&fc_new.CH') THEN 1 ELSE 0 END)
   FROM srv_tb_bc_actions_url WHERE function_code IN ('&fc_src', '&fc_src.CH', '&fc_new', '&fc_new.CH')
   UNION ALL
   SELECT 'ROUTE_DTLS', SUM(DECODE(function_code, '&fc_src', 1, 0)), SUM(DECODE(function_code, '&fc_new', 1, 0))
   FROM srv_tm_bc_function_indicator_route_dtls WHERE function_code IN ('&fc_src', '&fc_new')
   UNION ALL
   SELECT 'EXT_API_SYS', SUM(DECODE(function_code, '&fc_src', 1, 0)), SUM(DECODE(function_code, '&fc_new', 1, 0))
   FROM srv_tm_bc_ext_api_sys WHERE function_code IN ('&fc_src', '&fc_new')
   UNION ALL
   SELECT 'ACC_ENT_RESTRICTION', SUM(DECODE(function_code, '&fc_src', 1, 0)), SUM(DECODE(function_code, '&fc_new', 1, 0))
   FROM srv_tm_bc_acc_ent_restriction_dtls WHERE function_code IN ('&fc_src', '&fc_new')
   UNION ALL
   SELECT 'STATIC_ACCOUNTING', SUM(DECODE(function_id, '&fc_src', 1, 0)), SUM(DECODE(function_id, '&fc_new', 1, 0))
   FROM srv_tm_branch_static_accounting WHERE function_id IN ('&fc_src', '&fc_new'));

PROMPT == Common Core ==
SELECT CASE WHEN COUNT(*) = 0 THEN 'OK' ELSE 'FAIL' END || ' data segments of &fc_new match &fc_src' r
FROM  (SELECT ds_code, sequence, edit_flag, mandatory FROM cmc_tm_screen_ds_mapping
       WHERE screen_class_id = (SELECT id FROM cmc_tm_screen_class WHERE screen_class_code = '&fc_src')
       MINUS
       SELECT ds_code, sequence, edit_flag, mandatory FROM cmc_tm_screen_ds_mapping
       WHERE screen_class_id = (SELECT id FROM cmc_tm_screen_class WHERE screen_class_code = '&fc_new'));

SELECT CASE WHEN n_src = n_new THEN 'OK' ELSE 'FAIL' END || ' additional fields definitions src=' || n_src || ' new=' || n_new r
FROM  (SELECT (SELECT COUNT(*) FROM cmc_tm_addt_attr_master WHERE ui_key = 'fsgbu-ob-cmn-ds-additional-fields@&fc_src') +
              (SELECT COUNT(*) FROM cmc_tw_addt_attr_master WHERE ui_key = 'fsgbu-ob-cmn-ds-additional-fields@&fc_src') n_src,
              (SELECT COUNT(*) FROM cmc_tm_addt_attr_master WHERE ui_key = 'fsgbu-ob-cmn-ds-additional-fields@&fc_new') +
              (SELECT COUNT(*) FROM cmc_tw_addt_attr_master WHERE ui_key = 'fsgbu-ob-cmn-ds-additional-fields@&fc_new') n_new
       FROM dual);

PROMPT == SMS ==
SELECT CASE WHEN COUNT(*) > 0 THEN 'OK' ELSE 'FAIL' END || ' menu -> service -> UI activity :&fc_new (' || COUNT(*) || ')' r
FROM   sms_tm_menu m JOIN sms_tm_service_activity s ON s.service_activity_code = m.service_activity_code
JOIN   sms_tm_ui_activity u ON u.ui_activity_code = s.ui_activity_code
WHERE  u.cca_name = 'fsgbu-ob-remo-srv-vp-teller-transaction:&fc_new';
SELECT CASE WHEN COUNT(*) = 0 THEN 'OK' ELSE 'FAIL' END || ' every role of the source activities has the new ones' r
FROM  (SELECT ra.role_id, ra.functional_activity_code || '_&fc_new' fa FROM sms_tm_role_activity ra
       WHERE EXISTS (SELECT 1 FROM sms_tm_functional_activity f WHERE f.functional_activity_code = ra.functional_activity_code || '_&fc_new')
       MINUS
       SELECT role_id, functional_activity_code FROM sms_tm_role_activity WHERE functional_activity_code LIKE '%\_&fc_new' ESCAPE '\');

PROMPT == Transaction ==
SELECT CASE WHEN a.accounting_tags = b.accounting_tags AND a.drcr_tags = b.drcr_tags
             AND NVL(a.till_tags, '~') = NVL(b.till_tags, '~')
             AND DBMS_LOB.COMPARE(NVL(a.eca_tags, EMPTY_CLOB()), NVL(b.eca_tags, EMPTY_CLOB())) = 0
             AND DBMS_LOB.COMPARE(NVL(a.chg_param_tags, EMPTY_CLOB()), NVL(b.chg_param_tags, EMPTY_CLOB())) = 0
            THEN 'OK' ELSE 'FAIL' END || ' static tags &fc_new = &fc_src' r
FROM   srv_tb_tx_static_tags a, srv_tb_tx_static_tags b
WHERE  a.function_code = '&fc_src' AND b.function_code = '&fc_new';
SPOOL OFF
PROMPT Done - send k90_&sch..log
