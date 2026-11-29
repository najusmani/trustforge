/*
  OBBRN screen clone - discovery 2 (READ ONLY), SMS schema. The SMS rows of a screen do not contain its function code
  except in the UI activity's CCA_NAME (fsgbu-ob-remo-srv-vp-teller-transaction:<code>), so this follows the chain:
  UI activity -> service activity -> menu (+ descriptions), functional activity detail -> functional activity -> roles.
  Writes d02_sms_chain.log.
*/
@@params.sql
SET LINESIZE 400
SET PAGESIZE 50000
SET TRIMSPOOL ON
SET FEEDBACK ON
SPOOL d02_sms_chain.log
PROMPT ## UI activities of &fc_src
SELECT * FROM sms_tm_ui_activity WHERE cca_name = 'fsgbu-ob-remo-srv-vp-teller-transaction:&fc_src';
PROMPT ## Service activities pointing at them
SELECT * FROM sms_tm_service_activity WHERE ui_activity_code IN
   (SELECT ui_activity_code FROM sms_tm_ui_activity WHERE cca_name = 'fsgbu-ob-remo-srv-vp-teller-transaction:&fc_src');
PROMPT ## Menus on those service activities (these are what the clone copies)
SELECT * FROM sms_tm_menu WHERE service_activity_code IN
   (SELECT s.service_activity_code FROM sms_tm_service_activity s JOIN sms_tm_ui_activity u ON u.ui_activity_code = s.ui_activity_code
    WHERE u.cca_name = 'fsgbu-ob-remo-srv-vp-teller-transaction:&fc_src');
PROMPT ## Menu descriptions
SELECT * FROM sms_tm_menu_description WHERE menu_id IN
   (SELECT m.id FROM sms_tm_menu m JOIN sms_tm_service_activity s ON s.service_activity_code = m.service_activity_code
    JOIN sms_tm_ui_activity u ON u.ui_activity_code = s.ui_activity_code
    WHERE u.cca_name = 'fsgbu-ob-remo-srv-vp-teller-transaction:&fc_src');
PROMPT ## Functional activity details and functional activities
SELECT d.*, f.application_id, f.type FROM sms_tm_func_activity_detail d
JOIN   sms_tm_functional_activity f ON f.functional_activity_code = d.functional_activity_code
WHERE  d.service_activity_code IN (SELECT m.service_activity_code FROM sms_tm_menu m
          JOIN sms_tm_service_activity s ON s.service_activity_code = m.service_activity_code
          JOIN sms_tm_ui_activity u ON u.ui_activity_code = s.ui_activity_code
          WHERE u.cca_name = 'fsgbu-ob-remo-srv-vp-teller-transaction:&fc_src');
PROMPT ## Role grants per functional activity
SELECT ra.functional_activity_code, COUNT(DISTINCT ra.role_id) roles FROM sms_tm_role_activity ra
WHERE  ra.functional_activity_code IN (SELECT d.functional_activity_code FROM sms_tm_func_activity_detail d
          JOIN sms_tm_menu m ON m.service_activity_code = d.service_activity_code
          JOIN sms_tm_service_activity s ON s.service_activity_code = m.service_activity_code
          JOIN sms_tm_ui_activity u ON u.ui_activity_code = s.ui_activity_code
          WHERE u.cca_name = 'fsgbu-ob-remo-srv-vp-teller-transaction:&fc_src')
GROUP  BY ra.functional_activity_code;
PROMPT ## Already present for &fc_new (should be none)
SELECT ui_activity_code, cca_name FROM sms_tm_ui_activity WHERE cca_name = 'fsgbu-ob-remo-srv-vp-teller-transaction:&fc_new';
SPOOL OFF
PROMPT Done - send d02_sms_chain.log
