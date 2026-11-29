/*
  OBBRN screen clone - discovery 3 (READ ONLY), all schemas at once. Run as a user that can read every OBBRN schema
  (DBA, SYSTEM, or SELECT ANY TABLE). This is what found the Routing Hub routes the OBX guide does not list (lesson L21).
  Counts rows for the source and the new code in every function-code style column of every table, and lists the
  Routing Hub tables. Clone every SETUP table marked "<-- missing for new"; skip logs (*_LOG*), work tables (SRV_TW_*),
  backups and other environments' schemas. Writes d03_scan_all_schemas.log.
*/
@@params.sql
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 300
SET TRIMSPOOL ON
SET FEEDBACK OFF
SPOOL d03_scan_all_schemas.log
DECLARE
   l_src NUMBER;
   l_new NUMBER;
BEGIN
   FOR c IN (SELECT owner, table_name, column_name FROM all_tab_columns
             WHERE  data_type IN ('VARCHAR2', 'CHAR', 'NVARCHAR2', 'NUMBER')
             AND   (column_name LIKE '%FUNC%' OR column_name IN ('FID', 'FUNCTIONID', 'SCREEN_CLASS_CODE', 'TRANSACTION_CODE'))
             AND    owner NOT IN ('SYS', 'SYSTEM', 'XDB', 'MDSYS', 'CTXSYS', 'ORDSYS', 'OLAPSYS', 'WMSYS', 'DVSYS',
                                  'LBACSYS', 'GSMADMIN_INTERNAL', 'AUDSYS', 'DBSNMP', 'OUTLN')
             AND    table_name NOT LIKE 'BIN$%'
             AND    (owner, table_name) IN (SELECT owner, table_name FROM all_tables WHERE NVL(num_rows, 0) <= 2000000)
             ORDER  BY owner, table_name, column_name) LOOP
      BEGIN
         EXECUTE IMMEDIATE 'SELECT COUNT(CASE WHEN TO_CHAR("' || c.column_name || '") = ''&fc_src'' THEN 1 END), ' ||
                           'COUNT(CASE WHEN TO_CHAR("' || c.column_name || '") = ''&fc_new'' THEN 1 END) FROM "' ||
                           c.owner || '"."' || c.table_name || '" WHERE TO_CHAR("' || c.column_name ||
                           '") IN (''&fc_src'', ''&fc_new'')' INTO l_src, l_new;
         IF l_src > 0 OR l_new > 0 THEN
            DBMS_OUTPUT.PUT_LINE(RPAD(c.owner || '.' || c.table_name || '.' || c.column_name, 90) || ' &fc_src=' || l_src ||
                                 ' &fc_new=' || l_new || CASE WHEN l_src > 0 AND l_new = 0 THEN '   <-- missing for new' END);
         END IF;
      EXCEPTION WHEN OTHERS THEN
         DBMS_OUTPUT.PUT_LINE(RPAD(c.owner || '.' || c.table_name || '.' || c.column_name, 90) || ' (' || SQLERRM || ')');
      END;
   END LOOP;
   DBMS_OUTPUT.PUT_LINE(CHR(10) || '== Routing Hub style tables ==');
   FOR t IN (SELECT owner, table_name, num_rows FROM all_tables
             WHERE (table_name LIKE '%\_RH\_%' ESCAPE '\' OR table_name LIKE '%ROUT%')
             AND    owner NOT IN ('SYS', 'SYSTEM', 'XDB', 'MDSYS') ORDER BY owner, table_name) LOOP
      DBMS_OUTPUT.PUT_LINE(RPAD(t.owner || '.' || t.table_name, 90) || ' ~' || t.num_rows || ' rows');
   END LOOP;
END;
/
SPOOL OFF
PROMPT Done - send d03_scan_all_schemas.log
