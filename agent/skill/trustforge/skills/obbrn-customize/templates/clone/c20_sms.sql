/*
  OBBRN screen clone - SMS. Run as the SMS owner.
  Follows the source chain from the UI activity whose CCA_NAME is fsgbu-ob-remo-srv-vp-teller-transaction:<src>, but
  only through menus (a UI activity with no menu, such as a generic "Payments" one, is not copied):
    UI activity -> service activity -> menu (+ every language description) -> functional activity detail ->
    functional activity -> role grants. New codes = source code + '_' + new function code; the new UI activity's
  CCA_NAME ends in :<new>. Menu text: ENG "<new> - <new name>"; other languages keep their text, with the code replaced.
  Rollback: r20_sms.sql
*/
@@params.sql
SET SERVEROUTPUT ON
WHENEVER SQLERROR EXIT ROLLBACK
DECLARE
   c_sfx CONSTANT VARCHAR2(10) := '_&fc_new';
   l_cnt NUMBER := 0;
BEGIN
   SELECT COUNT(*) INTO l_cnt FROM sms_tm_ui_activity WHERE cca_name = 'fsgbu-ob-remo-srv-vp-teller-transaction:&fc_new';
   IF l_cnt > 0 THEN RAISE_APPLICATION_ERROR(-20001, 'A UI activity for &fc_new already exists - nothing done.'); END IF;
   l_cnt := 0;
   FOR r IN (SELECT m.id menu_id, s.service_activity_code sa, u.ui_activity_code ua
             FROM   sms_tm_menu m
             JOIN   sms_tm_service_activity s ON s.service_activity_code = m.service_activity_code
             JOIN   sms_tm_ui_activity u      ON u.ui_activity_code = s.ui_activity_code
             WHERE  u.cca_name = 'fsgbu-ob-remo-srv-vp-teller-transaction:&fc_src') LOOP
      l_cnt := l_cnt + 1;
      IF LENGTH(r.menu_id || c_sfx || '_ENG') > 36 THEN
         RAISE_APPLICATION_ERROR(-20002, 'Menu ID ' || r.menu_id || c_sfx || ' is too long for SMS_TM_MENU(_DESCRIPTION).ID');
      END IF;
      INSERT INTO sms_tm_ui_activity (ui_activity_code, description, icon, cca_name, application_id, ui_activity_type)
      SELECT ui_activity_code || c_sfx, SUBSTR('&new_name', 1, 100), icon,
             'fsgbu-ob-remo-srv-vp-teller-transaction:&fc_new', application_id, ui_activity_type
      FROM   sms_tm_ui_activity u
      WHERE  ui_activity_code = r.ua
      AND    NOT EXISTS (SELECT 1 FROM sms_tm_ui_activity x WHERE x.ui_activity_code = u.ui_activity_code || c_sfx);

      INSERT INTO sms_tm_service_activity
            (service_activity_code, description, class_name, method_name, application_id, service_type, ui_activity_code)
      SELECT service_activity_code || c_sfx, description, class_name, method_name, application_id, service_type,
             r.ua || c_sfx
      FROM   sms_tm_service_activity s WHERE service_activity_code = r.sa
      AND    NOT EXISTS (SELECT 1 FROM sms_tm_service_activity x WHERE x.service_activity_code = s.service_activity_code || c_sfx);

      INSERT INTO sms_tm_functional_activity (functional_activity_code, application_id, type)
      SELECT DISTINCT f.functional_activity_code || c_sfx, f.application_id, f.type
      FROM   sms_tm_functional_activity f
      JOIN   sms_tm_func_activity_detail d ON d.functional_activity_code = f.functional_activity_code
      WHERE  d.service_activity_code = r.sa
      AND    NOT EXISTS (SELECT 1 FROM sms_tm_functional_activity x WHERE x.functional_activity_code = f.functional_activity_code || c_sfx);

      INSERT INTO sms_tm_func_activity_detail (id, functional_activity_code, service_activity_code)
      SELECT id || c_sfx, functional_activity_code || c_sfx, service_activity_code || c_sfx
      FROM   sms_tm_func_activity_detail WHERE service_activity_code = r.sa;

      INSERT INTO sms_tm_role_activity (id, role_id, functional_activity_code)
      SELECT LOWER(REGEXP_REPLACE(RAWTOHEX(SYS_GUID()), '(.{8})(.{4})(.{4})(.{4})(.{12})', '\1-\2-\3-\4-\5')),
             role_id, functional_activity_code || c_sfx
      FROM  (SELECT DISTINCT ra.role_id, ra.functional_activity_code FROM sms_tm_role_activity ra
             JOIN sms_tm_func_activity_detail d ON d.functional_activity_code = ra.functional_activity_code
             WHERE d.service_activity_code = r.sa);
      DBMS_OUTPUT.PUT_LINE('Menu ' || r.menu_id || ': role grants ' || SQL%ROWCOUNT);

      INSERT INTO sms_tm_menu (id, description, service_activity_code, application_id, parent_id, sequence, is_mega_menu)
      SELECT id || c_sfx, SUBSTR('&new_name', 1, 300), service_activity_code || c_sfx, application_id, parent_id,
             sequence, is_mega_menu
      FROM   sms_tm_menu WHERE id = r.menu_id;

      INSERT INTO sms_tm_menu_description (id, menu_id, language, description)
      SELECT r.menu_id || c_sfx || '_' || language, r.menu_id || c_sfx, language,
             CASE WHEN language = 'ENG' THEN SUBSTR('&fc_new - &new_name', 1, 300)
                  ELSE REPLACE(description, '&fc_src', '&fc_new') END
      FROM   sms_tm_menu_description WHERE menu_id = r.menu_id;
      DBMS_OUTPUT.PUT_LINE('Menu ' || r.menu_id || c_sfx || ': ' || SQL%ROWCOUNT || ' language text(s)');
   END LOOP;
   IF l_cnt = 0 THEN
      RAISE_APPLICATION_ERROR(-20003, 'No menu leads to a UI activity for &fc_src - check d02_sms_chain.log');
   END IF;
END;
/
COMMIT;
PROMPT SMS: menu, activities and role grants for &fc_new created.
