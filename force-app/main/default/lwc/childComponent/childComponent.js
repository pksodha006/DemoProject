import { LightningElement , api} from 'lwc';

export default class ChildComponent extends LightningElement {
    @api childmessage;
    @api childPropmethod;

    @api
    childmsgExport() {
        this.childPropmethod = 'Hello from Child Component';
    }

    handlechildClick() {
        
        this.dispatchEvent(new CustomEvent('sendchild', { 
            detail : 'child click event fired' }));

    }
}