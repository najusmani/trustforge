-- OBBRN screen clone rollback - SMS (rows created by c20: every code ending in _<new>).
@@params.sql
DELETE FROM sms_tm_role_activity        WHERE functional_activity_code LIKE '%\_&fc_new' ESCAPE '\';
DELETE FROM sms_tm_menu_description     WHERE menu_id LIKE '%\_&fc_new' ESCAPE '\';
DELETE FROM sms_tm_menu                 WHERE id LIKE '%\_&fc_new' ESCAPE '\';
DELETE FROM sms_tm_func_activity_detail WHERE functional_activity_code LIKE '%\_&fc_new' ESCAPE '\';
DELETE FROM sms_tm_functional_activity  WHERE functional_activity_code LIKE '%\_&fc_new' ESCAPE '\';
DELETE FROM sms_tm_service_activity     WHERE service_activity_code LIKE '%\_&fc_new' ESCAPE '\';
DELETE FROM sms_tm_ui_activity          WHERE cca_name = 'fsgbu-ob-remo-srv-vp-teller-transaction:&fc_new';
COMMIT;
