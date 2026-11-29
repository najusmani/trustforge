/*
  OBBRN screen clone - discovery 4 (READ ONLY), all schemas at once, as the user that ran d03.
  Finds setup keyed by a composite text key ending in "@<function code>" (for example the Additional Details
  definition fsgbu-ob-cmn-ds-additional-fields@<code>, lesson L23), which the function-code column scan (d03) cannot
  see. Scans text columns whose name suggests a key (%KEY%, %UI%, ID) in setup tables (*_TM_*, *_TW_*), up to
  2,000,000 rows; counts only, no values (transaction tables can hold customer data). Writes d04_find_code_keys.log.
*/
@@params.sql
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 300
SET TRIMSPOOL ON
SET FEEDBACK OFF
SPOOL d04_find_code_keys.log
DECLARE
   l_src NUMBER;
   l_new NUMBER;
BEGIN
   FOR c IN (SELECT owner, table_name, column_name FROM all_tab_columns
             WHERE  data_type IN ('VARCHAR2', 'NVARCHAR2')
             AND   (column_name LIKE '%KEY%' OR column_name LIKE '%UI%' OR column_name = 'ID')
             AND   (table_name LIKE '%\_TM\_%' ESCAPE '\' OR table_name LIKE '%\_TW\_%' ESCAPE '\')
             AND    owner NOT IN ('SYS', 'SYSTEM', 'XDB', 'MDSYS', 'CTXSYS', 'ORDSYS', 'OLAPSYS', 'WMSYS', 'DVSYS',
                                  'LBACSYS', 'GSMADMIN_INTERNAL', 'AUDSYS', 'DBSNMP', 'OUTLN')
             AND    table_name NOT LIKE 'BIN$%'
             AND    (owner, table_name) IN (SELECT owner, table_name FROM all_tables WHERE NVL(num_rows, 0) <= 2000000)
             ORDER  BY owner, table_name, column_name) LOOP
      BEGIN
         EXECUTE IMMEDIATE 'SELECT COUNT(CASE WHEN "' || c.column_name || '" LIKE ''%@&fc_src'' THEN 1 END), ' ||
                           'COUNT(CASE WHEN "' || c.column_name || '" LIKE ''%@&fc_new'' THEN 1 END) FROM "' ||
                           c.owner || '"."' || c.table_name || '" WHERE "' || c.column_name || '" LIKE ''%@%'''
         INTO l_src, l_new;
         IF l_src > 0 OR l_new > 0 THEN
            DBMS_OUTPUT.PUT_LINE(RPAD(c.owner || '.' || c.table_name || '.' || c.column_name, 90) || ' @&fc_src=' || l_src ||
                                 ' @&fc_new=' || l_new || CASE WHEN l_src > 0 AND l_new = 0 THEN '   <-- missing for new' END);
         END IF;
      EXCEPTION WHEN OTHERS THEN NULL;
      END;
   END LOOP;
END;
/
SPOOL OFF
PROMPT Done - send d04_find_code_keys.log
