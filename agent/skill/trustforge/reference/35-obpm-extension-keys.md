# 35 - OBPM 14.7 extension keys (`PMTM_EXTENSION_CLASSES`) and the interface each one expects

Read from the OBPM 14.7 application EAR (bytecode of every `ExternalSystemService.lookupHandler(key)` / `deriveClass(key)`
call and of the interfaces; generated 2026-12-07). Use it with reference 30 section 5 and reference 34 section 4.

- **How a key works:** the caller looks the key up in `PMTM_EXTENSION_CLASSES`; when `CLASS_NAME` is set it creates that
  class and casts it to the interface below, otherwise Oracle's default code runs. Your class must implement the
  interface exactly (same package and signature) and be deployed in the application (for example `PMAppsCustom.jar`).
- **Confirm on the user's patch:** interfaces change between patch sets. Before writing a class, run
  `python3 -I skills/odt-customize/scripts/ear_lookup.py <EAR> --class <Interface>` on the user's EAR (or ask for
  `javap -p` output of the interface).
- **A key with two interfaces** is called from two flows; implement both in one class when the class serves both.
- Method signatures are shortened (package names dropped). "Called from" names one caller class.method; the number is
  how many call sites the EAR has.

## ACH / SEPA / low value

| KEY | Interface | Methods | Called from |
|---|---|---|---|
| `ACHOUT_ENRICH_VAL` | `com.ofss.pmts.app.ach.validator.IAchOutTxnEnrichValidator` | `void auxillaryValidation(RequestProfile, IPMDto)` | AchOutTxnValidator.lookupValidation (1) |
| `ACH_CTO_CHG_RJCT_ACC` | `com.ofss.pmts.app.achcredit.processor.IAchCreditOutChargeRejectAccount` | `IAchCreditOutChargeRejectAccount$Response getModifiedAccEntries(IAchCreditOutChargeRejectAccount$Request)` | AbstractAchCreditOutRejectTxnProcessor.lookupHandler (1) |
| `ACH_DDO_CHG_RJCT_ACC` | `com.ofss.pmts.app.achdebit.processor.IAchDebitOutChargeRejectAccount` | `IAchDebitOutChargeRejectAccount$Response getModifiedAccEntries(IAchDebitOutChargeRejectAccount$Request)` | AbstractAchDebitOutRejectTxnProcessor.lookupHandler (1) |
| `ACH_DEBIT_IN_RETURN_VALIDATION` | `com.ofss.pmts.app.achdebit.validator.IAchDebitInReturnDaysValidator` | `IAchDebitInReturnDaysValidator$Response validateReturnDays(IAchDebitInReturnDaysValidator$Request)` | AchDebitInReturnTxnValidator.validateReturnDaysExternal (1) |
| `ACH_DEBIT_OUT_RETURN_VALIDATION` | `com.ofss.pmts.app.achdebit.validator.IAchDebitOutReturnDaysValidator` | `IAchDebitOutReturnDaysValidator$Response validateReturnDays(IAchDebitOutReturnDaysValidator$Request)` | AchDebitOutReturnTxnValidator.validateReturnDaysExternal (1) |
| `ACH_DEBIT_OUT_REVCANC_VALIDATION` | `com.ofss.pmts.app.achdebit.validator.IAchDebitOutRevCancDaysValidator` | `IAchDebitOutRevCancDaysValidator$Response validateRevCncDays(IAchDebitOutRevCancDaysValidator$Request)` | AchDebitOutRevCancTxnValidator.validateRevCancDaysExternal (1) |
| `ACH_IN_RETURN_VALIDATION` | `com.ofss.pmts.app.achcreditin.validator.IAchCreditInReturnDaysValidator` | `IAchCreditInReturnDaysValidator$Response validateReturnDays(IAchCreditInReturnDaysValidator$Request)` | AchCreditInReturnTxnValidator.validateReturnDaysExternal (1) |
| `ACH_IN_REV_VALIDATION` | `com.ofss.pmts.app.achcreditin.validator.IAchCreditInRevDaysValidator`<br>`com.ofss.pmts.app.achdebit.validator.IAchDebitInRevDaysValidator` | `IAchCreditInRevDaysValidator$Response validateRevDays(IAchCreditInRevDaysValidator$Request)`<br>`IAchDebitInRevDaysValidator$Response validateRevDays(IAchDebitInRevDaysValidator$Request)` | AchCreditInRevTxnValidator.validateRevDaysExternal (2) |
| `ACH_NETWORK_CUTOFF_VALIDATOR` | `com.ofss.pmts.app.achcredit.validator.IAchNetworkCutoffValidator` | `IAchNetworkCutoffValidator$Response getAchPostNetworkCutoffVal(IAchNetworkCutoffValidator$Request)` | AchCreditOutTxnValidator.lookupAchNetworkCutoffDateTimeParam (1) |
| `ACH_OUT_RETURN_VALIDATION` | `com.ofss.pmts.app.achcredit.validator.IAchCeditOutReturnDaysValidator` | `IAchCeditOutReturnDaysValidator$Response validateReturnDays(IAchCeditOutReturnDaysValidator$Request)` | AchCreditOutReturnTxnValidator.validateReturnDaysExternal (1) |
| `CREDIT_ACCOUNT_GL` | `com.ofss.pmts.app.achcredit.processor.IAchCreditAccountValidator` | `IAchCreditAccountValidator$Response validateBankCode(IAchCreditAccountValidator$Request)` | AbstractAchCreditOutTxnProcessor.lookupAccount (1) |
| `DEBTOR_MANDATE_VALIDATOR` | `com.ofss.pmts.app.achdebit.validator.IDebtorMandateValidator` | `IDebtorMandateValidator$Response validateMandateForAchDebitIn(IDebtorMandateValidator$Request)`<br>`IDebtorMandateValidator$Response validateMandateForAchDebitOut(IDebtorMandateValidator$Request)` | AchDebitInTxnValidator.lookupDebtorMandateValidator (2) |
| `DERIVE_CATEGORY_PURPOSE` | `com.ofss.pmts.app.ach.processor.IDeriveCategoryPurpose` | `IDeriveCategoryPurpose$Response doDeriveCategoryPurpose(IDeriveCategoryPurpose$Request)` | AchOutTxnProcessor.lookupCategoryPurpose (2) |
| `ECA_BLOCK_DETAILS` | `com.ofss.pmts.app.ach.processor.IGetEcaDetailsFcust` | `IGetEcaDetailsFcust$Response getEcaDetails(IGetEcaDetailsFcust$Request)` | AbstractAchTxnProcessor.lookupGetEcaDetailsFcust (4) |
| `INBOUND_SOURCE_CODE` | `com.ofss.pmts.app.ach.processor.IAbstractAchTxnProcessorCustom` | `IAbstractAchTxnProcessorCustom$Response doPopulateAchIncomingReq(IAbstractAchTxnProcessorCustom$Request)` | AbstractAchTxnProcessor.lookupPopulateAchIncomingReq (1) |
| `ISO_PACS008_CUSTOM_VALIDATE` | `com.ofss.pmts.app.achcreditin.parser.Pacs008ParserISOCustomI` | `Pacs008ParserISOCustomI$Response geValidationParser(Pacs008ParserISOCustomI$Request)` | FileEnvelopeEJBBean.lookupHandlerCustom (2) |
| `MORETIMECUTOFF_CHECK` | `com.ofss.pmts.app.ach.validator.IAchOutTxnMoreTimeCutOffCheck` | `IAchOutTxnMoreTimeCutOffCheck$Response checkMoreTimeCutOff(IAchOutTxnMoreTimeCutOffCheck$Request)` | AchCreditOutTxnValidator.lookupHandlerMoreTimeCheck (1) |
| `OVERRIDE_INSTRUCTION_DATE` | `com.ofss.pmts.app.ach.validator.IOverrideInstructionDate` | `IOverrideInstructionDate$Response doOverride(IOverrideInstructionDate$Request)` | CommonAchValueDateOutService.lookupOverrideInstructionDate (1) |
| `OVERRIDE_VALUE_DATES` | `com.ofss.pmts.app.ach.validator.IOverrideValueDates` | `IOverrideValueDates$Response doOverride(IOverrideValueDates$Request)` | AbstractBookTransferProcessor.lookupOverrideValueDates (6) |
| `PAIN008_DUP_MSGID_CUST_CHECK` | `com.ofss.pmts.app.achdebit.parser.Ipain008DuplicateMsgIdCustomerService` | `Ipain008DuplicateMsgIdCustomerService$Response checkDuplicateMsgIdCustomerCustom(Ipain008DuplicateMsgIdCustomerService$Request)` | Pain008ParserV02.lookupDupCheck (3) |
| `PAYMENT_CATEGORY_VALIDATE` | `com.ofss.pmts.app.ach.validator.IPaymentCategoryResolveValidator` | `IPaymentCategoryResolveValidator$Response validatePaymentCategory(IPaymentCategoryResolveValidator$Request)` | AbstractAchTxnProcessor.lookupHandler (3) |
| `PAYMENT_TAG_VALIDATE` | `com.ofss.pmts.app.ach.validator.IPaymentTagResolveValidator` | `IPaymentTagResolveValidator$Response validateMessageTag(IPaymentTagResolveValidator$Request)` | AbstractFastPayOutRecallTxnProcessor.lookupHandler1 (8) |
| `POPULATE_DEBT_ADDRESS` | `com.ofss.pmts.app.ach.processor.IPopulateDebtorAddress` | `IPopulateDebtorAddress$Response populateOrderingCustomerDetails(IPopulateDebtorAddress$Request)` | AbstractAchTxnProcessor.lookupHandlerDebtorAddress (1) |
| `POPULATE_ZENGINXML` | `com.ofss.pmts.app.ach.validator.IZenginDispatchProcessor` | `String populateZenginXmlTxn(IsoDispatchDto)` | Pacs008IsoDispatchProcessor.lookUpHandlerzenginDispatchProcessor (1) |
| `RESOLVE_DATE_RULE_PARAM` | `com.ofss.pmts.app.ach.validator.IResolveValueDates` | `IResolveValueDates$Response modifyDates(IResolveValueDates$Request)` | CommonAchValueDateOutService.lookupResolveDateRuleParam (1) |
| `SKIP_FIELD_VALIDATION` | `com.ofss.pmts.app.achin.parser.ISkipFieldValidation` | `ISkipFieldValidation$Response fieldValidationSkip(ISkipFieldValidation$Request)` | Camt029Parser.lookupSkipFieldValid (4) |
| `SKIP_ISO_DISPATCH_PARAM` | `com.ofss.pmts.app.achcredit.processor.IAchCreditOutSkipIsoDispatcherValidator` | `IAchCreditOutSkipIsoDispatcherValidator$Response processSkipIsoDispatch(IAchCreditOutSkipIsoDispatcherValidator$Request)` | AbstractAchCreditOutTxnProcessor.lookupSkipIsoDispatchParam (1) |
| `SKIP_XSD_VALIDATION` | `com.ofss.pmts.app.achdebit.parser.ISkipXSDVaidationForACH` | `ISkipXSDVaidationForACH$Response ValidationStatus(ISkipXSDVaidationForACH$Request)` | PacsProcessorService.lookupXsdValidation (1) |
| `ZENGINQ_UPLOAD` | `com.ofss.pmts.app.achcredit.validator.IAchCreditOutZenginTxnProcessor` | `void postToZenginUploadQ(IsoDispatchDto)` | AbstractAchCreditOutTxnProcessor.lookUpHandlerZenginUploadQ (2) |

## Accounting

| KEY | Interface | Methods | Called from |
|---|---|---|---|
| `53_ACCOUNT_FOR_MSG` | `com.ofss.pmts.dispatcher.IAccountFor53` | `String getAccountFor53(IAccountFor53$Request)` | MTUtilityService.getAccountFromCustom (1) |
| `ACCOUNTING` | `com.ofss.pmts.xml.fcubs.IAccountingHandler` | `String generateFcubsAccountingXml(SystemDto, List<AccEntriesDto>, AccountingQueueDto, BigInteger, MisdetailsDto)`<br>`AccountingResponse parseFcubsAccResponse(String)`<br>`List<ExtAccEcaEntriesFullType$AccEntryDetails> parseFcubsAccountingReq(String)`<br>`String reGenerateFcubsAccReq(String, List<ExtAccEcaEntriesFullType$AccEntryDetails>)` (+1) | AccEntryPostingProcessor.lookupHandler (3) |
| `ACCOUNTING_ITEMISED` | `com.ofss.pmts.xml.fcubs.IItemisedAccountingHandler` | `String generateFcubsConsolItemisedAccountingRequestXml(SystemDto, List<AccEntriesDto>, AccountingQueueDto, BigInteger, List<MisdetailsDto>)`<br>`ItemisedAccountingResponse parseFcubsItemisedAccResponse(String)` | AccEntryPostingProcessor.itemisedLookupHandler (2) |
| `BEN_DERIVE` | `com.ofss.pmts.service.xborder.accountResolution.IBeneficiaryDeriveService` | `IBeneficiaryDeriveService$Response defaultBeneficiary(IBeneficiaryDeriveService$Request)` | AccountResolutionService.lookupHandler (1) |
| `BRANCH_HOST_CHECK` | `com.ofss.pmts.service.maintenance.service.IDebtorAccountFetchHandler` | `IDebtorAccountFetchHandler$Response txnBranchHostResolution(IDebtorAccountFetchHandler$Request)` | CustomerAccountService.lookupHandlerDebtorAccount (1) |
| `BRIDGEGL_AND_CUSTGL` | `com.ofss.pmts.service.accounting.IPopulateBridgeGlAndCustGl` | `IPopulateBridgeGlAndCustGl$Response populateridgeGlAndCustGl(IPopulateBridgeGlAndCustGl$Request)` | AccEntryPostingProcessor.lookupBridgeAndCustGl (1) |
| `CUSTOM_ACC_EVAL_RESP_HANDLER` | `com.ofss.pmts.service.accounting.ICustomAccEntryPostingProcessor` | `ICustomAccEntryPostingProcessor$Response evaluateHookResponse(ICustomAccEntryPostingProcessor$Request)` | AccEntryPostingProcessor.evaluteResponse (1) |
| `CUSTOM_ACC_Q_HANDLER` | `com.ofss.pmts.service.accounting.ICustomAccountingQSender` | `void sendToAccountingProcessorRequest(ICustomAccountingQSender$Request)` | AccountingQSender.isCustomAccHookPresent (1) |
| `DEFER_ACCOUNTING` | `com.ofss.pmts.service.accounting.IDeferAccounting` | `IDeferAccounting$Response deferAccounting(IDeferAccounting$Request)` | AccEntryPostingProcessor.lookupHandlerDoDeferAccounting (1) |
| `DERIVE_SPLIT_ACCOUNT_CHECK` | `com.ofss.pmts.dispatcher.IDeriveSplitAccountCheck` | `IDeriveSplitAccountCheck$Response deriveSplitAccountCheck(IDeriveSplitAccountCheck$Request)` | XBorderCommonTxnProcessor.lookupDeriveSplitAccountCheck (1) |
| `DO_SUPPRESS_ACCOUNTING` | `com.ofss.pmts.service.accounting.ISuppressAccounting` | `ISuppressAccounting$Response skipECA(ISuppressAccounting$Request)` | AccEntryPostingProcessor.lookupHandlerDoSkipAccounting (1) |
| `ECA_INTERSYS_BRIDGE_GL` | `com.ofss.pmts.service.accounting.IPopulateECASysBridgeGl` | `IPopulateECASysBridgeGl$Response populateECAInterSysGl(IPopulateECASysBridgeGl$Request)` | AccEntryPostingProcessor.lookupECASysBridgeGl (1) |
| `GEN_MSG_INVALID_ACCOUNT` | `com.ofss.pmts.app.msg101in.validator.IPain2GenForInvaidAccount` | `void pain2GenForInvalidAcc(IPain2GenForInvaidAccount$Request)` | Msg101InValidator.lookupGenInValidAcc (1) |
| `GET_EXT_ACCT_AND_BRN` | `com.ofss.pmts.service.accounting.IPopulateExternalAcctAndBrn` | `IPopulateExternalAcctAndBrn$Response populateExternalAcctAndBrn(IPopulateExternalAcctAndBrn$Request)` | AccountingProcessor.lookupHandlerForExternalAcctAndBranch (1) |
| `GST_ACCOUNTING_CUSTOM` | `com.ofss.pmts.service.accounting.IOverrideGLAccountForGstCustom` | `IOverrideGLAccountForGstCustom$Response overrideGlDetailsForGST(IOverrideGLAccountForGstCustom$Request)`<br>`IOverrideGLAccountForGstCustom$Response overrideTxnAmountForGST(IOverrideGLAccountForGstCustom$Request)` | AccountingProcessor.lookupGSTAccountingCustom (1) |
| `INWARD_ACC_RESOLUTION` | `com.ofss.pmts.service.xborder.accountResolution.IDrCrAccResolutionInward` | `IDrCrAccResolutionInward$Response debitCreditAccInward(IDrCrAccResolutionInward$Request)` | AccountResolutionService.lookupDebitCreditAccInward (1) |
| `MODIFY_ACCREQ_MSG` | `com.ofss.pmts.common.processor.IChangeAccountingMsg` | `IChangeAccountingMsg$Response changeRequestMsg(IChangeAccountingMsg$Request)` | DeferredAccountingProcessor.lookupChangeReqMsg (1) |
| `OUTWARD_ACC_RESOLUTION` | `com.ofss.pmts.service.xborder.accountResolution.IDrCrAccResolution` | `IDrCrAccResolution$Response debitCreditAcc(IDrCrAccResolution$Request)` | AccountResolutionService.lookupDebitCreditAcc (1) |
| `POPULATE_ACCOUNTING_ENTRIES` | `com.ofss.pmts.dispatcher.IPopulateAccountingDetails` | `IPopulateAccountingDetails$Response populateAccountingDetails(IPopulateAccountingDetails$Request)` | AbstractGenericWiresOutTxnProcessor.lookUpEnrichAccountingDetails (1) |
| `SKIP_ACC_VALIDATION` | `com.ofss.pmts.service.maintenance.service.IValidateAccount` | `IValidateAccount$Response skipAccountValidation(IValidateAccount$Request)` | AccountValidationService.lookupAccountValidation (6) |
| `TRNCODE_RULE_PARAM` | `com.ofss.pmts.service.accounting.IPopTxnCodeRuleParam` | `IPopTxnCodeRuleParam$Response populateTxnCodeRuleParams(IPopTxnCodeRuleParam$Request)` | AccEntryPostingProcessor.lookupTxnCodeRuleParam (1) |
| `VALIDATE_ACCOUNT` | `com.ofss.pmts.app.singlepayment.processor.IValidateAccountForMT` | `IValidateAccountForMT$Response doValidateAccount(IValidateAccountForMT$Request)` | AbstractSinglePaymentTxnProcessor.lookupValidateAccount (1) |
| `VIRTUAL_ACCOUNT_GENERIC_WIRES` | `com.ofss.pmts.dispatcher.IVirtualAccountDeriveGenericWires` | `IVirtualAccountDeriveGenericWires$Response VirtualAccountDeriveGenericWires(IVirtualAccountDeriveGenericWires$Request)` | IsoCBPRPacs008UploadProcessor.lookupVirtualAccountDeriveGenericWires (3) |
| `VIRTUAL_ACC_DERIVE` | `com.ofss.pmts.incomingSwift.processor.IVirtualAccountDeriveXborder` | `IVirtualAccountDeriveXborder$Response deriveVirtualAcc(XBorderOutTxnRequest)`<br>`IVirtualAccountDeriveXborder$Response deriveVirtualAcc(SinglePaymentTxnDto)` | Mt103InProcessor.lookupHandler (2) |

## Book transfer and common processing

| KEY | Interface | Methods | Called from |
|---|---|---|---|
| `BLOCK_AMT_BEFOREECA` | `com.ofss.pmts.app.booktransfer.processor.IBlockAmount` | `IBlockAmount$Response blockEca(IBlockAmount$Request)` | AchOutTxnProcessor.lookupHandlerBlockAmt (3) |
| `C2B_SKIP_TAX_FOR_BULK_BOOK` | `com.ofss.pmts.app.booktransfer.processor.IC2BSkipTaxForBulkBook` | `IC2BSkipTaxForBulkBook$Response customSkipTaxForBulkBook(IC2BSkipTaxForBulkBook$Request)` | AbstractBookTransferProcessor.customSkipTaxForBulkBook (1) |
| `CUSTOM_NARRATIVE` | `com.ofss.pmts.app.booktransfer.processor.IPopNarrative` | `IPopNarrative$Response populateNarrative(IPopNarrative$Request)` | AbstractBookTransferReversalProcessor.lookupNarrative (1) |
| `DEFAULT_BRN_CODE` | `com.ofss.pmts.app.booktransfer.processor.IDefaultBranchCode` | `IDefaultBranchCode$Response defaultBranchCode(IDefaultBranchCode$Request)` | AbstractAchCreditInTxnProcessor.lookupHandler (2) |
| `PRICING_RULE_PARAM` | `com.ofss.pmts.app.booktransfer.processor.IPopulatePricingRuleParam` | `IPopulatePricingRuleParam$Response populatePricingRuleParams(IPopulatePricingRuleParam$Request)` | AbstractAchCreditInTxnProcessor.lookupPricingRuleParam (16) |
| `SKIPACCOUNTING_QUEUE_MOVEMENT` | `com.ofss.pmts.app.booktransfer.processor.ISkipAccountingQueueMove` | `ISkipAccountingQueueMove$Response skipAccountingQueueMove(ISkipAccountingQueueMove$Request)` | AbstractBookTransferProcessor.lookupSkipAccountingQueueMove (8) |
| `SKIPAMT_CHECK_FVDATE` | `com.ofss.pmts.app.booktransfer.processor.ISkipAmtCheck` | `ISkipAmtCheck$Response skipAmtcheck(ISkipAmtCheck$Request)` | BookTransferHookProcessor.lookupSkipAmtcheck (1) |
| `SKIP_EXCEP_QUEUE_VAL` | `com.ofss.pmts.app.booktransfer.validator.impl.ISkipExceptionQueueVal` | `ISkipExceptionQueueVal$Response skipExceptionQueueVal(ISkipExceptionQueueVal$Request)` | BookTransferTxnValidator.lookupHandlerSkipExcepQueueVal (1) |
| `SKIP_PAIN002_GEN` | `com.ofss.pmts.app.booktransfer.processor.ISkipPain002Gen` | `ISkipPain002Gen$Response skipPain002Gen(ISkipPain002Gen$Request)` | MXHookProcessorService.lookupSkipPain002Gen (1) |

## Business override and XML services

| KEY | Interface | Methods | Called from |
|---|---|---|---|
| `ADDITIONAL_EDE` | `com.ofss.pmts.xml.entity.charge.IPopulateAdditionalEDEs` | `IPopulateAdditionalEDEs$Response getAdditionalEDEs(IPopulateAdditionalEDEs$Request)` | FCUBSChargeHelper.lookupHandlerForAdditionalEDEs (1) |
| `AUTH_LIMIT_VALIDATION` | `com.ofss.pmts.xml.fcubs.IAuthLimitValidation` | `IAuthLimitValidation$Response doAuthLimitValidation(IAuthLimitValidation$Request)` | AbstractAchCreditInTxnProcessor.checkAuthLimitStatus (21) |
| `BO_EXT_VALIDATION` | `com.ofss.pmts.xml.fcubs.IBOValidationHandler`<br>`com.ofss.pmts.xml.fcubs.IExtBOValdiationHandler` | `List<Message> validateBusinessRules(CommonSchemaPainDto)`<br>`List<Message> validateBusinessRulesFcust(GenericWiresOutDriverDto)`<br>`List<Message> validateBusinessRulesFcust(GenericWiresInDriverDto)`<br>`List<Message> validateBusinessRulesFcust(AchInTxn)` (+5) | AbstractAchCreditInTxnProcessor.doExternalValidation (5) |
| `BO_VALIDATION` | `com.ofss.pmts.xml.fcubs.IBOValidationHandler` | `List<Message> validateBusinessRules(CommonSchemaPainDto)`<br>`List<Message> validateBusinessRulesFcust(GenericWiresOutDriverDto)`<br>`List<Message> validateBusinessRulesFcust(GenericWiresInDriverDto)`<br>`List<Message> validateBusinessRulesFcust(AchInTxn)` (+3) | AbstractAchTxnProcessor.doExternalValidation (10) |
| `BO_VAL_FCUST` | `com.ofss.pmts.xml.fcubs.IBOValidationHandler` | `List<Message> validateBusinessRules(CommonSchemaPainDto)`<br>`List<Message> validateBusinessRulesFcust(GenericWiresOutDriverDto)`<br>`List<Message> validateBusinessRulesFcust(GenericWiresInDriverDto)`<br>`List<Message> validateBusinessRulesFcust(AchInTxn)` (+3) | AbstractAchInTxnProcessor.doExternalBOValidation (3) |
| `DEFAULT_SSI` | `com.ofss.pmts.xml.fcubs.ISsiEnrich` | `ISsiEnrich$Response getDefaultDetails(ISsiEnrich$Request)`<br>`ISsiEnrich$ResponseA getDefaultSsi(ISsiEnrich$RequestA)` | BrnOutSwifCctDriverKernel.lookupDefaultSsi (1) |
| `DERIVE_SENDER_RCVR` | `com.ofss.pmts.xml.fcubs.IDeriveSenderRcvr`<br>`com.ofss.pmts.process.incomingswift.DlyMsgIn` | `IDeriveSenderRcvr$Response deriveSenderReceiver(IDeriveSenderRcvr$Request)`<br>`String getRepairDesc()`<br>`void setRepairDesc(String)`<br>`String getSourceType()` (+195) | InSwiftCommonProcessor.commonFields (2) |
| `SSI_ENRICH_DEFAULT` | `com.ofss.pmts.xml.fcubs.ISsiEnrich` | `ISsiEnrich$Response getDefaultDetails(ISsiEnrich$Request)`<br>`ISsiEnrich$ResponseA getDefaultSsi(ISsiEnrich$RequestA)` | XBorderOutEnrichService.lookupHandlerSSIEnrich (1) |

## Charges, pricing, FX

| KEY | Interface | Methods | Called from |
|---|---|---|---|
| `FXRATEPICK_POPULATION_DOFX` | `com.ofss.pmts.service.fx.IPopulateRatePick` | `IPopulateRatePick$Response populateRatePick(IPopulateRatePick$Request)` | DoFxLimitCheckService.lookupHandlerFxRatePickCheck (1) |
| `FXRATE_POPULATION_DOFX` | `com.ofss.pmts.service.fx.IPopulateFxRate` | `IPopulateFxRate$Response populatexRate(IPopulateFxRate$Request)` | AbstractSinglePaymentTxnProcessor.lookupHandlerFxRateCheck (2) |
| `POPULATE_PRICE_DETAIL` | `com.ofss.pmts.service.price.ISetPricingAmtAndWaiver` | `ISetPricingAmtAndWaiver$Response populatePricingTaxAndWaiver(ISetPricingAmtAndWaiver$Request)` | PricingService.lookupPriceDetails (1) |
| `POPULATE_WAIVER_FLAG` | `com.ofss.pmts.service.price.ISetPricingAmtAndWaiver` | `ISetPricingAmtAndWaiver$Response populatePricingTaxAndWaiver(ISetPricingAmtAndWaiver$Request)` | XBorderInChargeService.lookupWaiverFlag (1) |
| `PRICING_CD_ON_RTRN_RSN_CD` | `com.ofss.pmts.app.pgin.processor.IPricingCodeRtrnRsnCdHandler` | `IPricingCodeRtrnRsnCdHandler$Response getPricingCode(IPricingCodeRtrnRsnCdHandler$Request)` | AbstractInClgReturnTxnProcessor.lookupHandler (2) |
| `REPAIR_CHARGE_SKIP` | `com.ofss.pmts.service.price.IRepairChargeSkipService` | `boolean skipRepairCharge(IRepairChargeSkipService$Request)`<br>`IRepairChargeSkipService$Response modifyRepairCharge(IRepairChargeSkipService$Request)` | PricingService.lookupHandler (1) |
| `RULE_PRICING_SKIP` | `com.ofss.pmts.service.price.IRepairChargeSkipService` | `boolean skipRepairCharge(IRepairChargeSkipService$Request)`<br>`IRepairChargeSkipService$Response modifyRepairCharge(IRepairChargeSkipService$Request)` | RuleBasedPricingService.lookupHandler (1) |
| `SPREADRATE_CHARGE_POPULATION` | `com.ofss.pmts.service.price.IPopulateCustSpreadOnCharge` | `IPopulateCustSpreadOnCharge$Response populatexRate(IPopulateCustSpreadOnCharge$Request)` | RuleBasedPricingService.lookupHandlerCustRateCheck (1) |

## Clearing (pg in/out)

| KEY | Interface | Methods | Called from |
|---|---|---|---|
| `CHARGE_ACC` | `com.ofss.pmts.app.pgin.processor.IClgInReturnChgAccProcessor` | `boolean doReturnChargeAccounting(InClgReturnTxn, List<Message>, RequestProfile)`<br>`boolean doReturnChargeAccounting(OutClgRtnTxn, List<Message>, RequestProfile)` | AbstractInClgReturnTxnProcessor.getCustomClass (2) |
| `CLG_RETURN_PROCESSOR_HOOK` | `com.ofss.pmts.app.pgin.processor.IInClgReturnTxnProcessorCustom` | `IInClgReturnTxnProcessorCustom$Response skipAccDoneValidation(IInClgReturnTxnProcessorCustom$Request)` | AbstractInClgReturnTxnProcessor.lookUpSkipAccDoneValidation (1) |
| `INSTRUMENT_EXPIRY` | `com.ofss.pmts.app.pgin.validator.IInClgTxnValidatorCustom` | `boolean isInstrumentExpired(InClgTxn)`<br>`boolean isSkipIssueDateValidation(InClgTxn)`<br>`List<Message> validateMod9(InClgTxn)`<br>`List<Message> validateStopPay(InClgTxn)` (+3) | InClgTxnValidator.initTxnValidatorCustom (1) |
| `POSITIVE_PAY_DEF_RECON` | `com.ofss.pmts.app.pgin.validator.IInClgPositivePayTxnValidatorCustom` | `HashMap<String, String> isDeferRecon(InClgTxn)`<br>`boolean isUnreconAvail(PositivePayTxn)` | InClgTxnValidator.isDeferRecon (2) |
| `SKIP_IN_CLG_REV_ACCOUNTING` | `com.ofss.pmts.app.pgin.processor.IInClgReturnHook` | `IInClgReturnHook$Response inClgSkipRevAccounting()`<br>`IInClgReturnHook$Response inClgCheckUnreconcileEntry(InClgReturnTxn)` | AbstractInClgReturnTxnProcessor.skiplookupHandler (1) |

## Cross-border (SWIFT MT / MX)

| KEY | Interface | Methods | Called from |
|---|---|---|---|
| `AUTO_COVER_MATCH` | `com.ofss.pmts.app.xborder.service.ICustomAutoCoverMatch` | `Boolean doCustomAutoCoverMatchValidation(ICustomAutoCoverMatch$Request)` | XBorderOutSwiftService.lookupAutoCoverMatch (1) |
| `BIC_CUTOFF_CHECK` | `com.ofss.pmts.app.xborder.service.IBicCutOffHandler` | `IBicCutOffHandler$Response cutOffCheckRequired(IBicCutOffHandler$Request)` | AbstractXborderOutTxnProcessor.cutOffCheckRequired (1) |
| `BO_EXT_VAL_FCUST` | `com.ofss.pmts.app.xborder.service.IStoppageBOValdiationHandler` | `IExtBOValdiationHandler$Response validateStoppageBO(SwiftInTxn)` | XBorderOutSwiftService.doExternalBOValidation (1) |
| `C2B_SKIP_TAX_FOR_BULK_XBORDER` | `com.ofss.pmts.app.xborder.service.IC2BSkipTaxForBulkXBorder` | `IC2BSkipTaxForBulkXBorder$Response customSkipTaxForBulkXBorder(IC2BSkipTaxForBulkXBorder$Request)` | XBorderOutAccountingService.customSkipTaxForBulkXBorder (1) |
| `CALCULATE_CSM` | `com.ofss.pmts.app.xborder.service.IPopulateCsmValue` | `IPopulateCsmValue$Response populateCsmValue(IPopulateCsmValue$Request)` | XBorderOutChargeService.lookupPopCsmValue (1) |
| `CAL_LCY_AMOUNT` | `com.ofss.pmts.app.xborder.assembler.IPopLcyAmt` | `IPopLcyAmt$Response populateLcyEquivalent(IPopLcyAmt$Request)` | XBorderOutTxnDetailAssembler.lookupLcyCalParam (1) |
| `CCYCORRESP_RULE_PARAM` | `com.ofss.pmts.app.xborder.service.ICcyCorrespRuleParam` | `ICcyCorrespRuleParam$Response populateCcyCorresp(ICcyCorrespRuleParam$Request)` | XBorderOutRepairService.lookupCCyCorrRuleParam (1) |
| `CCY_CORRESP_RULE` | `com.ofss.pmts.app.xborder.service.ICcyCorrespondentRule` | `Map<String, String> populateCcyCorresp(XborderOutTxn)` | XBorderOutRepairService.lookupCcyCorrespRuleParam (1) |
| `CHANGE_PRICE_DETAILS` | `com.ofss.pmts.app.xborder.service.IPopPriceExchRate` | `IPopPriceExchRate$Response popPriceExchRate(IPopPriceExchRate$Request)` | AbstractInstrumentIssueTxnProcessor.lookupChgPrice (10) |
| `CHARGE_ACCCCY_COMPONENT` | `com.ofss.pmts.app.xborderin.service.IChangeChargeDtlsByComponent` | `IChangeChargeDtlsByComponent$Response changeChargeDtls(IChangeChargeDtlsByComponent$Request)` | XBorderInAccountingService.lookupChangeChargeDtls (1) |
| `CHARGE_AC_DETAILS` | `com.ofss.pmts.app.xborder.service.IPopulateChrgAcDet` | `IPopulateChrgAcDet$Response populatechargeAccDetails(IPopulateChrgAcDet$Request)` | AbstractAchDebitOutTxnProcessor.lookupChargeAcDetails (10) |
| `COVER_MATCH` | `com.ofss.pmts.app.xborder.service.ICoverMatchHandler` | `ICoverMatchHandler$Response stpValidation(ICoverMatchHandler$Request)` | XBorderOutSwiftService.coverMatchHandler (1) |
| `COV_IBAN_VALIDATION` | `com.ofss.pmts.app.xborder.service.ICovIBANValidation` | `ICovIBANValidation$Response validation(ICovIBANValidation$Request)` | XBorderOutRepairService.lookUpHandlerCOV (1) |
| `CR_ACC_DETAILS` | `com.ofss.pmts.app.xborder.validator.IPopCrAccDetails` | `IPopCrAccDetails$Response populateCrAccDetails(IPopCrAccDetails$Request)` | XBorderOutTxnPartyValidator.lookUpHandlerPopCrAccDetails (1) |
| `CUSTOM_CREDIT_TO_GL` | `com.ofss.pmts.app.xborderin.validator.ICustomCreditToGL` | `ICustomCreditToGL$Response getCustomCreditToGL(ICustomCreditToGL$Request)` | BrnInTxnKernel.lookupCustomCreditToGL (3) |
| `CUSTOM_VALIDATOR` | `com.ofss.pmts.app.xborder.validator.ICustomValidator` | `ICustomValidator$Response executeCustomValidator(ICustomValidator$RequestX)`<br>`ICustomValidator$Response executeCustomValidator(ICustomValidator$RequestB)`<br>`ICustomValidator$Response executeCustomValidator(ICustomValidator$RequestG)` | AbstractBookTransferProcessor.lookupCustomValidator (3) |
| `DEBITACCOUNTGL_CHECK_REQD` | `com.ofss.pmts.app.xborderin.processor.IDebitAccGlHandler` | `IDebitAccGlHandler$Response debitAccGlCheck(IDebitAccGlHandler$Request)` | BaseXborderTxnProcessor.lookupHandlerExtAccCheck (1) |
| `DERIVE_CHARGE_WHOM` | `com.ofss.pmts.app.xborder.service.IDeriveChargeWhom` | `IDeriveChargeWhom$Response deriveChargeWhom(IDeriveChargeWhom$Request)` | XBorderCommonTxnProcessor.lookupHandlerChargeWhom (1) |
| `DR_ACC_INCOMING` | `com.ofss.pmts.app.xborder.processor.IDefaultNetworkAccount` | `IDefaultNetworkAccount$Response populateAccountDetails(IDefaultNetworkAccount$Request)` | Mt103InProcessor.lookUpHandlerPopAccDetails (1) |
| `ECA_BLOCK_CREATION` | `com.ofss.pmts.app.xborder.processor.IBlockAmountFcust` | `IBlockAmountFcust$Response blockEca(IBlockAmountFcust$Request)` | AchOutTxnProcessor.lookupBlockAmtFcust (4) |
| `ECA_BLOCK_RELEASE` | `com.ofss.pmts.app.xborder.processor.IReleaseBlockFcust` | `IReleaseBlockFcust$Response releaseBlock(IReleaseBlockFcust$Request)` | XBorderOutTxnProcessor.lookupGetEcaDetailsFcust (1) |
| `FETCH_NETWORK_BY_REFERENCE` | `com.ofss.pmts.app.xborder.service.INetworkCodeByReference` | `INetworkCodeByReference$Response fetchNetworkCodeByReference(INetworkCodeByReference$Request)` | XBorderOutSwiftService.lookupNetworkCodeByReference (1) |
| `GEN_GPI_CONFIRMATION` | `com.ofss.pmts.app.xborder.processor.IGenerateGPIConfirm` | `IGenerateGPIConfirm$Response populateGpiConfirm(IGenerateGPIConfirm$Request)` | AbstractXborderOutTxnProcessor.lookupGenGpiConfirmation (1) |
| `GET_NONSTP_ALLOWED` | `com.ofss.pmts.app.xborder.service.INonStpTransactionAllowedHandler` | `INonStpTransactionAllowedHandler$Response getNonStpRuleParam(INonStpTransactionAllowedHandler$Request)` | NeftOutTxnProcessor.getNonStpallowedHandler (2) |
| `LCY_AMT_DERIVATION` | `com.ofss.pmts.app.xborder.service.IAccountingLcyAmt` | `IAccountingLcyAmt$Response deriveLCYAmount(IAccountingLcyAmt$Request)` | AbstractGenericWiresOutTxnProcessor.lookUpHandler (2) |
| `MIDRATE_POPULATION` | `com.ofss.pmts.app.xborder.validator.IRatePopulation` | `IRatePopulation$Response populateMidRate(IRatePopulation$Request)` | AbstractInClgTxnProcessor.lookupHandlerRateCheck (4) |
| `MODIFY_DATES` | `com.ofss.pmts.app.xborder.validator.IModifyDates` | `IModifyDates$Response modifyDates(IModifyDates$Request)` | AbstractGenericWiresInTxnProcessor.lookupModifyDates (18) |
| `MT192_RECALL_REQ` | `com.ofss.pmts.app.xborderin.processor.IMsg192InRecallReqTxn` | `void cancelTxn101WithIncoming192req(IMsg192InRecallReqTxn$Request)` | XborderInRecallReqTxnProcessor.lookupHandlerForMsg192InRecallReqTxn (1) |
| `NONSTP_KEY` | `com.ofss.pmts.app.xborder.service.INonStpHandlerService` | `boolean doValidateNonStp(XborderOutTxn)`<br>`boolean doValidateNonStp(BookTransferTxn)`<br>`boolean doValidateNonStp(FwOutTxn)`<br>`boolean doValidateNonStp(FwInTxnDto)` (+20) | AbstractAchCreditInTxnProcessor.nonStpLookupHandler (25) |
| `NONSTP_RULE_PARAM` | `com.ofss.pmts.app.xborder.service.INonStpPopulateRuleParamService` | `Map<String, String> doValidateNonStp(XborderOutTxn)`<br>`Map<String, String> doValidateNonStp(BookTransferTxn)`<br>`Map<String, String> doValidateNonStp(FwOutTxn)`<br>`Map<String, String> doValidateNonStp(FwInTxnDto)` (+19) | AbstractAchInTxnProcessor.doValidateNonStp (10) |
| `OUTRIGHT_REJECT` | `com.ofss.pmts.app.xborder.service.IOutRightRejectService` | `IOutRightRejectService$Response doCustomValidation(IOutRightRejectService$Request)` | XBorderOutValidationService.isCustomOutRightReject (1) |
| `PBOUTENRICHVAL` | `com.ofss.pmts.app.xborder.validator.IBookTxnValidator` | `void auxillaryValidation(RequestProfile, IPMDto)` | BookTransferTxnValidator.lookupBenValidation (1) |
| `POPBIC_CUTOFF_OUTBOUND` | `com.ofss.pmts.app.xborder.validator.IPopBicCutOffOutbound` | `IPopBicCutOffOutbound$Response popOutboundBicCutOff(IPopBicCutOffOutbound$Request)` | XborderOutTxnValidator.lookupBicCutOffCheck (1) |
| `POPULATEGPI_AND_UETR` | `com.ofss.pmts.app.xborder.processor.IPopulateGpiConfirmAndUetr` | `IPopulateGpiConfirmAndUetr$Response populateGpiConfirmUetr(IPopulateGpiConfirmAndUetr$Request)` | XBorderCommonTxnProcessor.lookupGPIandUETR (1) |
| `POPULATE_BENEFICIARY` | `com.ofss.pmts.app.xborder.service.IPopulateBeneficiary` | `IPopulateBeneficiary$Response populateBeneficiaryDetails(IPopulateBeneficiary$Request)` | XBorderOutValidationService.setCustomBeneficiary (1) |
| `POPULATE_CCY_MT191` | `com.ofss.pmts.app.xborderin.service.IPopulateMt191` | `IPopulateMt191$Response populateCcyDetailsSwift(IPopulateMt191$Request)` | XBorderInAccountingService.lookupName (1) |
| `POPULATE_DRACC_DETAILS` | `com.ofss.pmts.app.xborder.processor.IDefaultNetworkAccount` | `IDefaultNetworkAccount$Response populateAccountDetails(IDefaultNetworkAccount$Request)` | XBorderCommonStpReleaseProcessor.lookUpHandlerPopAccDetails (1) |
| `POPULATE_MX_CCY_MT191` | `com.ofss.pmts.app.xborderin.service.IPopulateMt191` | `IPopulateMt191$Response populateCcyDetailsSwift(IPopulateMt191$Request)` | AbstractGenericWiresInTxnProcessor.lookupName (1) |
| `POPULATE_NETWORK_RULES` | `com.ofss.pmts.app.xborder.processor.IPopulateNetworkRulesHandler` | `IPopulateNetworkRulesHandler$Response populateNetworkRules(IPopulateNetworkRulesHandler$Request)` | AbstractAchCreditInTxnProcessor.lookupHandlerExtAccCheck (12) |
| `POPULATE_SNDR_RCVR` | `com.ofss.pmts.app.xborder.processor.IPopulateSndrToRcvrInfo` | `IPopulateSndrToRcvrInfo$Response populateSndrToRcvrInfo(IPopulateSndrToRcvrInfo$Request)` | XBorderCommonTxnProcessor.lookUpHandlerPopulateSndrRcvr (1) |
| `PROCESS_CUSTOM_QUEUE` | `com.ofss.pmts.app.xborder.service.ICustomQueueService` | `ICustomQueueService$Response process(ICustomQueueService$Request)` | CustomQueueService.lookupCustomQueueParam (1) |
| `PXINENRICHVAL` | `com.ofss.pmts.app.xborder.validator.IXborderInTxnValidator` | `void auxillaryValidation(RequestProfile, IPMDto)` | XBorderInTxnValidator.lookupBenValidation (1) |
| `PXOUTENRICHVAL` | `com.ofss.pmts.app.xborder.validator.IXborderOutTxnValidator` | `void auxillaryValidation(RequestProfile, IPMDto)` | XborderOutTxnValidator.lookupBenValidation (1) |
| `REPAIR_VALIDATION_AWI` | `com.ofss.pmts.app.xborder.service.IRepairHandler` | `IRepairHandler$Response moveToRepair(IRepairHandler$Request)` | XBorderOutRepairService.doCustomRepairForAWI (1) |
| `ROUTING_RULE_PARAM` | `com.ofss.pmts.app.xborder.service.IPopulateRoutingRuleParam` | `IPopulateRoutingRuleParam$Response populateRoutingRuleParams(IPopulateRoutingRuleParam$Request)` | AbstractC2BHybridJob3Processor.lookupRoutingRuleParam (7) |
| `RTGS_SKIP_VAL` | `com.ofss.pmts.app.xborder.validator.IRtgsSkipValidationService` | `IRtgsSkipValidationService$Response skipValidation(IRtgsSkipValidationService$Request)` | XBorderInTxnScreenValidator.lookupHandler (4) |
| `SEND_TXN_ALERT` | `com.ofss.pmts.app.xborder.service.ITxnAlert` | `void txnAlert(ITxnAlert$Request)` | BookTransferHookProcessor.lookupTxnAlert (2) |
| `SETTLMNT_ACCT_IBAN` | `com.ofss.pmts.app.xborder.service.ISettlAcctIBANPopulationService` | `SettlAcctIBANPopulation$Response populateIban(SettlAcctIBANPopulation$Request)` | AbstractGenericWiresOutTxnProcessor.settlAcctIBANPopulationServiceLookup (1) |
| `SET_CUSTOM_COMP_MIS1` | `com.ofss.pmts.app.xborderin.service.ICustomCompMis1` | `ICustomCompMis1$Response customCompMis(ICustomCompMis1$Request)` | XBorderInRepairService.lookupHandlerCustomCompMis1 (1) |
| `SET_CUSTOM_OUT_COMP_MIS1` | `com.ofss.pmts.app.xborder.service.ICustomOutCompMis1` | `ICustomOutCompMis1$Response customCompMis(ICustomOutCompMis1$Request)` | XBorderOutRepairService.lookupHandlerCustomCompMis1 (1) |
| `SKIP_ECA_CHECK` | `com.ofss.pmts.app.xborder.service.ISkipECA` | `ISkipECA$Response skipECA(ISkipECA$Request)` | XBorderOutECAService.lookupHandlerDoSkipECA (1) |
| `STP_RULE_PARAM` | `com.ofss.pmts.app.xborder.service.IStpPopulateRuleParam` | `Map<String, String> populateStpRuleParam(SwiftInTxn)`<br>`Map<String, String> populateStpRuleParam(GenericWiresInDriverDto)` | AbstractGenericWiresCommonTxnProcessor.stpPopulateRuleParamLookupHandler (3) |
| `TXN_REF_GENERATE` | `com.ofss.pmts.app.xborder.service.ITxnRefGenerationService` | `ITxnRefGenerationService$Response generateTxnRef(XBorderOutTxnRequest, String)`<br>`ITxnRefGenerationService$Response generateTxnRefforChargeClaim(XBorderOutTxnRequest, String)`<br>`ITxnRefGenerationService$Response generateTxnRef(ITxnRefGenerationService$Request)`<br>`ITxnRefGenerationService$Response generateTxnRef(SinglePaymentTxnDto, String)` (+2) | AbstractChargeClaimInTxnProcessor.lookupHandler (5) |
| `VALIDATE_PAYMENT_CHAIN` | `com.ofss.pmts.app.xborder.service.IDoValidatePaymentChain` | `IDoValidatePaymentChain$Response validatePaymentchain(IDoValidatePaymentChain$Request)` | XBorderOutRepairService.lookupValidatePaymentChain (1) |
| `VERIFY_RULE_PARAM` | `com.ofss.pmts.app.xborder.service.IVerificationRuleParamService` | `Map<String, String> populateVerificationRuleParam(XborderOutTxn)` | AbstractXborderOutTxnProcessor.verificationRuleParamLookupHandler (1) |

## Dates and cut-offs

| KEY | Interface | Methods | Called from |
|---|---|---|---|
| `ACH_ACTIVATION_DATE_POP` | `com.ofss.pmts.service.date.IAchActivationDatePopulator` | `IAchActivationDatePopulator$Response getAchActivationDate(IAchActivationDatePopulator$Request)` | CommonAchValueDateOutService.lookupAchNetworkCutoffDateTimeParam (1) |
| `DERIVE_FLOAT_DAYS` | `com.ofss.pmts.service.date.IDeriveFloatDays` | `IDeriveFloatDays$Response deriveFloatDays(IDeriveFloatDays$Request)` | ValueDateOutService.lookupFloatDays (1) |
| `DRCCY_CHECK_REQD` | `com.ofss.pmts.service.date.IDebitHolidayCheckService` | `IDebitHolidayCheckService$Response isSkipDebitHolidayCheck(IDebitHolidayCheckService$Request)` | ValueDateOutService.isSkipHolidayServiceLookupHandler (1) |
| `NEXT_EXECUTION_DATE` | `com.ofss.pmts.job.ISetAutoJobDate` | `ISetAutoJobDate$Response setAutoJobDate(ISetAutoJobDate$Request)` | AutoJobHostSchedulerBean.lookupHoliCheck (1) |
| `OUT_CLG_DERIVE_DATES` | `com.ofss.pmts.app.pgout.validator.IOutClgDateDerivation` | `IOutClgDateDerivation$Response deriveDates(IOutClgDateDerivation$Request)`<br>`IOutClgDateDerivation$Response reDeriveFloatDates(IOutClgDateDerivation$Request)` | OutClgTxnValidator.lookupHandler (1) |
| `OVERRIDE_DR_CR_VALUE_DATES` | `com.ofss.pmts.service.date.IOverrideDrCrValueDates` | `IOverrideDrCrValueDates$Response doOverride(IOverrideDrCrValueDates$Request)` | BrnAchCtInTxnKernel.lookupOverrideDrCrValueDates (1) |
| `SKIP_CCY_HOLIDAY_CHECK` | `com.ofss.pmts.service.date.ISkipCcyHolidayCheck` | `ISkipCcyHolidayCheck$Response isSkipCcyHolidayCheck(ISkipCcyHolidayCheck$Request)` | ValueDateInService.lookUpHandlerSkipCcyHolidayCheck (2) |
| `SKIP_REDERIVE_CCY_HOLIDAY_CHECK` | `com.ofss.pmts.service.date.ISkipRederiveActivationDate` | `ISkipRederiveActivationDate$Response isSkipRederiveActivationDateCheck(ISkipRederiveActivationDate$Request)` | ValueDateInService.lookUpHandlerSkipRederiveCcyHolidayCheck (2) |

## Direct debits

| KEY | Interface | Methods | Called from |
|---|---|---|---|
| `CUSTOMER_DETAIL_CUSTOM` | `com.ofss.pmts.app.ddin.assembler.ICustomerDetailsCustom` | `ICustomerDetailsCustom$Response fetchCustomerDetails(ICustomerDetailsCustom$Request)` | DirectDebitInTxnAssembler.lookupHandlerPacs004Return (1) |
| `EAC_FUND_CHECK_UI` | `com.ofss.pmts.app.ddout.processor.IEacFundCheckUICustom` | `IEacFundCheckUICustom$Response eacFundCheckUI(IEacFundCheckUICustom$Request)` | DirectDebitOutTxnProcessor.lookupHandlerEcaDetails (1) |

## ECA (account / funds checks)

| KEY | Interface | Methods | Called from |
|---|---|---|---|
| `DEFAULT_CUST_IDENTIFIER` | `com.ofss.pmts.service.eca.IBeneInquiryService` | `IBeneInquiryService$Response fetchBeneficiary(IBeneInquiryService$Request)` | AccountInquiryService.lookupHandler (1) |
| `DERIVE_ECA_SERVICE` | `com.ofss.pmts.service.eca.ISetECAService` | `ISetECAService$Response deriveECAService(ISetECAService$Request)` | DoEcaService.lookupderiveECAService (1) |
| `EAC_FND_CHK_RESPONSE` | `com.ofss.pmts.handler.IEacFundCheckResponse` | `IEacFundCheckResponse$Response eacFundCheckResponse(IEacFundCheckResponse$Request)` | EcaResponseHandler.lookupHandlerEcaDetails (1) |
| `ECA_FORCE_BLOCK` | `com.ofss.pmts.service.eca.IEcaForceBlockHandler` | `boolean evaluateForceBlock(EcaRequest, EcaResponse, EcaQueue)` | DoEcaService.initForceBlockHandler (1) |
| `ECA_GL_NOSTRO_VALIDATION` | `com.ofss.pmts.service.eca.IEcaGLValidator` | `IEcaGLValidator$Response ecaCheckForGL(IEcaGLValidator$Request)` | DoEcaService.lookupCustomValidator (1) |
| `ECA_REST` | `com.ofss.pmts.service.eca.IEcaRestHandler` | `String executeRestServices(EcaSystem, EcaRequest, String, Long)` | EcaAdapter.lookupRestHandler (1) |
| `ENRICH_ECA_DTLS` | `com.ofss.pmts.dispatcher.IEnrichEcaDetails` | `IEnrichEcaDetails$Response enrichEcaDetails(IEnrichEcaDetails$Request)` | AbstractGenericWiresOutTxnProcessor.lookupHandlerEcaDetails (1) |
| `POP_QUEUE_ACTION` | `com.ofss.pmts.service.eca.IPopQueueAction` | `IPopQueueAction$Response populateQueueAction(IPopQueueAction$Request)` | AccEntryPostingProcessor.lookupQueueAction (5) |
| `SAVE_ECA_SYNC_TXN_GW_VAL_MOD` | `com.ofss.pmts.service.eca.IModSaveEcaSyncTxnGwValue` | `IModSaveEcaSyncTxnGwValue$Response getModSaveEcaSyncTxnGwValue(IModSaveEcaSyncTxnGwValue$Request)` | DoEcaService.lookupHandlerModSaveEcaSyncTxnGwVal (1) |
| `SKIP_CUST_NO_VALIDATION` | `com.ofss.pmts.service.eca.ISkipCustNoValidation` | `ISkipCustNoValidation$Response skipCustNo(ISkipCustNoValidation$Request)` | DoEcaService.lookupHandler (1) |
| `SKIP_ECA_CHECK_COMMON` | `com.ofss.pmts.service.eca.ISkipECACommon` | `ISkipECACommon$Response skipECACommon(ISkipECACommon$Request)` | DoEcaService.lookupHandlerDoSkipECACommon (1) |

## Generic wires (ISO 20022)

| KEY | Interface | Methods | Called from |
|---|---|---|---|
| `AUTO_RETURN_PROCESS` | `com.ofss.pmts.app.genericwiresin.processor.IAutoReturnProcess` | `IAutoReturnProcess$Response processReturn(IAutoReturnProcess$Request)` | GenericWiresInCancelRequestNewProcessor.lookUpHandler (1) |
| `CAMT029_XSDSCHEMA_VALIDATOR` | `com.ofss.pmts.genericwires.validator.xsdschema.camt029.IGenericWiresCamt029XSDSchemaValidator` | `List<Message> executeValidators(GenericwiresOutCancelResponseDriverDto)` | GenericWiresCamt029XSDSchemaValidator.getValidator (1) |
| `CAMT056_XSDSCHEMA_VALIDATOR` | `com.ofss.pmts.genericwires.validator.xsdschema.camt056.IGenericWiresCamt056XSDSchemaValidator` | `List<Message> executeValidators(GenericWiresOutCancelTxnDriverDto)` | GenericWiresCamt056XSDSchemaValidator.getValidator (1) |
| `CHANGE_CDTRACC_DETAILS` | `com.ofss.pmts.genericwires.message.processor.IChangeCdtracIban` | `IChangeCdtracIban$Response creditorAccIban(IChangeCdtracIban$Request)` | IsoBasePacs008UploadProcessor.lookupHandlerCdtrAcc (2) |
| `CHANGE_ISOCDTRACC_DETAILS` | `com.ofss.pmts.genericwires.message.processor.IChangeCreditorAccDtls` | `IChangeCreditorAccDtls$Response creditorAccIban(IChangeCreditorAccDtls$Request)` | IsoCBPRPacs008UploadProcessor.lookupHandlerCdtrAcc (1) |
| `CUSTOM_ISO_MSGS` | `com.ofss.pmts.genericwires.message.processor.IsoCustomXMLMsg` | `IsoCustomXMLMsg$Response customIsoXmlMsg(IsoCustomXMLMsg$Request)` | IsoMessageProcessor.lookupCustIsoXmlMsg (1) |
| `CUSTOM_PAIN_MESSAGES` | `com.ofss.pmts.genericwires.message.processor.IPopCustomPainMsg` | `IPopCustomPainMsg$Response populateCustomPainMsg(IPopCustomPainMsg$Request)` | CBPRPain001UploadProcessor.lookupHandlerCustPainMsg (1) |
| `DERIVE_RELEASE_DATE` | `com.ofss.pmts.genericwires.message.processor.IDeriveReleaseDateService` | `IDeriveReleaseDateService$Response doDeriveReleaseDate(IDeriveReleaseDateService$Request)` | IsoMessageProcessor.lookupDeriveReleaseDate (1) |
| `DRIVEMESSAGE_TYPES` | `com.ofss.pmts.genericwires.message.processor.IDriveMessageTypes` | `IDriveMessageTypes$Response popDriveMessageTypes(IDriveMessageTypes$Request)` | IsoApplicationHeaderProcesssor.lookupHandlerPopDriveMessageTypes (1) |
| `DRIVE_IN_PROCESSOR` | `com.ofss.pmts.app.genericwiresout.processor.IDriveInProcessor` | `IDriveInProcessor$Response DriveInProcessor(IDriveInProcessor$Request)` | AbstractGenericWiresInReportTxnProcessor.lookupHandlerPopDriveInProcessor (1) |
| `DRIVE_OUT_PROCESSOR` | `com.ofss.pmts.genericwires.message.bean.IDriveOutProcessor` | `IDriveOutProcessor$Response DriveOutProcessor(IDriveOutProcessor$Request)` | IsoMessageQueueProcessorBean.lookupHandlerPopDriveOutProcessor (1) |
| `DUP_CHECK_GENWIRESIN` | `com.ofss.pmts.genericwires.message.processor.IDupCheckGenericWires` | `boolean doDupCheckReq(IDupCheckGenericWires$Request)` | GenericWiresCommonBOProcessor.deriveDupCheckClass (1) |
| `ENRICH_CBPR_PAIN001_CDTR_DTLS` | `com.ofss.pmts.genericwires.message.processor.ICBPRPain001CdtrEnrich` | `ICBPRPain001CdtrEnrich$Response enrichCBPRPain001Cdtr(ICBPRPain001CdtrEnrich$Request)` | CBPRPain001UploadProcessor.lookupEnrichCBPRPain001Cdtr (1) |
| `EXC_AMT_RECALC` | `com.ofss.pmts.app.genericwiresout.processor.ICalcExchangeRate` | `ICalcExchangeRate$Response overrideAmntCalc(ICalcExchangeRate$Request)` | GenericWiresOutSCAuthTxnProcessor.lookUpAmtReCalcHandler (1) |
| `GENERICWIRES_ISO_MSGS` | `com.ofss.pmts.genericwires.message.processor.IGenericWiresIsoMsgs` | `IGenericWiresIsoMsgs$Response populateBic(IGenericWiresIsoMsgs$Request)` | IsoMessageProcessingUtil.lookupMxBic (1) |
| `GENERICWIRES_OUT_BANK_TRANSFER_AUX_VALIDATION` | `com.ofss.pmts.app.genericwiresout.validator.IGenericWiresOutTxnAuxValidator` | `void auxillaryValidation(RequestProfile, IPMDto)` | GenericWiresOutTxnValidator.lookupAuxillaryValidation (1) |
| `MODIFY_PACS004` | `com.ofss.pmts.app.genericwiresout.processor.IModifyPacs004Return` | `IModifyPacs004Return$Response modifyPacs004Return(IModifyPacs004Return$Request)`<br>`IModifyPacs004Return$Response modifyPacs004ReturnAccounting(IModifyPacs004Return$Request)` | AbstractGenericWiresInReturnTxnProcessor.lookupModifyPacs004 (1) |
| `MX_CHK_SUPPRESS_FLAG` | `com.ofss.pmts.app.genericwiresin.service.IISOConformationResponse` | `IISOConformationResponse$Response checkMXSuppressFlag(IISOConformationResponse$Request)` | AbstractGenericWiresInTxnProcessor.lookupHandlerMXDetails (2) |
| `MX_POPULATE_ORD_CUST` | `com.ofss.pmts.app.genericwiresout.validator.impl.IGenericWiresOutValidator` | `IGenericWiresOutValidator$Response populateDbtrAddress(IGenericWiresOutValidator$Request)` | GenericWiresOutTxnValidator.lookupHandlerGenericWiresOutValidator (1) |
| `OUTWARD_ACC_RES_MX` | `com.ofss.pmts.app.genericwiresout.processor.IDrCrAccResolutionMX` | `IDrCrAccResolutionMX$Response debitCreditAccForMX(IDrCrAccResolutionMX$Request)` | AbstractGenericWiresOutTxnProcessor.lookupDebitCreditAccMX (1) |
| `OVERRIDE_ERROR_MESSAGE` | `com.ofss.pmts.genericwires.validator.ICustomIsoCBPRPacs008Validator` | `ICustomIsoCBPRPacs008Validator$Response getOverrideMessage(ICustomIsoCBPRPacs008Validator$Request)` | IsoCBPRPacs008Validator.lookupOverrideMessage (1) |
| `PACS004_SKIP_STP_PROCESSING` | `com.ofss.pmts.genericwires.message.processor.IPacs004SkipStpProcessing` | `IPacs004SkipStpProcessing$Response skipPac004Processing(IPacs004SkipStpProcessing$Request)` | IsoBasePacs004UploadProcessor.lookupPacs004Handler (2) |
| `PACS004_XSDSCHEMA_VALIDATOR` | `com.ofss.pmts.genericwires.validator.xsdschema.pacs004.IGenericWiresPacs004XSDSchemaValidator` | `List<Message> executeValidators(GenericWiresOutReturnTxnDriverDto)` | GenericWiresPacs004XSDSchemaValidator.getValidator (1) |
| `PACS008_XSDSCHEMA_VALIDATOR` | `com.ofss.pmts.genericwires.validator.xsdschema.pacs008.IGenericWiresPacs008XSDSchemaValidator` | `List<Message> executeValidators(GenericWiresOutDriverDto)` | GenericWiresPacs008XSDSchemaValidator.getValidator (1) |
| `PACS009_XSDSCHEMA_VALIDATOR` | `com.ofss.pmts.genericwires.validator.xsdschema.pacs009.IGenericWiresPacs009XSDSchemaValidator` | `List<Message> executeValidators(GenericWiresOutDriverDto)` | GenericWiresPacs009XSDSchemaValidator.getValidator (1) |
| `PARSE_GENERIC_WIRESISO_CAMT054` | `com.ofss.pmts.genericwires.message.processor.IParseGenericWiresISOCamt054` | `IParseGenericWiresISOCamt054$Response parseGenericWiresISOCamt054(IParseGenericWiresISOCamt054$Request)` | IsoTarget2Camt054UploadProcessor.lookupParseKey (1) |
| `PARSE_GENERIC_WIRESISO_HEADER` | `com.ofss.pmts.genericwires.message.processor.IParseGenWiresIsoAppHeader` | `IParseGenWiresIsoAppHeader$Response parseApplicationHeader(IParseGenWiresIsoAppHeader$Request)` | IsoApplicationHeaderProcesssor.lookupHandlerParseISOHeaderDtls (1) |
| `PARSE_GENERIC_WIRESISO_PACS002` | `com.ofss.pmts.genericwires.message.processor.IParseGenericWiresISOPacs002` | `IParseGenericWiresISOPacs002$Response parseGenericWiresISOPacs002(IParseGenericWiresISOPacs002$Request)` | IsoCBPRPacs002UploadProcessor.lookupParseKey (1) |
| `PARSE_GENERIC_WIRESISO_PACS004` | `com.ofss.pmts.genericwires.message.processor.IParseGenericWiresISOPacs004` | `IParseGenericWiresISOPacs004$Response parseGenericWiresISOPacs004(IParseGenericWiresISOPacs004$Request)` | IsoTarget2Pacs004UploadProcessor.lookupParseKey (1) |
| `PARSE_GENERIC_WIRESISO_PACS008` | `com.ofss.pmts.genericwires.message.processor.IParseGenericWiresISOPacs008` | `IParseGenericWiresISOPacs008$Response parseGenericWiresISOPacs008(IParseGenericWiresISOPacs008$Request)` | IsoTarget2Pacs008UploadProcessor.lookupParseKey (1) |
| `PARSE_GENERIC_WIRESISO_PACS009` | `com.ofss.pmts.genericwires.message.processor.IParseGenericWiresISOPacs009` | `IParseGenericWiresISOPacs009$Response parseGenericWiresISOPacs009(IParseGenericWiresISOPacs009$Request)` | IsoTarget2Pacs009UploadProcessor.lookupParseKey (1) |
| `POPULATE_BENEFICIARY_FOR_MX` | `com.ofss.pmts.app.genericwiresout.service.IPopulateBeneficiaryForMX` | `IPopulateBeneficiaryForMX$Response populateBeneficiaryForMXDetails(IPopulateBeneficiaryForMX$Request)` | GenericWiresOutTxnValidator.setCustomBeneficiaryForBank (2) |
| `POPULATE_CR_AGENT_MEMBER_ID` | `com.ofss.pmts.app.genericwiresout.validator.impl.IPopulateCreditorAgent` | `IPopulateCreditorAgent$Response doPopulateCreditorAgent(IPopulateCreditorAgent$Request)`<br>`IPopulateCreditorAgent$Response doSuppressDrAgentBIC(IPopulateCreditorAgent$Request)` | GenericWiresOutTxnValidator.lookupHandlerPopulateCreditorAgentId (1) |
| `POPULATE_GENERIC_BIC` | `com.ofss.pmts.genericwires.message.processor.IPopGeneWiresBics` | `IPopGeneWiresBics$Response popGenericWiresBics(IPopGeneWiresBics$Request)` | IsoCBPRPacs008UploadProcessor.lookupHandlerGenericBics (1) |
| `POPULATE_GENERIC_WIRESISO_CAMT054` | `com.ofss.pmts.genericwires.message.processor.IPopGenericWiresISOCamt054` | `IPopGenericWiresISOCamt054$Response popGenericWiresISOCamt054(IPopGenericWiresISOCamt054$Request)` | IsoTarget2Camt054UploadProcessor.lookupKey (1) |
| `POPULATE_GENERIC_WIRESISO_PACS002` | `com.ofss.pmts.genericwires.message.processor.IPopGenericWiresISOPacs002` | `IPopGenericWiresISOPacs002$Response popGenericWiresISOPacs002(IPopGenericWiresISOPacs002$Request)` | IsoCBPRPacs002UploadProcessor.lookupPopKey (1) |
| `POPULATE_GENERIC_WIRESISO_PACS004` | `com.ofss.pmts.genericwires.message.processor.IPopGenericWiresISOPacs004` | `IPopGenericWiresISOPacs004$Response popGenericWiresISOPacs004(IPopGenericWiresISOPacs004$Request)` | IsoTarget2Pacs004UploadProcessor.lookupPopKey (1) |
| `POPULATE_GENERIC_WIRESISO_PACS008` | `com.ofss.pmts.genericwires.message.processor.IPopGenericWiresISOPacs008` | `IPopGenericWiresISOPacs008$Response popGenericWiresISOPacs008(IPopGenericWiresISOPacs008$Request)` | IsoTarget2Pacs008UploadProcessor.lookupKey (1) |
| `POPULATE_GENERIC_WIRESISO_PACS009` | `com.ofss.pmts.genericwires.message.processor.IPopGenericWiresISOPacs009` | `IPopGenericWiresISOPacs009$Response popGenericWiresISOPacs009(IPopGenericWiresISOPacs009$Request)` | IsoTarget2Pacs009UploadProcessor.lookupKey (1) |
| `POPULATE_MULTI_BICMX` | `com.ofss.pmts.app.genericwiresout.processor.IPopulateBicForCustomerMX` | `IPopulateBicForCustomerMX$Response populateBicForCustomerMX(IPopulateBicForCustomerMX$Request)` | AbstractGenericWiresOutTxnProcessor.lookupCustomerBicCheck (1) |
| `POPULATE_RELEASE_DT` | `com.ofss.pmts.genericwires.message.processor.IPopulateDlyMsgOutReleaseDt` | `IPopulateDlyMsgOutReleaseDt$Response populateDlyMsgOutReleaseDt(IPopulateDlyMsgOutReleaseDt$Request)` | IsoTarget2Pacs008Processor.lookupReleaseDt (2) |
| `POPULATE_RTN_ACCEVENT_ENTRIES` | `com.ofss.pmts.app.genericwiresout.processor.IPopulateReturnAccEventEntries` | `IPopulateReturnAccEventEntries$Response populateInReturnAccEventEntries(IPopulateReturnAccEventEntries$Request)` | AbstractGenericWiresInReturnTxnProcessor.lookupReturnAccEntries (1) |
| `POPULATE_STTLMDT_DETAILS` | `com.ofss.pmts.genericwires.message.parser.IPopIntrbksttlmdt` | `IPopIntrbksttlmdt$Response popIntrbksttlmdt(IPopIntrbksttlmdt$Request)` | IsoCbprPacs008UploadParser.lookupChgPrice (1) |
| `POP_DRIVE_PROCESSOR` | `com.ofss.pmts.genericwires.message.bean.IDriveProcessor` | `IDriveProcessor$Response popDriveProcessor(IDriveProcessor$Request)` | IsoInMessageProcessorBean.lookupHandlerPopDriveProcessor (1) |
| `POP_GENERICWIRES_DTLS` | `com.ofss.pmts.genericwires.message.processor.IPopGenericWiresDtls` | `IPopGenericWiresDtls$Response popGenericWiresDtls(IPopGenericWiresDtls$Request)` | IsoBaseCamt056UploadProcessor.lookupHandlerPopGenericWiresDtls (14) |
| `POP_GENERICWIRES_DTLSCODE` | `com.ofss.pmts.app.genericwiresout.processor.IPopGenericwiresCodes` | `IPopGenericwiresCodes$Response popGenericWiresDtlsCodes(IPopGenericwiresCodes$Request)` | GenericWiresOutC2BHybridNewProcessor.lookupHandlerPopGenericWiresDtlsCd (3) |
| `POP_ISOHEADER_DTLS` | `com.ofss.pmts.genericwires.message.processor.IPopIsoHeaderDtls` | `IPopIsoHeaderDtls$Response popIsoHeaderDtls(IPopIsoHeaderDtls$Request)` | IsoApplicationHeaderProcesssor.lookupHandlerPopISOHeaderDtls (1) |
| `SKIP_POPULATE_RETURN_QUEUE` | `com.ofss.pmts.app.genericwiresout.processor.IPopulateReturnQueueService` | `boolean skipGenericWireInReturnPac004Processing(BigInteger)`<br>`boolean skipGenericWireInReturnPac002Processing(BigInteger)` | IsoCBPRPacs002UploadProcessor.skipIsoOutReturnQueueServiceHandler (2) |
| `SKIP_SANC_PROCESS` | `com.ofss.pmts.app.genericwiresin.processor.ISanctionSkipProcessing` | `ISanctionSkipProcessing$Response moveQueueToSanction(ISanctionSkipProcessing$Request)` | GenericWiresInSCAuthTxnProcessor.lookupSanctionSkip (1) |
| `SPREADRATE_POPULATION` | `com.ofss.pmts.app.genericwiresin.processor.ICalcSpreadRateProcessing` | `ICalcSpreadRateProcessing$Response getSpreadRate(ICalcSpreadRateProcessing$Request)` | AbstractGenericWiresInTxnProcessor.lookupSpreadRate (1) |
| `SUPPRESS_DEBTOR_AGENT_BIC` | `com.ofss.pmts.app.genericwiresout.validator.impl.IPopulateCreditorAgent` | `IPopulateCreditorAgent$Response doPopulateCreditorAgent(IPopulateCreditorAgent$Request)`<br>`IPopulateCreditorAgent$Response doSuppressDrAgentBIC(IPopulateCreditorAgent$Request)` | GenericWiresOutTxnValidator.lookupHandlerSuppressDrAgentBIC (1) |
| `SUPPRESS_PACS002_TRACKER` | `com.ofss.pmts.genericwires.message.processor.ICustomParamValue` | `ICustomParamValue$Response customParamValue(ICustomParamValue$Request)` | IsoCBPRPacs002Processor.lookupCustParamVal (1) |
| `SUPPRESS_POSITIVE_PACS002_VAL_MOD` | `com.ofss.pmts.genericwires.message.processor.ISuppressPositivePacs2` | `ISuppressPositivePacs2$Response getSuppressPositivePacs2ModValue(ISuppressPositivePacs2$Request)` | IsoCBPRPacs002Processor.lookupSuppreePositivePacs2 (1) |
| `SWIFTMX_DERIVE_AWIOPTION` | `com.ofss.pmts.genericwires.processor.IPacsPopulateOutgoing` | `IPacsPopulateOutgoing$Response pacsResultOutTxn(IPacsPopulateOutgoing$Request)` | AbstractGenericWiresCommonTxnProcessor.pacsLookupHandler (1) |
| `SWIFTMX_DERIVE_IFSC` | `com.ofss.pmts.app.genericwiresout.service.IGenricWiresPacsUpload` | `IGenricWiresPacsUpload$Response getAlphaCode(IGenricWiresPacsUpload$Request)` | GenericWiresPaymentChainService.pacLookupHandler (1) |
| `SWIFTMX_PMTCHAIN_DOMESTIC` | `com.ofss.pmts.app.genericwiresout.service.IPacsPaymentChainProcess` | `IPacsPaymentChainProcess$Response getAlphaBankCode(IPacsPaymentChainProcess$Request)` | GenericWiresPaymentChainService.pacsChainLookupHandler (1) |
| `SWIFTMX_TO_IND_DOMESTIC` | `com.ofss.pmts.app.genericwiresout.service.IPacsUploadProcessor` | `void processNeftTxn(IPacsUploadProcessor$Request)` | GenericWiresPaymentChainService.pacsLookupHandler (1) |
| `SWIFTPCIRADDLMSGREFNO_TYPES` | `com.ofss.pmts.genericwires.message.processor.ISwiftAddlMsgTypes` | `ISwiftAddlMsgTypes$Response popSwiftPcirAddlMsgDtls(ISwiftAddlMsgTypes$Request)` | IsoApplicationHeaderProcesssor.lookupHandlerSwiftPcirAddlRefnoMsg (1) |
| `SWIFTPCIRADDLMSG_TYPES` | `com.ofss.pmts.genericwires.message.processor.ISwiftAddlMsgTypes` | `ISwiftAddlMsgTypes$Response popSwiftPcirAddlMsgDtls(ISwiftAddlMsgTypes$Request)` | IsoApplicationHeaderProcesssor.lookupHandlerSwiftPcirAddlMsg (1) |
| `VALIDATE_ACCOUNT_FOR_MX` | `com.ofss.pmts.app.genericwiresout.validator.impl.IValidateAccountForMx` | `IValidateAccountForMx$Response doValidateAccountForMx(IValidateAccountForMx$Request)` | GenericWiresOutHookTxnValidator.lookupValidateAccountForMx (2) |

## India / China domestic networks

| KEY | Interface | Methods | Called from |
|---|---|---|---|
| `ACCOUNT_REVERSAL` | `com.ofss.pmts.app.neftrtgsout.processor.IAccEventEntryProcess` | `IAccEventEntryProcess$Response getAddlEventEnrty(IAccEventEntryProcess$Request)` | AbstractNeftRtgsOutReturnProcessor.lookupReversal (1) |
| `ACCOUNT_REVERSAL_NEFT` | `com.ofss.pmts.app.neftout.processor.INeftAccEventEntryProcess` | `INeftAccEventEntryProcess$Response getAddlEventEnrty(INeftAccEventEntryProcess$Request)` | AbstractNeftOutTxnProcessor.lookupReversal (2) |
| `CHECK_TXN` | `com.ofss.pmts.imps.process.bean.IImpsCheckTxnCustom` | `void process(ImpsInTxn)` | PMImpsReqChkTxnInEJBBean.getHook (1) |
| `CNAPS_BEN_VALIDATE` | `com.ofss.pmts.app.cnapsout.service.ICnapsBeneficiaryValidation` | `Boolean isCustomerValid(String, String, String, String)` | AbstractCnapsOutTxnProcessor.lookupBenValidation (1) |
| `CUSTOMER_TYPE_IND_RTGS` | `com.ofss.pmts.app.neftrtgsout.validator.impl.ICustomerTypeRtgs` | `ICustomerTypeRtgs$Response processRtgsTxn(ICustomerTypeRtgs$Request)` | NeftRtgsOutTxnValidator.customerLookupHandler (1) |
| `IMPS_IN_CREDITCARD_TXN_VALID` | `com.ofss.pmts.imps.service.IImpsInTxnCreditCardHook` | `void validateIfscForCC(ImpsInTxnDriver)`<br>`boolean doValidateErrorForTxnApi(ImpsInTxnDriver)`<br>`void checkResponseDtls(ImpsInTxnDriver, ImpsResPayPyeeDto)` | ImpsInTxnXmlProcessor.lookUpHandlerCreditCard (1) |
| `IMPS_IN_CREDITCARD_VALID` | `com.ofss.pmts.imps.service.IImpsInTxnCreditCardHook` | `void validateIfscForCC(ImpsInTxnDriver)`<br>`boolean doValidateErrorForTxnApi(ImpsInTxnDriver)`<br>`void checkResponseDtls(ImpsInTxnDriver, ImpsResPayPyeeDto)` | ImpsInTxnXmlValidator.lookUpHandlerCreditCard (1) |
| `IMPS_IN_PAYEE_RESP_DTLS` | `com.ofss.pmts.imps.service.IImpsInTxnCreditCardHook` | `void validateIfscForCC(ImpsInTxnDriver)`<br>`boolean doValidateErrorForTxnApi(ImpsInTxnDriver)`<br>`void checkResponseDtls(ImpsInTxnDriver, ImpsResPayPyeeDto)` | ImpsXmlAssembler.lookUpHandlerPyeeResp (1) |
| `IMPS_REPAIR_MSGS` | `com.ofss.pmts.app.impsout.processor.IRepairFieldIMPSTxn` | `IRepairFieldIMPSTxn$Response deriveImpsRepairField(IRepairFieldIMPSTxn$Request)` | AbstractImpsOutTxnXmlProcessor.getLookupHandler (1) |
| `N07_MESSAGE_UPDATE` | `com.ofss.pmts.neft.dispatch.IN07MessageModification` | `IN07MessageModification$Response doN07MsgModification(IN07MessageModification$Request)` | N07Processor.lookupHandlerPacs (1) |
| `NAK_NEFT_AUTO_PROCESSING` | `com.ofss.pmts.app.neftin.processor.INeftNackProcessing` | `INeftNackProcessing$Response nakProcessing(INeftNackProcessing$Request)` | NakProcessor.lookupgetNEFTNakOrgRefNo (1) |
| `NAK_RTGS_AUTO_PROCESSING` | `com.ofss.pmts.app.neftrtgsin.processor.INeftNackProcessing` | `INeftNackProcessing$Response nakProcessing(INeftNackProcessing$Request)` | NeftRtgsNAKProcessor.lookupgetNakOrgRefNo (1) |
| `NEFT_AUTO_RETURN` | `com.ofss.pmts.app.neftin.processor.INeftInReturn` | `INeftInReturn$Response neftInReturnProcess(INeftInReturn$Request)` | AbstractNeftInTxnProcessor.lookupgetNeftInReturn (1) |
| `NEFT_POPULATE_RETURN` | `com.ofss.pmts.app.neftin.processor.INeftInReturnPopulateReturn` | `INeftInReturnPopulateReturn$Response populateNeftInReturn(INeftInReturnPopulateReturn$Request)` | AbstractNeftInReturnTxnProcessor.lookupNeftInReturnPopulateReturn (1) |
| `NEFT_SOURCE_DUPLICATE` | `com.ofss.pmts.app.neftout.validator.INeftOutSourceDupCustomValidator` | `boolean doValidateDuplicateSource(NeftOutTxn)` | AbstractNeftOutTxnProcessor.isDupHookPresent (1) |
| `PARSE_MSG_F95` | `com.ofss.pmts.app.neftrtgsin.parser.IParseMsgF95` | `IParseMsgF95$Response parse(IParseMsgF95$Request)` | NeftRtgsInQBean.lookupHandlerF95Check (1) |
| `POPULATE_IND_RTGS_BEARER` | `com.ofss.pmts.app.neftrtgsout.assembler.IGetChargeBearer` | `IGetChargeBearer$Response getChargeBearer(IGetChargeBearer$Request)` | NeftRtgsOutTxnDetailAssembler.bearerLookupHandler (1) |
| `POPULATE_IND_RTGS_CHANNEL` | `com.ofss.pmts.app.neftrtgsout.assembler.IGetChannelRtgsPayment` | `IGetChannelRtgsPayment$Response getChannel(IGetChannelRtgsPayment$Request)` | NeftRtgsOutTxnDetailAssembler.channelLookupHandler (1) |
| `POPULATE_NEFT_NONSTP_CHANNEL` | `com.ofss.pmts.app.neftout.processor.INonStpNeftRtgsChannel` | `INonStpNeftRtgsChannel$Response getChannel(INonStpNeftRtgsChannel$Request)` | AbstractNeftOutTxnProcessor.neftLookupHandler (1) |
| `POPULATE_POP` | `com.ofss.pmts.app.neftrtgsin.validator.ICatPurposeCodeValidator` | `ICatPurposeCodeValidator$Response validateCatPurposeCode(ICatPurposeCodeValidator$Request)` | NeftRtgsInTxnProcessor.lookupPopulatePurpOfPay (1) |
| `POPULATE_PRICING_DETAILS` | `com.ofss.pmts.app.neftout.processor.IPricingAccountDetails` | `IPricingAccountDetails$Response handlePricing(IPricingAccountDetails$Request)` | AbstractNeftOutTxnProcessor.pricingLookupHandler (2) |
| `POPULATE_REM_DET_FCRA` | `com.ofss.pmts.app.neftout.assembler.IPopulateFCRARemittanceInfo` | `IPopulateFCRARemittanceInfo$Response populateFCRASenderRecieverInfo(IPopulateFCRARemittanceInfo$Request)` | BrnNeftOutTxnInvokeProcess.lookupRemittanceDetailsFCRA (2) |
| `POPULATE_RTGS_NONSTP_CHANNEL` | `com.ofss.pmts.app.neftout.processor.INonStpNeftRtgsChannel` | `INonStpNeftRtgsChannel$Response getChannel(INonStpNeftRtgsChannel$Request)` | AbstractNeftRtgsOutTxnProcessor.neftLookupHandler (1) |
| `RTGS_AUTO_CANCEL` | `com.ofss.pmts.app.neftrtgsin.processor.INeftRtgsInCancel` | `INeftRtgsInCancel$Response valAutoCancel(INeftRtgsInCancel$Request)` | AbstractNeftRtgsInTxnProcessor.lookupAutoCancel (1) |
| `RTGS_VALIDATE_BEN_IFSC` | `com.ofss.pmts.app.neftrtgsin.validator.impl.INeftRtgsInValidateBen` | `INeftRtgsInValidateBen$Response validateRTGSBenIFSC(INeftRtgsInValidateBen$Request)` | NeftRtgsInTxnValidator.lookupValidateBen (1) |
| `SKIP_LEI_VALIDATION` | `com.ofss.pmts.app.neftout.validator.impl.ILeiValidation` | `ILeiValidation$Response leiValidationDetails(ILeiValidation$Request)` | BrnNeftOutTxnKernel.lookupdispatchLEIValidation (3) |
| `SKIP_LEI_VALIDATION_NEFT_RTGS` | `com.ofss.pmts.app.neftrtgsout.validator.impl.ILeiValidationNeftRtgs` | `ILeiValidationNeftRtgs$Response leiValidationDetails(ILeiValidationNeftRtgs$Request)` | NeftRtgsOutTxnValidator.lookupdispatchLEIValidation (1) |
| `SKIP_NEFT_GLLEI_VALIDATION` | `com.ofss.pmts.app.neftout.validator.impl.ILeiNeftValidation` | `ILeiNeftValidation$Response leiValidationDetails(ILeiNeftValidation$Request)` | BrnNeftOutTxnKernel.lookupLEIValidation (2) |
| `SKIP_RTGS_GLLEI_VALIDATION` | `com.ofss.pmts.app.neftrtgsout.validator.impl.ILeiRtgsValidation` | `ILeiRtgsValidation$Response leiValidationDetails(ILeiRtgsValidation$Request)` | NeftRtgsOutTxnValidator.lookupLEIValidation (2) |

## Instant / fast payments (C2B, SEPA instant)

| KEY | Interface | Methods | Called from |
|---|---|---|---|
| `C2B_CONSOL_TXN` | `com.ofss.pmts.c2b.processor.IC2bConsolTxn` | `void processTxnCustom(IC2bConsolTxn$Request)` | C2BHybridJob4Processor.lookupC2bConsolTxn (1) |
| `C2B_FETCH_CHARGE_CUSTOM` | `com.ofss.pmts.c2b.processor.IC2BFetchChargesCustom` | `IC2BFetchChargesCustom$Response fetchChargesCustom(IC2BFetchChargesCustom$Request)` | AbstractC2BHybridSuccessProcessor.lookupHandler (1) |
| `C2B_JOB4_CUSTOM` | `com.ofss.pmts.c2b.processor.IC2BHybridJob4Custom` | `IC2BHybridJob4Custom$Response c2bHybridJob4Custom(IC2BHybridJob4Custom$Request)` | C2BHybridJob4IntermediateProcessor.lookupHandlerJob4Custom (1) |
| `C2B_PARSING` | `com.ofss.pmts.c2b.parser.IParseC2BInterface` | `IParseC2BInterface$Response parseC2B(IParseC2BInterface$Request)` | Pain001HybridParser.lookupN95Generation (1) |
| `C2B_POPULATE_DRACCT` | `com.ofss.pmts.app.fastpayout.processor.IC2BPopulateDrlqAcct` | `IC2BPopulateDrlqAcct$Response setTxnAccountCustom(IC2BPopulateDrlqAcct$Request)` | AbstractFastPayOutTxnProcessor.lookupSetTxnAccount (2) |
| `C2B_REVERSE_BATCH_ACC` | `com.ofss.pmts.app.fastpayout.processor.IC2BReverseBatchAccounting` | `void doBatchReversalAccounting(IC2BReverseBatchAccounting$Request)` | FastPayOutTxnResponseProcessor.lookupHandler1 (1) |
| `C2B_SKIP_ACC` | `com.ofss.pmts.c2b.processor.IC2BSkipAccService` | `IC2BSkipAccService$Response skipAccounting(IC2BSkipAccService$Request)` | C2BProcessEJBBean.lookupHandler (1) |
| `C2B_SKIP_CHARGE_CUSTOM` | `com.ofss.pmts.app.fastpayout.processor.IC2BSkipChargesCustom` | `IC2BSkipChargesCustom$Response doSkipCharges(IC2BSkipChargesCustom$Request)` | AbstractFastPayOutTxnProcessor.lookupSkipCharges (2) |
| `C2B_SKIP_ECA` | `com.ofss.pmts.c2b.processor.IC2BSkipECAService` | `IC2BSkipECAService$Response skipECA(IC2BSkipECAService$Request)` | AbstractC2BHybridJob5Processor.lookupHandler (1) |
| `C2B_SKIP_TAX_FOR_BULK` | `com.ofss.pmts.app.fastpayout.processor.IC2BSkipTaxForBulk` | `IC2BSkipTaxForBulk$Response customSkipTaxForBulk(IC2BSkipTaxForBulk$Request)` | AbstractFastPayOutTxnProcessor.customSkipTaxForBulk (2) |
| `C2B_TAX_FOR_BULK` | `com.ofss.pmts.c2b.processor.IC2BTaxForBulk` | `IC2BTaxForBulk$Response customTaxForBulkConsolidation(IC2BTaxForBulk$Request)` | AbstractC2BHybridSuccessProcessor.customTaxForBulk (1) |
| `C2B_TAX_FOR_BULK_CHARGES_ITEMISED` | `com.ofss.pmts.c2b.processor.IC2BTaxForBulkChargesItemised` | `IC2BTaxForBulkChargesItemised$Response customTaxForBulkChargesItemised(IC2BTaxForBulkChargesItemised$Request)` | AbstractC2BHybridSuccessProcessor.customTaxForBulkChargesItemised (1) |
| `COID_DEFAULT` | `com.ofss.pmts.c2b.processor.ICoIdDeriveService` | `ICoIdDeriveService$Response defaultCoId(ICoIdDeriveService$Request)` | Pain001Hybrid03VParser.lookupHandler (6) |
| `DERIVE_SOURCE_SERVICE` | `com.ofss.pmts.c2b.processor.IDeriveSourceService` | `IDeriveSourceService$Response doDeriveSourceC2B(IDeriveSourceService$Request)`<br>`IDeriveSourceService$Response doDeriveSource101(IDeriveSourceService$Request)`<br>`IDeriveSourceService$Response doDeriveSourceAch(IDeriveSourceService$Request)` | AbstractMsg101InTxnProcessor.deriveSourceServiceLookupHandler (3) |
| `EAC_FUND_CHECK` | `com.ofss.pmts.c2b.processor.IEacFundCheck` | `IEacFundCheck$Response eacFundCheck(IEacFundCheck$Request)` | C2BHybridJob4IntermediateProcessor.lookupHandlerEcaDetails (1) |
| `FILE_BO_VALIDATION` | `com.ofss.pmts.c2b.processor.IFileBOValidationHandler` | `IFileBOValidationHandler$Response validateBusinessRules(IFileBOValidationHandler$Request)` | AbstractC2BHybridJob5Processor.doExternalValidation (1) |
| `NOTIFICATION` | `com.ofss.pmts.c2b.processor.INotificationCustom` | `void generateNotificationCustom(INotificationCustom$Request)`<br>`void generateNotificationCustomDD(INotificationCustom$RequestDD)` | AbstractC2BHybridJob4IntermediateProcessor.lookupNotif (2) |
| `PAIN001_DUP_MSGID_CUST_CHECK` | `com.ofss.pmts.c2b.parser.Ipain001DuplicateMsgIdCustomerService` | `Ipain001DuplicateMsgIdCustomerService$Response checkDuplicateMsgIdCustomerCustom(Ipain001DuplicateMsgIdCustomerService$Request)` | Pain001Hybrid03VParser.lookupDupCheck (3) |
| `PAIN002_DETAILED_TXNS` | `com.ofss.pmts.c2b.processor.IPain002DetailedTxn` | `IPain002DetailedTxn$Response isPain002DetailedTxnRequired(IPain002DetailedTxn$Request)` | Pain002Dispatcher.lookupIsPain002DetailedTxnRequired (1) |
| `PAIN002_DISPATCH_QUEUE` | `com.ofss.pmts.c2b.processor.IPain002OutQueueAddition` | `IPain002OutQueueAddition$Response dispatchPain002OutQueueChg(IPain002OutQueueAddition$Request)` | Pain002Dispatcher.lookupdispatchPain002Chg (1) |
| `PAIN002_FILE_GEN` | `com.ofss.pmts.c2b.processor.IPain002FileGen` | `void genSuccessPain002File(IPain002FileGen$Request)` | C2BPain002GenerationEJBBean.lookupGenSuccessPain002File (1) |
| `PAIN002_GEN_CHG` | `com.ofss.pmts.c2b.processor.IPain002GenChg` | `IPain002GenChg$Response dispatchPain002Chg(IPain002GenChg$Request)` | Pain002Generator.lookupdispatchPain002Chg (1) |
| `PAIN002_TXN_LST` | `com.ofss.pmts.c2b.processor.IPain002TxnLstCustom` | `IPain002TxnLstCustom$Response addTxnLstPain002Chg(IPain002TxnLstCustom$Request)` | Pain002Generator.lookupAddTxnLstPain002Chg (1) |
| `POPULATE_BULK_ENTRIES` | `com.ofss.pmts.c2b.processor.IBulkEntiresHandler` | `IBulkEntiresHandler$Response getCRBulkEntries(IBulkEntiresHandler$Request)` | AbstractC2BHybridSuccessProcessor.lookupBulkEntries (1) |
| `POPULATE_CONSOL_ACCOUNTING_ENTRIES` | `com.ofss.pmts.c2b.processor.IPopulateConsolAccountingDetails` | `IPopulateConsolAccountingDetails$Response populateConsolAccountingDetails(IPopulateConsolAccountingDetails$Request)` | AbstractC2BHybridSuccessProcessor.lookUpEnrichConsolAccountingDetails (1) |
| `SEPA_FUTURE_BATCH_CUSTOM` | `com.ofss.pmts.c2b.ejb.IC2BHybridSepaFutureCustom` | `IC2BHybridSepaFutureCustom$Response c2bHybridSepaFutureCustom(IC2BHybridSepaFutureCustom$Request)` | C2BHybridFutureDatedEJBBean.lookupHandler (1) |
| `SEPA_FUTURE_DTCHG_CUSTOM` | `com.ofss.pmts.c2b.processor.IC2BHybridSepaFvDtChgCustom` | `IC2BHybridSepaFvDtChgCustom$Response c2bHybridSepaFvDtChgCustom(IC2BHybridSepaFvDtChgCustom$Request)` | C2BHybridJob5Processor.c2bHybridSepaFvDtChgCustom (1) |
| `SEPA_INSTANT_BATCH_BOOK` | `com.ofss.pmts.c2b.processor.IC2BHybridUrgPayCustom` | `IC2BHybridUrgPayCustom$Response c2bHybridUrgCustom(IC2BHybridUrgPayCustom$Request)` | AbstractC2BHybridJob4IntermediateProcessor.lookupHandlerBatchBookDetails (1) |
| `SEPA_INSTANT_MOD_ACC_ENTRY` | `com.ofss.pmts.app.fastpayout.processor.IC2BHybridAccEntryCustom` | `IC2BHybridAccEntryCustom$Response c2bHybridAccEntryCustom(IC2BHybridAccEntryCustom$Request)` | AbstractFastPayOutRecallResponseProcessor.lookupHandlerCustomAccEntry (1) |
| `SIGN_REQUIRED_USRTP` | `com.ofss.pmts.app.usfastpayout.service.ISignDetailsHandler` | `ISignDetailsHandler$Response signDetails(ISignDetailsHandler$Request)` | UsFastPayOutJAXBMessageGenetor.lookupHandlerSignDetails (2) |
| `SKIP_AUTO_CARRY_CUSTOM` | `com.ofss.pmts.c2b.processor.IC2BSkipAutoCarryFwd` | `IC2BSkipAutoCarryFwd$Response c2bskipAutoCarryFwdCustom(IC2BSkipAutoCarryFwd$Request)` | C2BHybridBatchClosure.lookupc2bskipAutoCarryFwd (2) |
| `SKIP_ECA_CALL` | `com.ofss.pmts.app.fastpayout.processor.ISkipECA` | `ISkipECA$Response skipECA(ISkipECA$Request)` | FastPayOutTxnProcessor.lookupIsSkipECA (1) |
| `UDF_MAPPING_C2B` | `com.ofss.pmts.c2b.processor.IUdfMapping` | `IUdfMapping$Response assemblePaUdfC2B(IUdfMapping$Request)` | AbstractC2BHybridUrgentPaymentProcessor.lookupUdfMappingClass (2) |
| `UDF_VALIDATION_C2B` | `com.ofss.pmts.c2b.processor.IUdfValidation` | `IUdfValidation$Response doValidateRepair(IUdfValidation$Request)`<br>`void repairValuesACH(IUdfValidation$RequestRepairACH)`<br>`void repairValuesBK(IUdfValidation$RequestRepairBK)`<br>`IUdfValidation$ResponseRepair isRepairable(IUdfValidation$RequestRepair)` | AbstractAchTxnProcessor.lookupUdfMappingClass (5) |
| `UPDATE_BULK_TXN_STATUS` | `com.ofss.pmts.app.fastpayout.processor.IUpdateBulkTxnDriver` | `IUpdateBulkTxnDriver$Response updateBulkTxnDriver(IUpdateBulkTxnDriver$Request)` | FastPayOutTxnResponseProcessor.lookupUpdateBulkTxnDriver (1) |
| `VALIDATE_CCY_HOLIDAY_SKIP` | `com.ofss.pmts.c2b.processor.ISkipC2BFutureDateCheck` | `ISkipC2BFutureDateCheck$Response isSkipC2BFutureDateCheckReqd(ISkipC2BFutureDateCheck$Request)` | AbstractC2BHybridJob5Processor.lookUpHandlerCValidateCcyHolidayCheck (1) |

## Maintenance validations

| KEY | Interface | Methods | Called from |
|---|---|---|---|
| `BATCH_SERVER_ID_CHG` | `com.ofss.pmts.service.maintenance.service.IBatchServerIdChangeAction` | `void changeBatchServerId(String)` | SystemParametersKernel.postPersist (1) |
| `BENEFICIARY_VALIDATION_CHECK` | `com.ofss.pmts.service.maintenance.service.IAchCreditBeneficiaryHandler` | `IAchCreditBeneficiaryHandler$Response beneficiaryCheckRequired(IAchCreditBeneficiaryHandler$Request)` | AchCreditOutTxnValidator.lookupHandlerBeneficiary (1) |
| `BENE_SPECIAL_CHAR_REP` | `com.ofss.pmts.service.maintenance.service.IBenSpecialCharReplacementService` | `IBenSpecialCharReplacementService$Response replacementChar(IBenSpecialCharReplacementService$Request)` | CustomerService.lookupHandler (1) |
| `BIC_CUT_OFF_TIME` | `com.ofss.pmts.service.maintenance.service.IBicCutOffAgentValidator` | `IBicCutOffAgentValidator$Response populateCutOff(IBicCutOffAgentValidator$Request)` | AbstractC2BHybridJob9Processor.lookupBicCutOff (5) |
| `CHECK_ENQUIRY_REQUEST` | `com.ofss.pmts.service.maintenance.service.IChequeEnquiry` | `IChequeEnquiry$Response getChequeEnquiryDetails(IChequeEnquiry$Request)` | GenerateFccoreEcaReqXML.lookupHandler (1) |
| `CREDITOR_AGENT_CHECK` | `com.ofss.pmts.service.maintenance.service.ICreditorAgentHandler` | `ICreditorAgentHandler$Response creditorAgtCheckRequired(ICreditorAgentHandler$Request)` | AbstractAchCreditOutTxnProcessor.lookupHandlerCreditorAgent (2) |
| `CUSTOM_NAME_CHECK` | `com.ofss.pmts.service.maintenance.service.ICustomNameCheck` | `ICustomNameCheck$Response doNameCheck(ICustomNameCheck$Request)` | CustomerService.lookupCustNameCheck (1) |
| `CUSTOM_VALIDATIONS` | `com.ofss.pmts.service.maintenance.service.ICustomClearing` | `boolean validateCustomMask()` | ClearingCodeValidationService.lookupHandlerClearingCodeValidations (1) |
| `DERIVE_CUTOFF_FLAG` | `com.ofss.pmts.service.maintenance.service.ISetCutOffFlag` | `ISetCutOffFlag$Response deriveCutOffFlag(ISetCutOffFlag$Request)` | NetworkService.lookupderiveCutOffFlag (1) |
| `DERIVE_SPL_CHAR` | `com.ofss.pmts.service.maintenance.service.IValidateSpecialChar` | `IValidateSpecialChar$Response skipSplCharValidation(IValidateSpecialChar$Request)`<br>`IValidateSpecialChar$Response convertSplCharValidation(IValidateSpecialChar$Request)` | AchOutTxnValidator.lookupSplCharValidation (2) |
| `EXCHRATE_TYPE_POPULATION` | `com.ofss.pmts.service.maintenance.service.IPopExchRateType` | `IPopExchRateType$Response populateExchRateType(IPopExchRateType$Request)` | AbstractAchCreditOutTxnProcessor.lookupExchRateType (4) |
| `MODIFY_NON_STP_VALUES` | `com.ofss.pmts.service.maintenance.service.IModifyNonStpDet` | `IModifyNonStpDet$Response modifyNonStpValues(IModifyNonStpDet$Request)` | NeftOutTxnProcessor.lookupmodifyNonStpVal (2) |
| `NETWORK_BIC_CUTOFF_SKIP` | `com.ofss.pmts.service.maintenance.service.IBicSkipCutOffAgentValidator` | `IBicSkipCutOffAgentValidator$Response bicCutOffAgentValidator(IBicSkipCutOffAgentValidator$Request)` | GenericWiresOutHookTxnValidator.lookUpBICCutOff (2) |
| `POPULATE_PURP_CODE` | `com.ofss.pmts.service.maintenance.service.IPurposeCodePopulationService` | `IPurposeCodePopulationService$Response populatePurposeCode(IPurposeCodePopulationService$Request)` | AbstractMsg101InTxnProcessor.lookupPopulatePurposeCode (2) |
| `POPULATE_REM_DET` | `com.ofss.pmts.service.maintenance.service.IPopulateRemittanceDet` | `IPopulateRemittanceDet$Response populateSndrToRcvrInfo(IPopulateRemittanceDet$Request)` | AbstractNeftOutTxnProcessor.lookupRemittanceDetails (2) |
| `POPULATE_SNDR_RCVR_INFO` | `com.ofss.pmts.service.maintenance.service.IPopulateSenderRecieverInfo` | `IPopulateSenderRecieverInfo$Response populateSenderRecieverInfo(IPopulateSenderRecieverInfo$Request, RequestProfile)` | BrnNeftOutTxnKernel.lookupPopulateSenderRecieverInfo (1) |
| `SETTLEMENT_MSG_FORMAT` | `com.ofss.pmts.service.maintenance.service.ISettlementMessageValidator` | `ISettlementMessageValidator$Response populateValue(ISettlementMessageValidator$Request)` | ICFProcessor.lookupTagValue (2) |
| `SET_CUTOFF_FLAG` | `com.ofss.pmts.service.maintenance.service.ISetCutOffFlag` | `ISetCutOffFlag$Response deriveCutOffFlag(ISetCutOffFlag$Request)` | DateDerivationProcessor.lookupderiveCutOffFlag (1) |
| `SKIP_VALIDATE_CLEARING_CODE` | `com.ofss.pmts.service.maintenance.service.ISkipVaidateClearingCode` | `ISkipVaidateClearingCode$Response skipValidateClearingCode(ISkipVaidateClearingCode$Request)` | ClearingCodeValidationService.lookupSkipValidate (1) |
| `VALIDATE_ADDITIONAL_DET` | `com.ofss.pmts.service.maintenance.service.IValidateAccDetails` | `IValidateAccDetails$Response validateAccountDetails(IValidateAccDetails$Request)` | ImpsInTxnValidator.lookupHandlerValidateDetails (7) |
| `VALIDATE_CR_ACCOUNT` | `com.ofss.pmts.service.maintenance.service.IValidateCrAccDetails` | `IValidateCrAccDetails$Response isValidAccount(IValidateCrAccDetails$Request)` | AbstractGenericWiresInTxnProcessor.lookupHandler (1) |
| `VALIDATE_CUST_NAME` | `com.ofss.pmts.service.maintenance.service.IValidateCustomer` | `IValidateCustomer$Response validateCustomerName(IValidateCustomer$Request)` | CustomerService.lookupCustValidation (1) |
| `VALIDATE_IBAN` | `com.ofss.pmts.service.maintenance.service.IIbanCountrySpecificValidationService`<br>`com.ofss.pmts.app.genericwiresout.validator.impl.IValidateIBANForMX` | `IIbanCountrySpecificValidationService$Response isValidIBAN(IIbanCountrySpecificValidationService$Request)`<br>`IValidateIBANForMX$Response doValidateIBANForMx(IValidateIBANForMX$Request)` | GenericWiresOutTxnValidator.lookupValidateIBAN (2) |

## Message dispatch and MT fields

| KEY | Interface | Methods | Called from |
|---|---|---|---|
| `23B_POPULATION_MT103` | `com.ofss.pmts.dispatcher.IPopulateField23BMT103` | `IPopulateField23BMT103$Response populateField23B(IPopulateField23BMT103$Request)` | MT103Processor.lookupHandler23BCheck (1) |
| `26T_POPULATION_MT103` | `com.ofss.pmts.dispatcher.IPopulateField26TMT103` | `IPopulateField26TMT103$Response populateField26T(IPopulateField26TMT103$Request)` | MT103Processor.lookupHandler26TCheck (1) |
| `32A_POPULATION_MT103` | `com.ofss.pmts.dispatcher.IPopulateField32A` | `IPopulateField32A$Response populateTag32A(IPopulateField32A$Request)` | MT103Processor.lookupHandler32ACheck (1) |
| `32A_POPULATION_MT202` | `com.ofss.pmts.dispatcher.IPopulateField32A_MT202` | `IPopulateField32A_MT202$Response populateTag32A(IPopulateField32A_MT202$Request)` | MT202Processor.lookupHandler32ACheck (1) |
| `32A_POPULATION_MT202_COV` | `com.ofss.pmts.dispatcher.IPopulateField32A_MT202Cov` | `IPopulateField32A_MT202Cov$Response populateTag32A(IPopulateField32A_MT202Cov$Request)` | MT202CustCovProcessor.lookupHandler32ACheck (1) |
| `33B36_POPULATION_MT103` | `com.ofss.pmts.dispatcher.ISkip33B36PopulationMT103Handler` | `ISkip33B36PopulationMT103Handler$Response skip33B36Population(ISkip33B36PopulationMT103Handler$Request)` | MT103Processor.lookupHandlerSkip33b36Check (1) |
| `33B_POPULATION_MT103` | `com.ofss.pmts.dispatcher.IPopulateField33B` | `IPopulateField33B$Response populateTag33B(IPopulateField33B$Request)` | MT103Processor.lookupHandler33bCheck (1) |
| `36_POPULATION_MT103` | `com.ofss.pmts.dispatcher.IPopulateField36` | `IPopulateField36$Response skipPopulateTag36(IPopulateField36$Request)` | MT103Processor.lookupHandler36Check (1) |
| `53_POPULATION_XBORDER` | `com.ofss.pmts.dispatcher.IPopulate53AXBorderHandler` | `IPopulate53AXBorderHandler$Response populate53A(IPopulate53AXBorderHandler$Request)` | MT103Processor.lookupHandler53ACheck (1) |
| `71F_POPULATION_MT103` | `com.ofss.pmts.dispatcher.IPopulateField71F` | `IPopulateField71F$Response populateTag71F(IPopulateField71F$Request)` | MT103Processor.lookupHandler71FCheck (1) |
| `71G_POPULATION_MT103` | `com.ofss.pmts.dispatcher.IPopulateField71G` | `IPopulateField71G$Response populateTag71G(IPopulateField71G$Request)` | MT103Processor.lookupHandler71GCheck (1) |
| `ACCEPT_DTTM_REQD` | `com.ofss.pmts.dispatcher.IPopulatePacs008AccptDt` | `IPopulatePacs008AccptDt$Response isAccptDtTmReqd(IPopulatePacs008AccptDt$Request)` | Pacs008Processor.lookupHandler (2) |
| `ADVICE_GEN` | `com.ofss.pmts.dispatcher.IAdviceGenerationService` | `void generateAdvice(BookTransferTxn)`<br>`void generateAdvice(XBorderMessageDto)`<br>`void generateAdvice(GenericWiresAdviceDto)` | AbstractBookTransferProcessor.lookupHandler (5) |
| `BEN_DEFAULT` | `com.ofss.pmts.dispatcher.IBenInstDeriveService` | `IBenInstDeriveService$Response defaultBeneficiary(IBenInstDeriveService$Request)` | MT202Processor.lookupHandler (1) |
| `BLOCK3_SKIP` | `com.ofss.pmts.dispatcher.IBlock3SkipService` | `boolean skipBlock3(IBlock3SkipService$Request)` | MT103Processor.lookupHandler (2) |
| `BOTH_50_AND_52` | `com.ofss.pmts.dispatcher.IBoth50And52` | `boolean isBoth50And52Reqd()` | MT210Processor.getHandler (1) |
| `CUSTOM_CCY` | `com.ofss.pmts.dispatcher.IModifyDclgNachaCcyCustom` | `String createCcyCustom()` | AchNachaDispatchProcessor.getCustomClass (1) |
| `DOXSD_VALIDATION_ISO` | `com.ofss.pmts.dispatcher.IDoXSDValidationISO` | `IDoXSDValidationISO$Response doXSDValidationISO(IDoXSDValidationISO$Request)` | IsoMessageProcessor.lookupXSDValid (1) |
| `DOXSD_VALIDATION_ISO_IN` | `com.ofss.pmts.dispatcher.IDoXSDValidationISO` | `IDoXSDValidationISO$Response doXSDValidationISO(IDoXSDValidationISO$Request)` | AbstractIsoInMessageProcessor.lookupXSDValid (1) |
| `GET_SEPA_FILE_NAME` | `com.ofss.pmts.dispatcher.IGetSepaFileName` | `IGetSepaFileName$Response getSepaFileName(IGetSepaFileName$Request)`<br>`IGetSepaFileName$Response getSepaFileNameCustom(IGetSepaFileName$Request)` | IQFProcessor.lookupHandlerGetSepaFileName (1) |
| `GPI_GEN_CHARGE_CLAIM` | `com.ofss.pmts.dispatcher.IChargeClaimGenerationGPI` | `IChargeClaimGenerationGPI$Response checkChargeClaim(IChargeClaimGenerationGPI$Request)` | XBorderInAccountingService.lookupChargeClaimGenerationGPI (4) |
| `HOLDRELEASE_RULE_PARAM` | `com.ofss.pmts.dispatcher.IHoldReleaseRuleParam` | `IHoldReleaseRuleParam$Response holdSupressRuleParam(IHoldReleaseRuleParam$Request)` | MTUtilityService.lookupHoldReleaseRuleParam (1) |
| `IACH_SKIP_CCY_HOLIDAY_CHECK` | `com.ofss.pmts.dispatcher.IAchSkipCcyHolidayCheck` | `IAchSkipCcyHolidayCheck$Response isSkipCcyHolidayCheck(IAchSkipCcyHolidayCheck$Request)` | CommonAchValueDateInService.lookUpHandlerSkipCcyHolidayCheck (2) |
| `ICF_CUSTOM_FILE_NAME` | `com.ofss.pmts.dispatcher.ICFCustomFileName` | `String getFileName(String, String, String, StringBuilder)`<br>`String getCustomFileNameICF(int, int, int, int, int, int, String, String, String, StringBuilder)` | ICFProcessor.lookupHandlerCustomFileName (1) |
| `ICF_CUSTOM_VALIDATION_CHECK` | `com.ofss.pmts.dispatcher.ICFProcessorCustomI` | `ICFProcessorCustomI$Response getDispatchFileCustomDetails(ICFProcessorCustomI$Request)`<br>`ICFProcessorCustomI$Response getMessageTypeModifiedTags(ICFProcessorCustomI$Request)`<br>`ICFProcessorCustomI$Response getMessageTypeModifiedTagsValue(ICFProcessorCustomI$Request)`<br>`ICFProcessorCustomI$Response getXMLAttribute(ICFProcessorCustomI$Request)` | ICFProcessor.lookupHandlerCustom (5) |
| `ISO_ICF_CUSTOM_VALIDATION` | `com.ofss.pmts.dispatcher.Pacs008IsoDispatcherCustomI` | `Pacs008IsoDispatcherCustomI$Response getResponseTxnXml(Pacs008IsoDispatcherCustomI$Request)`<br>`Pacs008IsoDispatcherCustomI$Response getXsdValidation(Pacs008IsoDispatcherCustomI$Request)`<br>`Pacs008IsoDispatcherCustomI$Response getXMLAttributeDetails(Pacs008IsoDispatcherCustomI$Request)`<br>`Pacs008IsoDispatcherCustomI$Response writeGroupHeader(Pacs008IsoDispatcherCustomI$Request)` | IsoICFIterativeProcessor.lookupHandlerCustom (2) |
| `MSG_PROCESSING_SKIP` | `com.ofss.pmts.dispatcher.proxy.bean.IMessageProcessingSkipService` | `boolean skipMessageProcessing(DispatchDto)` | MessageQueueProcessorBean.lookupHandler (1) |
| `MT103_SNDR_RCVR_INFO` | `com.ofss.pmts.dispatcher.IPopulateMTSndrToRcvrInfo` | `IPopulateMTSndrToRcvrInfo$Response populateSenderToReceiverInfo(IPopulateMTSndrToRcvrInfo$Request)` | MT103Processor.lookupHandlerSndrToRcvrInfo (1) |
| `MT202COV_GENERATE` | `com.ofss.pmts.dispatcher.IMT202CovGenerator` | `IMT202CovGenerator$Response generateMT202Cov(IMT202CovGenerator$Request)` | MTProcessor.lookupHandlerMT202CovGen (1) |
| `MTBlock3` | `com.ofss.pmts.dispatcher.IPopulateMTBlock3` | `String populateMTBlock3(IPopulateMTBlock3$Request)` | MT103Processor.lookupHandlerMTBlock3 (1) |
| `MTPOP_ORDERING_CUST_MSG` | `com.ofss.pmts.dispatcher.IPopMTOrderingCustomer` | `IPopMTOrderingCustomer$Response populateOrderingCust(IPopMTOrderingCustomer$Request)` | MT103Processor.lookupHandlerField50 (2) |
| `MT_BLOCK3_DERIVE` | `com.ofss.pmts.dispatcher.IPopulateMTBlock3` | `String populateMTBlock3(IPopulateMTBlock3$Request)` | MTUtilityService.deriveMTBlock3 (1) |
| `MT_DERIVE_MSG_TYPE` | `com.ofss.pmts.dispatcher.IMTDeriveMsgType` | `IMTDeriveMsgType$Response deriveMsgType(IMTDeriveMsgType$Request)` | MTProcessor.lookupHandler (1) |
| `MT_FIELD32_CHARGES` | `com.ofss.pmts.dispatcher.IMTField32Amt` | `IMTField32Amt$Resposne sttlAmtWithoutCharge(IMTField32Amt$Request)` | MT900Processor.lookupHandlerForMTField32Amt (1) |
| `MT_FIELD57_SWIFTOPTION` | `com.ofss.pmts.dispatcher.IPopulateField57` | `IPopulateField57$Response field57SwiftOption(IPopulateField57$Request)` | MT103Processor.lookupDeriveSwiftOption57 (1) |
| `MT_FIELD57_SWIFTOPTION_CUST` | `com.ofss.pmts.dispatcher.IPopulateField57Custom` | `IPopulateField57Custom$Response field57SwiftOption(IPopulateField57Custom$Request, PacsOutCustcrdHof, StringBuilder)` | MT103Processor.lookupDeriveReleaseDate (1) |
| `MT_ORD_INST` | `com.ofss.pmts.dispatcher.IPopulateMTOrderingInst` | `IPopulateMTOrderingInst$Response populateOrdInst(IPopulateMTOrderingInst$Request)` | MT103Processor.lookupHandlerEnrichOrdInst (6) |
| `MT_POPULATE_FIELD21` | `com.ofss.pmts.dispatcher.IPopulateField21`<br>`null` | `IPopulateField21$Response populateTag21(IPopulateField21$Request)` | MT210Processor.lookupHandler (4) |
| `MT_SNDR_RCVR_INFO` | `com.ofss.pmts.dispatcher.IPopulateMTSndrToRcvrInfo` | `IPopulateMTSndrToRcvrInfo$Response populateSenderToReceiverInfo(IPopulateMTSndrToRcvrInfo$Request)` | MT202BankCovProcessor.lookupHandlerSndrToRcvrInfo (4) |
| `MX_MSG_PROCESSING_SKIP` | `com.ofss.pmts.dispatcher.IMXMessageProcessingSkipService` | `boolean skipMXMessageProcessing(DispatchDto)` | IsoMessageQueueProcessorBean.lookupHandler (1) |
| `PM_SENDTO_MULTI_ADDRESS` | `com.ofss.pmts.dispatcher.ISendToMultiAddresses` | `ISendToMultiAddresses$Response sendToMultiAddr(ISendToMultiAddresses$Request)` | MTProcessorService.lookupMultiForMessages (1) |
| `POPLCY_RATE_ACCTNG` | `com.ofss.pmts.dispatcher.IPopLcyRateAcctng` | `IPopLcyRateAcctng$Response popLcyRateAccounting(IPopLcyRateAcctng$Request)` | AccEntryPostingProcessor.lookupLcyRatePop (1) |
| `POPULATE_20` | `com.ofss.pmts.dispatcher.IPopulateField20` | `IPopulateField20$Response populateField20(IPopulateField20$Request)` | MT103Processor.lookUpHandlerIPopulateField20 (4) |
| `POPULATE_21_FROM_20_MT202` | `com.ofss.pmts.dispatcher.IPopulateField21From20` | `IPopulateField21From20$Response populateTag21(IPopulateField21From20$Request)` | MT202BankCovProcessor.lookUpHandlerPopulate21From20 (3) |
| `POPULATE_52` | `com.ofss.pmts.dispatcher.IPopulateField52` | `IPopulateField52$Response populateTag52(IPopulateField52$Request)` | MT210Processor.lookupHandler52Check (3) |
| `POPULATE_53D_MT202` | `com.ofss.pmts.dispatcher.IPopulate53D202Handler` | `IPopulate53D202Handler$Response populate53D202(IPopulate53D202Handler$Request)` | MT202Processor.lookUpHandlerPopulate53D (1) |
| `POPULATE_56` | `com.ofss.pmts.dispatcher.IPopulateField56` | `IPopulateField56$Response populateTag56(IPopulateField56$Request)` | MT910Processor.lookupHandler56Check (1) |
| `POPULATE_ADDTNL_INFO` | `com.ofss.pmts.dispatcher.IPopulateAddtlTags` | `javax.xml.stream.XMLStreamWriter populateGrpHdr(IPopulateAddtlTags$Request)`<br>`javax.xml.stream.XMLStreamWriter populateOrgnCreationDt(IPopulateAddtlTags$Request)`<br>`javax.xml.stream.XMLStreamWriter populateDbtrAgt(javax.xml.stream.XMLStreamWriter)`<br>`javax.xml.stream.XMLStreamWriter getNewAddtlInf(IPopulateAddtlTags$Request)` (+1) | Pain002Dispatcher.lookupHookValue (2) |
| `POPULATE_BIC_DIR` | `com.ofss.pmts.dispatcher.IPopBicDirectory` | `IPopBicDirectory$Response populateBic(IPopBicDirectory$Request)` | MTProcessorService.lookupBicDir (1) |
| `POPULATE_DISPATCH_XML` | `com.ofss.pmts.dispatcher.IPopulateDispatchXml` | `IPopulateDispatchXml$Response populateDispatchXml(IPopulateDispatchXml$Request)` | PacsProcessorService.lookupPopDispXml (1) |
| `POPULATE_FIELD_25` | `com.ofss.pmts.dispatcher.IPop25WithAccDesc` | `IPop25WithAccDesc$Response populateAccDesc(IPop25WithAccDesc$Request)` | MTProcessorService.lookupAccDesc (1) |
| `POPULATE_FIELD_53` | `com.ofss.pmts.dispatcher.IPopulateField53` | `IPopulateField53$Response populateTag53(IPopulateField53$Request)` | MTProcessorService.lookupField53 (1) |
| `POPULATE_FIELD_79` | `com.ofss.pmts.dispatcher.IPopulateField79` | `IPopulateField79$Response populateTag79(IPopulateField79$Request)` | MT199Processor.lookupField79 (1) |
| `POPULATE_MULTI_BIC` | `com.ofss.pmts.dispatcher.IPopulateBicForCustomer` | `IPopulateBicForCustomer$Response populateBicForCustomer(IPopulateBicForCustomer$Request)` | MTProcessorService.lookupCustomerBicCheck (1) |
| `POPULATE_MX_BIC` | `com.ofss.pmts.dispatcher.IPopulateMXBic` | `IPopulateMXBic$Response validateCustomerName(IPopulateMXBic$Request)` | MT103Processor.lookupMxBic (1) |
| `POPULATE_NAME_DLYMSGOUT` | `com.ofss.pmts.dispatcher.IPopulateNameDlyMsgOut` | `IPopulateNameDlyMsgOut$Response populateNameDlymsgOut(IPopulateNameDlyMsgOut$Request)` | MT103Processor.lookupName (2) |
| `POPULATE_PRICING_CODE` | `com.ofss.pmts.dispatcher.IPopulatePricingCode` | `IPopulatePricingCode$Response populatePricingCode(IPopulatePricingCode$Request)` | XBorderInChargeService.lookupPricingCode (4) |
| `POPULATE_PRICING_EDE` | `com.ofss.pmts.dispatcher.IPopulatePricingEde` | `IPopulatePricingEde$Response populatePricingRelation(IPopulatePricingEde$Request)` | AbstractAchDebitInTxnProcessor.lookupPricingEde (2) |
| `POPULATE_UPLOAD_XML` | `com.ofss.pmts.dispatcher.IPopulateUploadXml` | `IPopulateUploadXml$Response populateUploadXml(IPopulateUploadXml$Request)` | PacsProcessorService.lookupPopTxnXml (1) |
| `POP_79_MSGDATETIME` | `com.ofss.pmts.dispatcher.IMsgDateTimeIn79` | `IMsgDateTimeIn79$Response popMsgDateN99(IMsgDateTimeIn79$Request)` | MT199Processor.lookupField79MsgDateTime (1) |
| `PREPARE_ISO_MESSAGE` | `com.ofss.pmts.dispatcher.IPrepareISOMessage` | `IPrepareISOMessage$Response prepareISOMessage(IPrepareISOMessage$Request)` | IsoMessageProcessor.lookupPrepareMsg (1) |
| `PROCESS_FASTER_PAYMENT` | `com.ofss.pmts.dispatcher.IFasterPayTxnProcess` | `IFasterPayTxnProcess$Response processFasterPayTxn(IFasterPayTxnProcess$Request)` | MXHookProcessorService.lookupFastPay (1) |
| `SKIP_50K_POPULATION` | `com.ofss.pmts.dispatcher.ISkip50kPopulationHandler` | `ISkip50kPopulationHandler$Response skip50kPopulation(ISkip50kPopulationHandler$Request)` | MT910Processor.lookupHandlerSkip50kCheck (1) |
| `SKIP_HOLD_VALIDATION` | `com.ofss.pmts.dispatcher.ISkipHoldValidation` | `ISkipHoldValidation$Response skipHoldValidation(ISkipHoldValidation$Request)` | XBorderInBOService.lookupHoldValidation (2) |
| `SKIP_IBAN_VALIDATION` | `com.ofss.pmts.dispatcher.ISkipIbanValidation` | `ISkipIbanValidation$Response skipIbanValidation(ISkipIbanValidation$Request)` | GenericWiresOutHookTxnValidator.lookupIbanValidation (3) |
| `SWIFT_HEADER_MSGS` | `com.ofss.pmts.dispatcher.IPopulateSwiftHeader` | `IPopulateSwiftHeader$Response populateSwiftHeader(IPopulateSwiftHeader$Request)` | MTUtilityService.populateSwiftHeader (1) |
| `ULTIMATE_SENDER_REQD` | `com.ofss.pmts.dispatcher.IPopulateUltimateSender` | `IPopulateUltimateSender$Response isUltimateSenderReqd(IPopulateUltimateSender$Request)` | Pacs008Processor.lookupUltSenderHandler (1) |
| `VALUEDATE_SKIP_CONDITION` | `com.ofss.pmts.dispatcher.ISkipDaysAndCcyCheck` | `ISkipDaysAndCcyCheck$Response skipDatesAndCcy(ISkipDaysAndCcyCheck$Request)` | ValueDateOutService.lookupSkipSettlement (1) |
| `VALUEDATE_SKIP_CONDITION_IN` | `com.ofss.pmts.dispatcher.ISkipDaysAndCcyCheck` | `ISkipDaysAndCcyCheck$Response skipDatesAndCcy(ISkipDaysAndCcyCheck$Request)` | ValueDateInService.lookupSkipSettlement (1) |

## Notifications and alerts

| KEY | Interface | Methods | Called from |
|---|---|---|---|
| `GWIRE_DEBIT_NOTIF_DET` | `com.ofss.pmts.service.notification.INotificationService` | `void sendNotification(INotificationService$Request)` | AbstractGenericWiresInReportTxnProcessor.lookupHandlerForNotification (1) |
| `Imps_Alert` | `com.ofss.pmts.service.alert.IImpsAlertServiceHook` | `boolean impsAlertMessage(ImpsOutTxnDriver, String, ImpsOutTxnRequest)`<br>`void impsInAlertMessage(ImpsInTxnDriver)` | ImpsInTxnXmlProcessor.lookupHandlerImpsAlert (2) |

## Single payment service

| KEY | Interface | Methods | Called from |
|---|---|---|---|
| `PM_UPLOAD_ENRICH` | `com.ofss.pmts.app.singlepayment.processor.IPopGenericwiresDetails` | `IPopGenericwiresDetails$Response popGenericWiresDet(IPopGenericwiresDetails$Request)` | AbstractMsg101InTxnProcessor.lookupUploadEnrich (8) |
| `SKIP_CUSTDTLS_POPULATION` | `com.ofss.pmts.app.singlepayment.processor.ISkipCustDetailsPopulation` | `ISkipCustDetailsPopulation$Response skipcustDetails(ISkipCustDetailsPopulation$Request)` | AbstractSinglePaymentTxnProcessor.lookupskipCustDetails (1) |
| `SPSCUSTOM_DTO_OBJECT` | `com.ofss.pmts.app.singlepayment.processor.IPopulateCustomObject` | `IPopulateCustomObject$Response doValidateAndDefault(IPopulateCustomObject$Request)`<br>`IPopulateCustomObject$Response populateCustomDtoObj(IPopulateCustomObject$Request)` | SinglePaymentTxnAssembler.lookupCustomDtohandler (1) |
| `SPSENRICHVAL` | `com.ofss.pmts.app.singlepayment.validator.ISPSTxnValidator` | `ISPSTxnValidator$Response auxillaryValidation(ISPSTxnValidator$Request)` | SinglePaymentTxnValidator.lookupValidation (1) |
| `UDF_ENRICH` | `com.ofss.pmts.app.singlepayment.processor.IAddress`<br>`com.ofss.pmts.app.xborder.service.IUdfEnrichmentService` | `IAddress$Response IAddress(IAddress$Request)`<br>`IUdfEnrichmentService$Response IUdfEnrichmentService(IUdfEnrichmentService$Request)` | AbstractGenericWiresCommonTxnProcessor.lookupHandlerUdfEnrichment (4) |
| `VALIDATE_AND_DEFAULT` | `com.ofss.pmts.app.singlepayment.processor.IPopulateCustomObject` | `IPopulateCustomObject$Response doValidateAndDefault(IPopulateCustomObject$Request)`<br>`IPopulateCustomObject$Response populateCustomDtoObj(IPopulateCustomObject$Request)` | SinglePayOutTxnInvokeProcess.lookupValidateAndDefault (1) |
| `XOUTCUSTOM_DTO_OBJECT` | `com.ofss.pmts.app.singlepayment.processor.IPopulateCustomObject` | `IPopulateCustomObject$Response doValidateAndDefault(IPopulateCustomObject$Request)`<br>`IPopulateCustomObject$Response populateCustomDtoObj(IPopulateCustomObject$Request)` | BrnPxOutTxnInvokeProcess.lookupCustomDtohandler (1) |

## Other

| KEY | Interface | Methods | Called from |
|---|---|---|---|
| `ADVICE_POPULATE` | `com.ofss.pmts.app.advice.IAdvicePopulateService` | `IAdvicePopulateService$Response populateAdviceValues(AdviceRequestDto)` | AdviceUtilityService.lookupHandler (1) |
| `AMOUNT_CCY_NEFT_RTGS` | `com.ofss.pmts.el.service.IPopRuleService` | `IPopRuleService$Response popCcyAmt(IPopRuleService$Request)` | NetworkRuleService.ccyamtLookupHandler (1) |
| `AUTH_SAVE_STATUS` | `com.ofss.pmts.handler.IAuthOrSaveStatus` | `IAuthOrSaveStatus$Response authSaveStatus(IAuthOrSaveStatus$Request)` | PMRequestHandler.lookupAuthSaveStatus (1) |
| `BRANCH_CODE_POPULATE` | `com.ofss.pmts.service.xborder.paymentType.IPopulateBranchCode` | `IPopulateBranchCode$Response populateBranchCode(IPopulateBranchCode$Request)` | AchInTxnProcessor.lookupBranchCode (1) |
| `BRNSWCCTDRI_KERNEL_PRE_DNV` | `com.ofss.pmts.pm.ICustomPreDefaultAndValidate` | `ICustomPreDefaultAndValidate$Response doPreDefaultAndValidate(ICustomPreDefaultAndValidate$Request)` | BrnOutSwifCctDriverKernel.lookupPreDefaultAndValidate (1) |
| `C2B_IMPS_URGENT_PROCESS` | `null` | - | C2BHybridAssembler.lookupHandlerC2BImpsPayment (1) |
| `CHAIN_VALUE` | `com.ofss.pmts.pm.ICustomPaymentChain` | `ICustomPaymentChain$Response getCustomPaymentChain(ICustomPaymentChain$Request)` | BrnOutSwifCctDriverKernel.lookupCustomChainValue (1) |
| `CHARGE_AMTCCY_COMPONENT` | `com.ofss.pmts.service.price.IChangePriceResponse` | `IChangePriceResponse$Response changePriceResponse(IChangePriceResponse$Request)` | PricingService.lookupChangeAmtDtls (2) |
| `CHECK_FOR_RTGS` | `com.ofss.pmts.process.incomingswift.DlyMsgIn` | `String getRepairDesc()`<br>`void setRepairDesc(String)`<br>`String getSourceType()`<br>`void setSourceType(String)` (+194) | InSwiftCommonProcessor.commonFields (1) |
| `COVER_SUPPRESS` | `com.ofss.pmts.service.xborder.paymentChain.ICoverSuppress` | `ICoverSuppress$Response doCoverSuppress(ICoverSuppress$Request)` | PaymentChainService.lookupCoverSuppress (1) |
| `CUSTOM_AUTH_TOKEN` | `com.ofss.pmts.common.IHttpCustomAuthToken` | `IHttpCustomAuthToken$Response getCustomAuthToken(IHttpCustomAuthToken$Request)` | AppUtilityProxyBean.sendAndReceiveASyncRestservices (5) |
| `CUSTOM_DERIVE_RULE` | `com.ofss.pmts.service.queue.ICustomDeriveRule` | `ICustomDeriveRule$Response getCustomDeriveRule(ICustomDeriveRule$Request)` | EuPayerQueueService.lookupCustomDeriveRule (1) |
| `CUSTOM_FETCH_OAUTH_TOKEN` | `com.ofss.pmts.service.oauth.client.IFetchOauthToken` | `void fetchOauthToken(PMOAuthTokenRequest)` | PMRestOAuthService.oauthTokenHookObj (1) |
| `CUSTOM_GLOBAL_CORRESP` | `com.ofss.pmts.service.xborder.paymentChain.IPaymentChainGlobalCorresp` | `IPaymentChainGlobalCorresp$Response getGlobalCorresp(IPaymentChainGlobalCorresp$Request)` | PaymentChainService.lookupGlobalCorresp (1) |
| `CUSTOM_PACS002_GENERIC_ACH` | `com.ofss.pmts.common.IGenericACHPacs002` | `IGenericACHPacs002$Response parseFile(IGenericACHPacs002$Request)`<br>`void doAccountingWithMatching(IGenericACHPacs002$Request)`<br>`void doAccounting(IGenericACHPacs002$Request)` | PacsProcessorService.lookupHandler (1) |
| `CUSTOM_PACS004_GENERIC_ACH` | `com.ofss.pmts.common.IGenericACHPacs004` | `IGenericACHPacs004$Response parseFile(IGenericACHPacs004$Request)` | IsoPacs04Parser.lookupHandler (1) |
| `CUSTOM_POST_PERSIST` | `com.ofss.pmts.pm.ICustomPostPersist` | `ICustomPostPersist$Response customPostPersist(ICustomPostPersist$Request)` | BrnInTxnKernel.lookupPostPersist (1) |
| `CUSTOM_QUEUE_ACTION` | `com.ofss.pmts.pm.ICustomQueueActionHandler` | `ICustomQueueActionHandler$Response customActionHandler(ICustomQueueActionHandler$Request)` | PMQueueTxnService.lookupCustomAction (1) |
| `CUSTOM_RESPONSE_BUILDER` | `com.ofss.pmts.parser.IPMCustomResponseBuilder` | `String buildCustomResponse(String, RequestProfile, DataComponent, String)`<br>`com.fasterxml.jackson.databind.node.ObjectNode buildCustomResponseRest(RequestProfile, IPMDto)` | PMResponseBuilder.getCustomRespBuilder (1) |
| `CUSTOM_SCHEDULER_JOB` | `com.ofss.pmts.multientity.ICustomSchedulerJobs` | `void customSchedulerJobs(ICustomSchedulerJobs$Request)`<br>`void cancelCustomSchedulerJobs(ICustomSchedulerJobs$Request)` | MultiEntitySmsBean.lookupCustomJob (1) |
| `CUSTOM_SOURCE_CODE` | `com.ofss.pmts.app.msg101in.processor.ICustomSourceCode` | `ICustomSourceCode$Response customSourceCode(ICustomSourceCode$Request)` | AbstractMsg101InTxnProcessor.lookupCustSourceCode (1) |
| `CUSTOM_UDF_VALIDATOR` | `com.ofss.pmts.common.IUdfDataService` | `boolean validateUdf(List<TxnUdfDetDto>, RequestProfile, PMCommonDao, Object)` | PMUdfDataService.lookupHandlerUdfValidation (1) |
| `CUSTOM_USER_AUTH_LIMIT_SERVICE` | `com.ofss.pmts.common.ICustomUserAuthLimitService` | `ICustomUserAuthLimitService$Response customUserAuthLimitService(ICustomUserAuthLimitService$Request)` | PMQueueService.lookupCustomUserAuthLimit (1) |
| `CUSTOM_XML_PARSER` | `com.ofss.pmts.parser.IPMCustomXmlParser` | `void parseCustomGWXml(HashMap<String, List<Map>>, String, IFunctionDefinition, String, RequestProfile)` | PMXmlParser.getCustomXmlParser (1) |
| `CUS_EX_RATE` | `com.ofss.pmts.service.price.IpriceComponent` | `IpriceComponent$Response getPriceComponent(IpriceComponent$Request)` | PricingService.pricecomponentLookupHandler (2) |
| `DEFAULT_AND_VALIDATE` | `com.ofss.pmts.pm.IBrnOutSwifCctDriverCustom` | `IBrnOutSwifCctDriverCustom$Response dopostDefaultAndValidate(IBrnOutSwifCctDriverCustom$Request)` | BrnOutSwifCctDriverKernel.lookupDefaultAndValidate (1) |
| `DERIVE_NW_CODE` | `com.ofss.pmts.common.IDerivePaymentType` | `IDerivePaymentType$Response doDeriveNwCode(IDerivePaymentType$Request)`<br>`IDerivePaymentType$Response doDerivePaymentTxnType(IDerivePaymentType$Request)`<br>`IDerivePaymentType$Response doDerivePaymentType(IDerivePaymentType$Request)` | PMUdfDataService.lookupHandlerDerivePaymentReason (1) |
| `DERIVE_PAYMENT_TXN_TYPE` | `com.ofss.pmts.common.IDerivePaymentType` | `IDerivePaymentType$Response doDeriveNwCode(IDerivePaymentType$Request)`<br>`IDerivePaymentType$Response doDerivePaymentTxnType(IDerivePaymentType$Request)`<br>`IDerivePaymentType$Response doDerivePaymentType(IDerivePaymentType$Request)` | PMUdfDataService.lookupHandlerDerivePaymentTxnType (1) |
| `DERIVE_PAYMENT_TYPE` | `com.ofss.pmts.common.IDerivePaymentType` | `IDerivePaymentType$Response doDeriveNwCode(IDerivePaymentType$Request)`<br>`IDerivePaymentType$Response doDerivePaymentTxnType(IDerivePaymentType$Request)`<br>`IDerivePaymentType$Response doDerivePaymentType(IDerivePaymentType$Request)` | PMUdfDataService.lookupHandlerDerivePaymentType (1) |
| `DIGITAL_SIGN_UTIL_SFMS` | `null` | - | NeftDigitalSignature.lookupHandlerDigSignUtil (2) |
| `ECA` | `null` | - | EcaAdapter.isHookPresent (2) |
| `EMS_NOTIF_QBEAN` | `com.ofss.pmts.emsnotif.proxy.bean.IEMSNotifQBean` | `IEMSNotifQBean$Response emsNotifQBean(IEMSNotifQBean$Request)` | EmsNotifQBean.lookupEmsNotifQ (1) |
| `ENRICH_REMIT_INFO` | `null` | - | NeftOutTxnProcessor.lookupHandlerC2BRemittance (2) |
| `EXCESS_LIMIT_CHECK` | `com.ofss.pmts.pm.IExcessLimitCustom` | `IExcessLimitCustom$Response excessCheck(IExcessLimitCustom$Request)` | PMQueueApprService.lookupSkipCheckExcessLimit (3) |
| `FXGST_SKIP_CUSTOM` | `com.ofss.pmts.service.price.IOverrideFXGSTCustom` | `IOverrideFXGSTCustom$Response overrideSkipFXGSTForGST(IOverrideFXGSTCustom$Request)`<br>`IOverrideFXGSTCustom$Response overrideSkipFXGSTForRtgsNeftImpsGST(IOverrideFXGSTCustom$Request)`<br>`IOverrideFXGSTCustom$Response overrideCalcFXGSTForGST(IOverrideFXGSTCustom$Request)`<br>`IOverrideFXGSTCustom$Response getStateCodeForIndiaOrNonIndiaAccountsForGST(IOverrideFXGSTCustom$Request)` | PricingService.lookupFXGSTCustom (1) |
| `FXRATE_POPULATION` | `com.ofss.pmts.common.IPopulateFxRateOnCcySpread` | `IPopulateFxRateOnCcySpread$Response populatexRate(IPopulateFxRateOnCcySpread$Request)` | PMCommonService.lookupHandlerFxRateCheck (1) |
| `GET_RECEIVER` | `com.ofss.pmts.service.xborder.paymentChain.IReceiverFromCustom` | `String setReceiver(String)` | PaymentChainService.lookupHandler (1) |
| `GPI_HTTP_CONNECTOR` | `com.ofss.pmts.gpitracker.connector.IHttpConnector` | `ResponseMsgDto connect(RequestMsgDto)` | AbstractGPICallHandler.lookupGPIHttpConnector (1) |
| `IMPS_REQPAY_MSG_UPDATE` | `null` | - | ImpsOutTxnReqPayMessageGenerator.lookupHandlerReqPay (1) |
| `INSTR_NO_POPULATION` | `com.ofss.pmts.app.instrument.validator.IInstrumentIssueTxnValidatorCustom` | `boolean populateInstrumentNo(InstrumentIssueTxn)`<br>`boolean isCustomMaintenanceAvailable(InstrumentIssueTxn, List<Message>)` | InstrumentIssueTxnValidator.isHookPresent (1) |
| `INS_PAY_MODE_EXPIRES` | `com.ofss.pmts.app.instrument.validator.IInstrumentPayTxnValidatorCustom` | `boolean validateCustom(InstrumentPayTxn)`<br>`List<Message> skipValidation(List<Message>)` | AbstractInstrumentPayTxnProcessor.isHookPresent (1) |
| `ISO_CCY_MAP` | `com.ofss.pmts.iso.parser.obj.ICurrencyXref` | `String getObpmCurrencyCode(String, String)`<br>`int getObpmCcyDecimal(String, String)`<br>`String getIsoCurrencyCode(String, String)` | GenericIsoDtoConvertor.lookupCcyMap (1) |
| `ISO_RESP_MAP` | `com.ofss.pmts.iso.parser.obj.IResponseCodeXref` | `String getISO93ResponseCode(String)` | GenericIsoDtoConvertor.lookupResponseCodeMap (1) |
| `MOVE_TO_URGENT_PAYMENT` | `com.ofss.pmts.handler.IMoveToUrgentPayment` | `IMoveToUrgentPayment$Response urgentPaymentResponse(IMoveToUrgentPayment$Request)` | EcaResponseHandler.lookupUrgentPaymentResponse (1) |
| `MSG101_IN_VALIDATION` | `com.ofss.pmts.app.msg101in.processor.IMsg101InTxnValidation` | `IMsg101InTxnValidation$Response customValidation(IMsg101InTxnValidation$Request)` | AbstractMsg101InTxnProcessor.lookupMsg101InValidation (1) |
| `MSGINMISCOMP1_KEY` | `com.ofss.pmts.common.IMisComposite` | `String getCompMis1(IMisComposite$Request)` | PMMisService.getMisCompositehandler (1) |
| `MT101_IND_DOMESTIC_PMTS` | `com.ofss.pmts.app.msg101in.processor.IMt101Processor` | `IMt101Processor$Response returnProcessor(IMt101Processor$Request)` | AbstractMsg101InTxnProcessor.mt101Processor (1) |
| `MT103IN_REPLACE_CCY` | `com.ofss.pmts.incomingSwift.processor.IMT103InReplaceCcy` | `IMT103InReplaceCcy$Response replaceCcy(IMT103InReplaceCcy$Request)` | MTUtilityService.lookupHandlerReplaceccy (1) |
| `MT_ENRICH_AWI` | `com.ofss.pmts.incomingSwift.processor.IAcctWithInstEnrich` | `IAcctWithInstEnrich$Response enrichAwi(IAcctWithInstEnrich$Request)` | Mt103InProcessor.lookupHandlerEnrichAwi (1) |
| `MT_POPULATE_ORD_CUST` | `com.ofss.pmts.app.msg101in.service.IPopulateOrderingCustomer`<br>`com.ofss.pmts.app.genericwiresout.service.IPopulateBeneficiaryForMX` | `IPopulateOrderingCustomer$Response populateOrderingCust(IPopulateOrderingCustomer$Request)`<br>`IPopulateOrderingCustomer$Response populateDebitorPstlAdd(IPopulateOrderingCustomer$Request)`<br>`IPopulateBeneficiaryForMX$Response populateBeneficiaryForMXDetails(IPopulateBeneficiaryForMX$Request)` | AbstractMsg101InTxnProcessor.lookupHandler (6) |
| `NARRATIVE` | `com.ofss.pmts.service.narrative.INarrativeDefaultService` | `String doNarrative(AccountingQueueDto, AccEntriesDto)`<br>`String doNarrativeForFCCoreInd(AccountingQueueDto, AccEntriesDto)` | AccEntryPostingProcessor.lookupHandlerNarrative (2) |
| `NEFTOUT_MESSAGE_UPDATE` | `null` | - | AbstractNeftOutTxnProcessor.lookupHandlerMessageUpdate (1) |
| `NEFT_CANCEL_QUEUE` | `com.ofss.pmts.proxy.bean.INeftInReturnCancelQueue` | `INeftInReturnCancelQueue$Response processNeftInReturn(INeftInReturnCancelQueue$Request)` | ReturnTxnProxyBean.lookupNeftInReturn (1) |
| `NEFT_PROCESS_RETURN` | `com.ofss.pmts.proxy.bean.INeftInReturnProcessReturn` | `INeftInReturnProcessReturn$Response processNeftInReturnFactory(INeftInReturnProcessReturn$Request)` | ReturnTxnProxyBean.lookupNeftInReturnProcessReturn (1) |
| `OBBRN_NOTIF_HOOK` | `null` | - | PMNotificationService.isOBBRNNotifHookPresent (1) |
| `ON_TXN_SAVED` | `com.ofss.pmts.app.instrument.processor.IInstrumentIssueTxnProcessorCustomOnSave` | `boolean onTransactionSaved(String, String, String, Date, RequestProfile)` | InstrumentIssueTxnProcessor.getIInstrumentIssueTxnProcessorCustomOnSave (1) |
| `OVERRIDE_FXGST_CALC_DETAIL_FOR_GST` | `com.ofss.pmts.service.price.IOverrideFXGSTCustom` | `IOverrideFXGSTCustom$Response overrideSkipFXGSTForGST(IOverrideFXGSTCustom$Request)`<br>`IOverrideFXGSTCustom$Response overrideSkipFXGSTForRtgsNeftImpsGST(IOverrideFXGSTCustom$Request)`<br>`IOverrideFXGSTCustom$Response overrideCalcFXGSTForGST(IOverrideFXGSTCustom$Request)`<br>`IOverrideFXGSTCustom$Response getStateCodeForIndiaOrNonIndiaAccountsForGST(IOverrideFXGSTCustom$Request)` | PriceComponent.lookupCalculateFXGTSCustom (3) |
| `PACS004_MESSAGE_UPDATE` | `null` | - | Pacs004MessageProcessor.lookupHandlerPacs (1) |
| `PACS008_MESSAGE_UPDATE` | `null` | - | Pacs008MessageProcessor.lookupHandlerPacs (1) |
| `PAYMENT_RULE_PARAM` | `com.ofss.pmts.service.xborder.paymentChain.IPaymentChainService` | `IPaymentChainService$Response populateRuleParamMap(IPaymentChainService$Request)` | PaymentChainService.lookupPaymentRuleParam (1) |
| `PAYMENT_STATUS_NOTIF` | `com.ofss.pmts.dashboard.service.IPaymentStatusNotification` | `void queueActionNotif(IPaymentStatusNotification$QueueActionLogRequest)`<br>`void incomingTxnNotifMT(IPaymentStatusNotification$IncomingPaymentRequest)` | DashboardStatusService.lookupHandler (2) |
| `PAYMENT_TYPE_RESOLUTION` | `com.ofss.pmts.common.IPaymentTypeResolution` | `IPaymentTypeResolution$Response paymentTypeRes(IPaymentTypeResolution$Request)` | AbstractXborderOutTxnProcessor.lookupPaymentTypeRes (2) |
| `PAY_STATUS_MOVEMENT` | `com.ofss.pmts.app.py.processor.IPayStatusMovementCustom` | `boolean setPayStatusMovementCustom(PayStatusMovementTxn)` | AbstractPayStatusMovementTxnProcessor.initCustom (1) |
| `POPULATE_BRANCH_CODE` | `com.ofss.pmts.service.xborder.paymentType.IPopulateBranchCode` | `IPopulateBranchCode$Response populateBranchCode(IPopulateBranchCode$Request)` | MTProcessorService.lookupBranchCode (1) |
| `POPULATE_BRANCH_CODE_MX` | `com.ofss.pmts.service.xborder.paymentType.IPopulateBranchCode` | `IPopulateBranchCode$Response populateBranchCode(IPopulateBranchCode$Request)` | AbstractGenericWiresCommonTxnProcessor.lookupBranchCode (1) |
| `POPULATE_D2A_RECORDS` | `com.ofss.pmts.pm.IPopulateD2ARecords` | `IPopulateD2ARecords$Response populateAutoAuthParams(IPopulateD2ARecords$Request)` | NetworkRuleQueueMasterKernel.lookupPopulateD2ARecords (1) |
| `POPULATE_DOCUMENT_LIST` | `com.ofss.pmts.common.IPopulateDocumentList` | `IPopulateDocumentList$Response getDocumentList(IPopulateDocumentList$Request)` | BrnPxOutTxnKernel.lookupHandlerDocList (1) |
| `POPULATE_INSTRUMENT_DET` | `com.ofss.pmts.app.instrument.processor.IPayableLocationHandler` | `IPayableLocationHandler$Response populatePayableLocationDetails(IPayableLocationHandler$Request)` | InstrumentIssueTxnProcessor.payableLocationHookHandler (1) |
| `POPULATE_MIS_DETAILS` | `com.ofss.pmts.common.IPopulateMisDetails` | `IPopulateMisDetails$Response populateMisDetails(IPopulateMisDetails$Request)` | PMMisService.lookupMisDetails (1) |
| `POPULATE_RCVR_CORRESP` | `com.ofss.pmts.incomingSwift.processor.IPopRcvrCorresp` | `IPopRcvrCorresp$Response populateRcvrCorresp(IPopRcvrCorresp$Request)` | Mt103InProcessor.lookupHandlerRcvrCorresp (1) |
| `POPULATE_SANCTION_SYSTEM` | `com.ofss.pmts.service.snck.IPopulateSanctionSystem` | `IPopulateSanctionSystem$Response popSanctionSystemExtn(IPopulateSanctionSystem$Request)` | DoSanctionCheckService.lookupHandlerForPopSanctionSystem (1) |
| `POPULATE_SNDR_CORRESP` | `com.ofss.pmts.incomingSwift.processor.IPopSndrCorresp` | `IPopSndrCorresp$Response populateSndrCorresp(IPopSndrCorresp$Request)` | Mt103InProcessor.lookupHandlerSndrCorresp (1) |
| `POPULATE_TAG_26T` | `com.ofss.pmts.incomingSwift.processor.IPopulateField26t` | `IPopulateField26t$Response populateTag26t(IPopulateField26t$Request)` | Mt103InProcessor.lookupHandler26tCheck (1) |
| `POPULATE_TAG_70` | `com.ofss.pmts.incomingSwift.processor.IPopulateField70` | `IPopulateField70$Response populateTag70(IPopulateField70$Request)` | AbstractMsg101InTxnProcessor.lookupHandler70Check (3) |
| `POPULATE_TAG_71` | `com.ofss.pmts.incomingSwift.processor.IPopulateField71` | `IPopulateField71$Response populateTag71(IPopulateField71$Request)` | Mt103InProcessor.lookupHandler71Check (1) |
| `POPULATE_TAG_77B` | `com.ofss.pmts.incomingSwift.processor.IPopulateField77b` | `IPopulateField77b$Response populateTag77b(IPopulateField77b$Request)` | Mt103InProcessor.lookupHandler77bCheck (1) |
| `POPULATE_TRINST_CORRESP` | `com.ofss.pmts.incomingSwift.processor.IPopThirdReimbInst` | `IPopThirdReimbInst$Response populateThirdReimbInst(IPopThirdReimbInst$Request)` | Mt103InProcessor.lookupHandlerTRInst (1) |
| `POP_OUR_CORRESPONDENT` | `com.ofss.pmts.pm.IPopulateSndrCorrespondent` | `IPopulateSndrCorrespondent$Response populateSndrCorrespondent(IPopulateSndrCorrespondent$Request)` | BrnPxOutTxnKernel.lookupSndrCorresp (2) |
| `POST_PERSIST_CUSTOM` | `com.ofss.pmts.pm.IPostPersistCustom` | `IPostPersistCustom$Response postPersistCustom(IPostPersistCustom$Request)` | BrnFpInTxnKernel.lookupPostPersist (1) |
| `PPAY_CUSTOM` | `com.ofss.pmts.app.py.processor.IPositivePayFileProcessorCustom` | `void positivePayFileProcessorCustom(BrnFileUpldEnvelopeDto)` | FileEnvelopeEJBBean.lookupParser (1) |
| `PRE_PERSIST_CUSTOM` | `com.ofss.pmts.pm.IPrePersistCustom` | `IPrePersistCustom$Response prePersistCustom(IPrePersistCustom$Request)` | BrnFpInTxnKernel.lookupPrePersist (1) |
| `SANCTION_CHECK_PROCESSING` | `com.ofss.pmts.service.snck.IJsonRestSanctionHandler` | `IJsonRestSanctionHandler$Response executeRestService(IJsonRestSanctionHandler$Request)` | SanctionCheckAdapter.lookupExecuteJsonRestRequest (1) |
| `SANCTION_CHECK_REQD` | `com.ofss.pmts.service.snck.ISanctionCheckReqdHandler` | `ISanctionCheckReqdHandler$Response isSanctionCheckReqd(ISanctionCheckReqdHandler$Request)` | DoSanctionCheckService.lookupHandler (1) |
| `SANCTION_CHECK_REQD_CUSTOMER` | `com.ofss.pmts.service.snck.ISanctionCheckReqdCustHandler` | `ISanctionCheckReqdCustHandler$Response isSanctionCheckReqdAtCustomer(ISanctionCheckReqdCustHandler$Request)` | DoSanctionCheckService.lookupHandlerForSancCheckReqdAtCustomer (1) |
| `SANCTION_CHECK_RESEND` | `com.ofss.pmts.service.snck.IJsonRestResendSancHandler` | `IJsonRestResendSancHandler$Response executeRestService(IJsonRestResendSancHandler$Request)` | SanctionCheckAdapter.lookupExecuteJsonRestResendRequest (1) |
| `SANCTION_CHECK_RESPONSE_REQD` | `com.ofss.pmts.handler.ISanctionCheckRespReqdHandler` | `ISanctionCheckRespReqdHandler$Response isSanctionCheckReqd(ISanctionCheckRespReqdHandler$Request)` | SanctionResponseHandler.lookupHandler (1) |
| `SANCTION_RESEND_CHECK_REQD_CUSTOMER` | `com.ofss.pmts.service.snck.ISanctionResendCheckCustHandler` | `ISanctionResendCheckCustHandler$Response isSanctionResendCheckAtCustomer(ISanctionResendCheckCustHandler$Request)` | DoSanctionCheckService.lookupHandlerForSancResendCheckAtCustomer (1) |
| `SECOND_CUST_NO_TEMPSI` | `com.ofss.pmts.pm.IPopSecondCustNoSITemp` | `IPopSecondCustNoSITemp$Response populateSecondaryCustomerNo(IPopSecondCustNoSITemp$Request)` | BookTxnKernel.lookupSecCustNo (3) |
| `SEPA_VOP_CONNECTOR` | `com.ofss.pmts.app.beneficiary.prevalidation.service.ISepaVOPSystemConnector` | `SepaVOPTxnResponse sendHttpRequest(SepaVOPTxnRequest)` | AbstractBenefReqOutTxnProcessor.lookupSepaVOPSystemConnector (1) |
| `SET_CUSTOM_TEMPLATE_ID` | `com.ofss.pmts.pm.ICustomTemplateId` | `ICustomTemplateId$Response customTemplateId(ICustomTemplateId$Request)` | BookTxnKernel.lookupHandlerCustomTemplateId (2) |
| `SET_CUST_SKIP_TEMP_ID` | `com.ofss.pmts.pm.ISkipTemplateValidation` | `boolean customSkipTempId(ISkipTemplateValidation$Request)` | BookTxnKernel.lookupHandlerCustomSkipTemplateId (2) |
| `SIGN_REQUIRED_USRTP_IN` | `com.ofss.pmts.service.usrtpin.ISignDetailsInHandler` | `ISignDetailsInHandler$Response signDetails(ISignDetailsInHandler$Request)` | UsFastPayPacs002XMLGenerator.lookupHandlerSignDetails (1) |
| `SI_EXEC` | `com.ofss.pmts.service.si.ISIExecutionHandler` | `void populateBookTxnRequest(BookTransferTxnRequest, BookTxn, StandingInstrExecDto)`<br>`void populateXborderTxnRequest(XBorderOutTxnRequest, BrnPxOutTxn, StandingInstrExecDto)`<br>`void populateXborderSiSourceCode(XBorderOutTxnRequest, BrnPxOutTxn, StandingInstrExecDto)`<br>`void populateBookTxnSiSourceCode(BookTransferTxnRequest, BookTxn, StandingInstrExecDto)` (+1) | StandingInstrExecKernel.isHookPresent (1) |
| `SKIP_CCY_CONVERSION` | `com.ofss.pmts.service.price.ISkipCcyConversion` | `ISkipCcyConversion$Response skipCcyConversion(ISkipCcyConversion$Request)` | RuleBasedPricingService.lookupSkipCcyConversion (1) |
| `SKIP_COVER_CHECK` | `com.ofss.pmts.incomingSwift.processor.ISkipKernelCheckCover` | `ISkipKernelCheckCover$Response skipCheckCover(ISkipKernelCheckCover$Request)` | InSwiftCommonProcessor.lookupHandler (1) |
| `SKIP_DEBTOR_INFO_VALIDATION` | `com.ofss.pmts.pm.ISkipDebtorInfoValidation` | `ISkipDebtorInfoValidation$Response skipDebtorInfo(ISkipDebtorInfoValidation$Request)` | BrnNeftOutTxnKernel.lookupHandler (1) |
| `SKIP_FUNCID_VALIDATION` | `com.ofss.pmts.common.ISkipFuncIDValidation` | `ISkipFuncIDValidation$Response getValidationStatus(ISkipFuncIDValidation$Request)` | PMUdfDataService.lookupHandlerFuncIdValidation (1) |
| `SKIP_MULTI_CCYCHECK` | `com.ofss.pmts.service.xborder.common.IPopulateMultiCcyAcc` | `IPopulateMultiCcyAcc$Response popMultiCcy(IPopulateMultiCcyAcc$Request)` | CustomerAccountService.lookupHandlerMultiCcyCheck (1) |
| `SKIP_RTGS_ACCOUNTING` | `null` | - | AbstractNeftRtgsInTxnProcessor.lookupHandlerSkipRtgsAcc (1) |
| `SKIP_RTGS_DIR_CHECK` | `com.ofss.pmts.service.xborder.paymentChain.ISkipRtgsDirectoryCheck` | `ISkipRtgsDirectoryCheck$Response skipRtgsDirCheck(ISkipRtgsDirectoryCheck$Request)` | GenericWiresPaymentChainService.lookupRtgsDirCheck (2) |
| `SKIP_VALIDATE_ON_US` | `com.ofss.pmts.app.beneficiary.prevalidation.processor.IBenefReqOutService` | `IBenefReqOutService$Response isValidateOnUs(IBenefReqOutService$Request)` | AbstractBenefReqOutTxnProcessor.getOnUsValidationHandler (1) |
| `SKIP_VAT_ROUNDING` | `com.ofss.pmts.service.price.ICustomSkipRounding` | `ICustomSkipRounding$Response isRounding(ICustomSkipRounding$Request)` | PricingService.lookupHandlerCustomSkipRounding (2) |
| `SSI_ENRICH_C2B` | `com.ofss.pmts.pm.IC2BEnrich` | `IC2BEnrich$Response enrichSepaSctTxnDto(IC2BEnrich$Request)` | ExpQueueMasterKernel.lookupHandlerProcessC2b (1) |
| `STALE_STATUS` | `com.ofss.pmts.app.py.processor.IPositivePayStaleStatusProcessorCustom` | `IPositivePayStaleStatusProcessorCustom$Response populateStaleDays(IPositivePayStaleStatusProcessorCustom$Request)` | PositivePayStaleStatusProcessor.isHookPresent (1) |
| `STANDALONE_SPS_GW` | `com.ofss.pmts.handler.IStandaloneSPSGWCustomHandler` | `void parseRequest(CustcrdtfinitHdrDto, CreatePMSinglePayOutFSFSREQ)`<br>`void parseResponse(CustcrdtfinitHdrDto, CreatePMSinglePayOutFSFSRES)` | StandaloneGWRequestHandler.getStandaloneGWCustomHandler (1) |
| `STOP_PAY_CHG_DRLQ` | `com.ofss.pmts.app.instrument.processor.IStopPayCustomChgDrlqPopulation` | `void populateCustomChgAcDRLQ(AcEventEntry, BigInteger, BigInteger)` | AbstractInstrumentStopPayTxnProcessor.isHookPresent (1) |
| `STOP_PAY_NACHA_IN_DEBIT` | `com.ofss.pmts.app.usachin.validator.IAchNachaInDebitStopPaymentCustom` | `Message doStopPaymentValidation(String, BigDecimal, String, String, String, String)` | AbstractAchNachaInDebitProcessor.lookupHandlerStopPaymentCustom (1) |
| `SWIFT_DERIVE_AWIOPTION` | `com.ofss.pmts.service.xborder.paymentType.IMt103PopulateOutgoing` | `IMt103PopulateOutgoing$Response mt103ResltOutTxn(IMt103PopulateOutgoing$Request)` | PaymentTypeService.mtLookupHandler (1) |
| `SWIFT_DERIVE_IFSC` | `com.ofss.pmts.service.xborder.paymentChain.IXborderMtUpload` | `IXborderMtUpload$Response getAlphaCode(IXborderMtUpload$Request)` | PaymentChainService.xborLookupHandler (1) |
| `SWIFT_MT101_IND_DOMESTIC` | `com.ofss.pmts.app.msg101in.processor.IMt101UploadProcessor` | `IMt101UploadProcessor$Response processNeftRtgsOutTxn(IMt101UploadProcessor$Request)` | AbstractMsg101InTxnProcessor.mt101LookupHandler (1) |
| `SWIFT_PMTCHAIN_DOMESTIC` | `com.ofss.pmts.service.xborder.paymentChain.IMt103PaymentChainProcessor` | `IMt103PaymentChainProcessor$Response getAlphaBankCode(IMt103PaymentChainProcessor$Request)` | PaymentChainService.mtChainLookupHandler (1) |
| `SWIFT_TO_IND_DOMESTIC` | `com.ofss.pmts.service.xborder.paymentChain.IMt103UploadProcessor` | `void processNeftOutTxn(IMt103UploadProcessor$Request)` | PaymentChainService.mt103LookupHandler (1) |
| `UPLOAD_TRANSFER_CCY` | `com.ofss.pmts.el.service.IPopTransferCcy` | `IPopTransferCcy$Response modifyCcy(IPopTransferCcy$Request)` | GenericWiresPaymentChainService.lookupTransferCcy (3) |
| `VAT_UNROUND_CUSTOM` | `com.ofss.pmts.service.price.ICustomSkipRoundingTBulk` | `ICustomSkipRoundingTBulk$Response returnUnroundAmt(ICustomSkipRoundingTBulk$Request)` | PricingService.lookupHandlerCustomUnroundAmt (2) |
