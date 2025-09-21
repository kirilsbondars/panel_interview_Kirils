@IsTest
private class ContactMailingAddressValidationTest {

    static Contact getValidAddressContactUS() {
        return new Contact(
                LastName='Doe',
                FirstName='Joe',
                MailingStreet='1428 Post Aly',
                MailingCity='Seattle',
                MailingPostalCode='98101',
                MailingCountry='US',
                MailingState='WA'
        );

    }

    static Contact getValidAddressContactITL() {
        return new Contact(
                LastName='Doe',
                FirstName='John',
                MailingStreet='De Bleek 7',
                MailingCity='Woerden',
                MailingPostalCode='3447 GV',
                MailingCountry='NL'
        );
    }

    static Contact getInvalidAddressContactUS() {
        return new Contact(
                LastName='Doe',
                FirstName='Joe',
                MailingStreet='Teststraat 1',
                MailingCity='Teststad',
                MailingPostalCode='1234 QA',
                MailingCountry='US',
                MailingState='WA'
        );
    }

    static Contact getInvalidAddressContactITL() {
        return new Contact(
                LastName='Doe',
                FirstName='Joe',
                MailingStreet='Teststraat 1',
                MailingCity='Teststad',
                MailingPostalCode='1234 QA',
                MailingCountry='NL'
        );
    }

    static void setStaticResourceMock(String staticResourceName) {
        StaticResourceCalloutMock mock = new StaticResourceCalloutMock();
        mock.setStaticResource(staticResourceName);
        mock.setStatusCode(200);
        mock.setHeader('Content-Type', 'application/json;charset=UTF-8');
        Test.setMock(HttpCalloutMock.class, mock);
    }

	@IsTest
    static void testValidAddressUS() {
        Contact contact = getValidAddressContactUS();
        insert contact;

        setStaticResourceMock('MockValidAddressUS');
        
        Test.startTest();
        Contact newContact = ContactMailingAddressValidationContrl.validateAddress(contact.Id);
        Test.stopTest();
        
        Assert.areEqual(true, newContact.AddressValid__c);
    }
    
    @IsTest
    public static void testValidAddressITL() {
        Contact contact = getValidAddressContactITL();
        insert contact;

        setStaticResourceMock('MockValidAddressITL');

        Test.startTest();
        Contact newContact = ContactMailingAddressValidationContrl.validateAddress(contact.Id);
        Test.stopTest();
        
        Assert.areEqual(true, newContact.AddressValid__c);
    }
    
    @IsTest
    public static void testInvalidAddressUS() {
        Contact contact = getInvalidAddressContactUS();
        insert contact;
        
        setStaticResourceMock('MockInvalidAddressUS');

        Test.startTest();
        Contact newContact = ContactMailingAddressValidationContrl.validateAddress(contact.Id);
        Test.stopTest();
        
        Assert.areEqual(false, newContact.AddressValid__c);
    }
    
    @IsTest
    public static void testInvalidAddressITL() {
        Contact contact = getInvalidAddressContactITL();
        insert contact;
        
        setStaticResourceMock('MockInvalidAddressITL');

        Test.startTest();
        Contact newContact = ContactMailingAddressValidationContrl.validateAddress(contact.Id);
        Test.stopTest();
        
        Assert.areEqual(false, newContact.AddressValid__c);
    }

    @IsTest
    public static void testValidAddresses() {
        List<Contact> contacts = new List<Contact> {
                getValidAddressContactITL(),
                getValidAddressContactITL()
        };
        insert contacts;

        List<Id> contactIds = new List<Id>();
        for (Contact contact : contacts) {
            contactIds.add(contact.Id);
        }

        setStaticResourceMock('MockValidAddressITL');

        Test.startTest();
        ContactMailingAddressValidationService.validateContactAddressesAsync(contactIds);
        Test.stopTest();

        List<Contact> newContacts = [
                SELECT AddressValid__c
                FROM Contact
        ];

        for (Contact contact : newContacts) {
            Assert.areEqual(true, contact.AddressValid__c);
        }
    }

    @IsTest
    public static void testInvalidAddresses() {
        List<Contact> contacts = new List<Contact> {
                getInvalidAddressContactUS(),
                getInvalidAddressContactUS()
        };
        insert contacts;

        List<Id> contactIds = new List<Id>();
        for (Contact contact : contacts) {
            contactIds.add(contact.Id);
        }

        setStaticResourceMock('MockInvalidAddressUS');

        Test.startTest();
        ContactMailingAddressValidationService.validateContactAddressesAsync(contactIds);
        Test.stopTest();

        List<Contact> newContacts = [
                SELECT AddressValid__c
                FROM Contact
        ];

        for (Contact contact : newContacts) {
            Assert.areEqual(false, contact.AddressValid__c);
        }
    }
}