import { LightningElement, api, track } from 'lwc';
import validateAddress from '@salesforce/apex/ContactMailingAddressValidationContrl.validateAddress';
import { RefreshEvent } from 'lightning/refresh';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class ContactAddressValidation extends LightningElement {
    @api recordId;
    @api objectApiName;
    @track contact;
    @track error;
    @track message;

    handleValidate() {
        validateAddress({ recordId: this.recordId })
            .then((result) => {
                this.contact = result;
                this.message = 'button clicked';
                this.dispatchEvent(new RefreshEvent());

                if (result.AddressValid__c) {
                    this.showSuccess();
                } else {
                    this.showError('Invalid Address');
                }
            })
            .catch((error) => {
                this.error = error;
                this.showError(error.body ? error.body.message : 'Unknown error');
            });
    }

    showSuccess() {
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: 'Valid Address',
                variant: 'success',
                mode: 'dismissable'
            })
        );
    }

    showError(errorMessage) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Error',
                message: errorMessage,
                variant: 'error',
                mode: 'sticky'
            })
        );
    }
}
