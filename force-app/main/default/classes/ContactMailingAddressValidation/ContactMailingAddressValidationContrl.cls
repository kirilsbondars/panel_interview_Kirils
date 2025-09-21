public class ContactMailingAddressValidationContrl {

    @AuraEnabled
    public static Contact validateAddress(Id recordId) {
        try {
            return ContactMailingAddressValidationService.validateContactAddress(recordId);
        } catch (Exception e) {
            System.debug(e.getMessage());
            throw new AuraHandledException('Error validating contact');
        }
    }
}