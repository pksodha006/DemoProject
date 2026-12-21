import { LightningElement } from 'lwc';

export default class ParentComponent extends LightningElement {
    childtoparentdmsg;
    handleparentClick() {
        this.template.querySelector('c-child-component').childmsgExport();       
    }

    handlesendChild(event) {
        alert('Child Event Fired=>> ' +event.detail);
        this.childtoparentdmsg = event.detail;
    }
}