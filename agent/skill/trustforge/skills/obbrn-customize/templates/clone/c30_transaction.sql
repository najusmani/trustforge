/*
  OBBRN screen clone - Transaction (product default schema SRVTRANSACTION). Run as its owner.
  Copies the static tags of the source (accounting, DR/CR, till, ECA and charge tags, CLOBs included) as the new code.
  A pre-existing row for the new code (the OBX example code 1499 is often seeded, lesson L22) is shown next to the
  source, saved to SRV_TB_TX_STATIC_TAGS_BK<new>, and replaced. Rollback: r30_transaction.sql
*/
@@params.sql
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT ROLLBACK
PROMPT Existing &fc_new row compared with &fc_src (Y = same):
SELECT b.id, b.description,
       CASE WHEN NVL(a.accounting_tags, '~') = NVL(b.accounting_tags, '~') THEN 'Y' ELSE 'N' END acc,
       CASE WHEN NVL(a.drcr_tags, '~') = NVL(b.drcr_tags, '~') THEN 'Y' ELSE 'N' END drcr,
       CASE WHEN NVL(a.till_tags, '~') = NVL(b.till_tags, '~') THEN 'Y' ELSE 'N' END till
FROM   srv_tb_tx_static_tags a, srv_tb_tx_static_tags b
WHERE  a.function_code = '&fc_src' AND (b.function_code = '&fc_new' OR b.id = '&fc_new');

DECLARE
   l_cnt NUMBER;
BEGIN
   SELECT COUNT(*) INTO l_cnt FROM user_tables WHERE table_name = 'SRV_TB_TX_STATIC_TAGS_BK&fc_new';
   IF l_cnt = 0 THEN
      EXECUTE IMMEDIATE 'CREATE TABLE srv_tb_tx_static_tags_bk&fc_new AS SELECT * FROM srv_tb_tx_static_tags ' ||
                        'WHERE function_code = ''&fc_new'' OR id = ''&fc_new''';
   END IF;
END;
/

DECLARE
   l_cnt NUMBER;
BEGIN
   SELECT COUNT(*) INTO l_cnt FROM srv_tb_tx_static_tags WHERE function_code = '&fc_src';
   IF l_cnt <> 1 THEN RAISE_APPLICATION_ERROR(-20002, 'Static tags for &fc_src not found - nothing done.'); END IF;
   DELETE FROM srv_tb_tx_static_tags WHERE function_code = '&fc_new' OR id = '&fc_new';
   DBMS_OUTPUT.PUT_LINE('Pre-existing &fc_new rows replaced (backed up): ' || SQL%ROWCOUNT);
   INSERT INTO srv_tb_tx_static_tags
         (id, function_code, description, accounting_tags, drcr_tags, till_tags, eca_tags, chg_param_tags)
   SELECT REPLACE(id, '&fc_src', '&fc_new'), '&fc_new', SUBSTR('&new_name', 1, 30), accounting_tags, drcr_tags,
          till_tags, eca_tags, chg_param_tags
   FROM   srv_tb_tx_static_tags WHERE function_code = '&fc_src';
END;
/
COMMIT;
PROMPT Transaction: static tags &fc_new = &fc_src.
