public without sharing class ContactMailingAddressValidationBatch implements Database.Batchable<SObject>, Database.AllowsCallouts {
    private final List<Id> ids;

    public ContactMailingAddressValidationBatch(List<Id> ids) {
        this.ids = ids;
    }

    public Database.QueryLocator start(Database.BatchableContext context) {
        return Database.getQueryLocator([
                SELECT MailingCountry, MailingPostalCode, MailingState, MailingCity, MailingStreet, AddressValid__c
                FROM Contact
                WHERE Id IN :ids
        ]);
    }

    public void execute(Database.BatchableContext context, List<Contact> records) {
        ContactMailingAddressValidationService.validateContactAddresses(records);
    }

    public void finish(Database.BatchableContext context) {}
}