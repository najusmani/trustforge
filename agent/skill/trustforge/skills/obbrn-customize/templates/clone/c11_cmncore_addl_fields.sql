/*
  OBBRN screen clone - Common Core part 2: the Additional Details data segment definition (lesson L23).
  Run as the Common Core owner after c10, when the source screen maps the additional-fields segment.
  Additional Fields Maintenance keys the definition by UI_KEY = fsgbu-ob-cmn-ds-additional-fields@<function code>;
  without one for the new code, Save fails with GCS-COM-016 (PUT cmc-additional-attributes-services).
  Copies the source definition into CMC_TM_ADDT_ATTR_MASTER and its work table CMC_TW_ADDT_ATTR_MASTER with one new
  GUID for ID (and KEY_ID where it equals ID), UI_KEY ...@<new>, everything else unchanged (fields, validations,
  key type, authorised status). Never copies CMC_TB_ADDT_ATTR_DATA (values saved by transactions: customer data).
  Does nothing when the source has no definition. Rollback: r11_cmncore_addl_fields.sql
*/
@@params.sql
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT ROLLBACK
DECLARE
   c_src CONSTANT VARCHAR2(200) := 'fsgbu-ob-cmn-ds-additional-fields@&fc_src';
   c_new CONSTANT VARCHAR2(200) := 'fsgbu-ob-cmn-ds-additional-fields@&fc_new';
   l_id  VARCHAR2(64) := LOWER(REGEXP_REPLACE(RAWTOHEX(SYS_GUID()), '(.{8})(.{4})(.{4})(.{4})(.{12})', '\1-\2-\3-\4-\5'));
   l_cnt NUMBER;
BEGIN
   SELECT COUNT(*) INTO l_cnt FROM (SELECT id FROM cmc_tm_addt_attr_master WHERE ui_key = c_new
                                    UNION ALL SELECT id FROM cmc_tw_addt_attr_master WHERE ui_key = c_new);
   IF l_cnt > 0 THEN RAISE_APPLICATION_ERROR(-20001, 'Additional fields for &fc_new already defined - nothing done.'); END IF;

   INSERT INTO cmc_tm_addt_attr_master
         (id, ui_key, description, mod_no, once_auth, auth_stat, record_stat, checker_dt_stamp, checker_id,
          maker_dt_stamp, maker_id, field_meta_data, application_id, validation_meta_data, maker_remarks,
          checker_remarks, key_id, action, key_type)
   SELECT l_id, c_new, description, mod_no, once_auth, auth_stat, record_stat, SYSDATE, checker_id,
          SYSDATE, maker_id, field_meta_data, application_id, validation_meta_data, maker_remarks,
          checker_remarks, CASE WHEN key_id = id THEN l_id ELSE key_id END, action, key_type
   FROM   cmc_tm_addt_attr_master WHERE ui_key = c_src;
   l_cnt := SQL%ROWCOUNT;
   IF l_cnt > 1 THEN RAISE_APPLICATION_ERROR(-20002, 'More than one definition for &fc_src - check d04 and copy by hand'); END IF;

   INSERT INTO cmc_tw_addt_attr_master
         (id, ui_key, description, mod_no, once_auth, auth_stat, record_stat, checker_dt_stamp, checker_id,
          maker_dt_stamp, maker_id, field_meta_data, application_id, maker_remarks, checker_remarks, key_id, action,
          validation_meta_data, key_type)
   SELECT l_id, c_new, description, mod_no, once_auth, auth_stat, record_stat, SYSDATE, checker_id,
          SYSDATE, maker_id, field_meta_data, application_id, maker_remarks, checker_remarks,
          CASE WHEN key_id = id THEN l_id ELSE key_id END, action, validation_meta_data, key_type
   FROM   cmc_tw_addt_attr_master WHERE ui_key = c_src;
   DBMS_OUTPUT.PUT_LINE('Additional fields for &fc_new: master ' || l_cnt || ', work ' || SQL%ROWCOUNT ||
                        CASE WHEN l_cnt = 0 THEN ' (the source has none: nothing to copy)' END);
END;
/
COMMIT;
PROMPT Common Core: Additional Details definition for &fc_new done. Restart the Common Core services.
