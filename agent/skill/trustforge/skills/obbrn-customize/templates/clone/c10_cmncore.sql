/*
  OBBRN screen clone - Common Core (product default schema CMNCORE). Run as its owner.
  Copies the source screen class (CMC_TM_SCREEN_CLASS, by SCREEN_CLASS_CODE) and its data-segment mappings
  (CMC_TM_SCREEN_DS_MAPPING). New screen class ID: the source ID with the code replaced when it ends with the code
  (Oracle's seed IDs often do, e.g. ...xx1401), otherwise a new GUID. Mapping IDs: new GUIDs.
  Rollback: r10_cmncore.sql
*/
@@params.sql
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT ROLLBACK
DECLARE
   l_src_id cmc_tm_screen_class.id%TYPE;
   l_new_id cmc_tm_screen_class.id%TYPE;
   l_cnt    NUMBER;
BEGIN
   SELECT COUNT(*) INTO l_cnt FROM cmc_tm_screen_class WHERE screen_class_code = '&fc_new';
   IF l_cnt > 0 THEN RAISE_APPLICATION_ERROR(-20001, 'Screen class &fc_new already exists - nothing done.'); END IF;
   SELECT id INTO l_src_id FROM cmc_tm_screen_class WHERE screen_class_code = '&fc_src';   -- exactly one, or error
   l_new_id := CASE WHEN l_src_id LIKE '%&fc_src' AND LENGTH('&fc_src') = LENGTH('&fc_new')
                    THEN SUBSTR(l_src_id, 1, LENGTH(l_src_id) - LENGTH('&fc_src')) || '&fc_new'
                    ELSE LOWER(REGEXP_REPLACE(RAWTOHEX(SYS_GUID()), '(.{8})(.{4})(.{4})(.{4})(.{12})', '\1-\2-\3-\4-\5')) END;
   SELECT COUNT(*) INTO l_cnt FROM cmc_tm_screen_class WHERE id = l_new_id;
   IF l_cnt > 0 THEN RAISE_APPLICATION_ERROR(-20002, 'Screen class ID ' || l_new_id || ' is taken - nothing done.'); END IF;

   INSERT INTO cmc_tm_screen_class
         (id, screen_class_code, screen_class_desc, domain, auth_stat, maker_id, maker_dt_stamp, checker_id,
          checker_dt_stamp, mod_no, record_stat, once_auth, bundle_tags, train_orientation, rso_flag, resource_flag,
          resource_class_code)
   SELECT l_new_id, '&fc_new', SUBSTR('&new_name', 1, 50), domain, auth_stat, maker_id, SYSDATE, checker_id,
          SYSDATE, 1, record_stat, once_auth, bundle_tags, train_orientation, rso_flag, resource_flag, resource_class_code
   FROM   cmc_tm_screen_class WHERE id = l_src_id;

   INSERT INTO cmc_tm_screen_ds_mapping
         (id, screen_class_id, ds_code, sequence, edit_flag, mandatory, ds_description, endpoint, group_description,
          group_name, group_view_type, group_sequence, sub_domain_name)
   SELECT LOWER(REGEXP_REPLACE(RAWTOHEX(SYS_GUID()), '(.{8})(.{4})(.{4})(.{4})(.{12})', '\1-\2-\3-\4-\5')),
          l_new_id, ds_code, sequence, edit_flag, mandatory, ds_description, endpoint, group_description,
          group_name, group_view_type, group_sequence, sub_domain_name
   FROM   cmc_tm_screen_ds_mapping WHERE screen_class_id = l_src_id;
   DBMS_OUTPUT.PUT_LINE('Screen class ' || l_new_id || ' with ' || SQL%ROWCOUNT || ' data segment(s)');
END;
/
COMMIT;
PROMPT Common Core: screen class &fc_new created.
