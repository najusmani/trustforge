/*
  OBBRN screen clone - discovery 1 (READ ONLY). Run in EACH schema as its owner: SMS, Common Core, Branch Common,
  Transaction (product defaults SMS, CMNCORE, SRVBRANCHCOMMON, SRVTRANSACTION). Start SQL*Plus / SQLcl in this folder.
  For each clone table in the schema: columns, keys, how many rows the source and the new function code have.
  Writes d01_<SCHEMA>.log.
*/
@@params.sql
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 32767
SET PAGESIZE 50000
SET TRIMSPOOL ON
SET FEEDBACK OFF
COLUMN sch NEW_VALUE sch NOPRINT
SELECT SYS_CONTEXT('USERENV', 'CURRENT_SCHEMA') sch FROM dual;
SPOOL d01_&sch..log
PROMPT === Schema &sch: source &fc_src, new &fc_new ===
DECLARE
   TYPE t_list IS TABLE OF VARCHAR2(128);
   l_tabs t_list := t_list(
      'SMS_TM_MENU', 'SMS_TM_MENU_DESCRIPTION', 'SMS_TM_SERVICE_ACTIVITY', 'SMS_TM_FUNCTIONAL_ACTIVITY',
      'SMS_TM_FUNC_ACTIVITY_DETAIL', 'SMS_TM_ROLE_ACTIVITY', 'SMS_TM_UI_ACTIVITY',
      'CMC_TM_SCREEN_CLASS', 'CMC_TM_SCREEN_DS_MAPPING',
      'SRV_TM_BC_FUNCTION_INDICATOR', 'SRV_TM_BC_FUNCTION_CODE', 'SRV_TM_BC_FUNCTION_PREF',
      'SRV_TM_BC_FUNCTION_PREF_DTLS', 'SRV_TM_BC_BRANCH_ACCOUNTING', 'SRV_TM_MENU_CONFIG', 'SRV_TB_BC_ACTIONS_URL',
      'SRV_TM_BC_FUNCTION_INDICATOR_ROUTE_DTLS', 'SRV_TM_BC_EXT_API_SYS', 'SRV_TM_BC_ACC_ENT_RESTRICTION_DTLS',
      'SRV_TM_BRANCH_STATIC_ACCOUNTING', 'SRV_TB_TX_STATIC_TAGS');
   l_cnt  NUMBER;
   l_new  NUMBER;
   l_keys VARCHAR2(4000);
   FUNCTION cond(p_col VARCHAR2, p_type VARCHAR2, p_code VARCHAR2) RETURN VARCHAR2 IS
   BEGIN
      RETURN CASE WHEN p_type = 'CLOB' THEN 'DBMS_LOB.INSTR("' || p_col || '", ''' || p_code || ''') > 0'
                  WHEN p_type = 'NUMBER' THEN '"' || p_col || '" = ' || p_code
                  ELSE 'REGEXP_LIKE("' || p_col || '", ''(^|[^0-9])' || p_code || '([^0-9]|$)'')' END;
   END;
BEGIN
   FOR i IN 1 .. l_tabs.COUNT LOOP
      SELECT COUNT(*) INTO l_cnt FROM user_tables WHERE table_name = l_tabs(i);
      CONTINUE WHEN l_cnt = 0;
      DBMS_OUTPUT.PUT_LINE(CHR(10) || '## ' || l_tabs(i));
      FOR c IN (SELECT column_name, data_type, data_length, nullable FROM user_tab_columns
                WHERE table_name = l_tabs(i) ORDER BY column_id) LOOP
         DBMS_OUTPUT.PUT_LINE('   col ' || RPAD(c.column_name, 32) || c.data_type ||
                              CASE WHEN c.data_type IN ('VARCHAR2', 'CHAR') THEN '(' || c.data_length || ')' END ||
                              CASE WHEN c.nullable = 'N' THEN ' NOT NULL' END);
      END LOOP;
      FOR k IN (SELECT constraint_name, constraint_type FROM user_constraints
                WHERE table_name = l_tabs(i) AND constraint_type IN ('P', 'U')) LOOP
         SELECT LISTAGG(column_name, ', ') WITHIN GROUP (ORDER BY position) INTO l_keys
         FROM   user_cons_columns WHERE constraint_name = k.constraint_name;
         DBMS_OUTPUT.PUT_LINE('   key ' || k.constraint_type || ' ' || k.constraint_name || ' (' || l_keys || ')');
      END LOOP;
      FOR c IN (SELECT column_name, data_type FROM user_tab_columns WHERE table_name = l_tabs(i)
                AND data_type IN ('VARCHAR2', 'CHAR', 'NVARCHAR2', 'CLOB', 'NUMBER') ORDER BY column_id) LOOP
         BEGIN
            EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM "' || l_tabs(i) || '" WHERE ' || cond(c.column_name, c.data_type, '&fc_src') INTO l_cnt;
            EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM "' || l_tabs(i) || '" WHERE ' || cond(c.column_name, c.data_type, '&fc_new') INTO l_new;
            IF l_cnt > 0 OR l_new > 0 THEN
               DBMS_OUTPUT.PUT_LINE('   ' || RPAD(c.column_name, 32) || '&fc_src=' || l_cnt || '  &fc_new=' || l_new ||
                                    CASE WHEN l_new > 0 THEN '   <-- new code already present' END);
            END IF;
         EXCEPTION WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('   (could not search ' || c.column_name || ': ' || SQLERRM || ')');
         END;
      END LOOP;
   END LOOP;
END;
/
SPOOL OFF
PROMPT Done - send d01_&sch..log
