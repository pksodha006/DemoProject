import { LightningElement, track, wire } from 'lwc';
import getOpportunityCount from '@salesforce/apex/OpportunityController.getOpportunityCount';
import getOpportunityviaPagination from '@salesforce/apex/OpportunityController.getOpportunityviaPagination';
import saveLogCSVDownload from '@salesforce/apex/OpportunityController.saveLogCSVDownload';

export default class OppySearchServerSide extends LightningElement 
{
    searchOppyName = '';
    searchCloseDate = '';
    searchAmount = '';
    searchAccountName = '';
    @track filteredOpportunities = [];
    hasSearched = false;

    currentPage = 1;
    pageSize = 10;
    totalPages = 0;
    offsetVal = 0;

    columns = [
        { label: 'Opportunity Name', fieldName: 'Name', type: 'text', selected: true },
        { label: 'Opportunity Description', fieldName: 'Description', type: 'text', selected: true },
        { label: 'Opportunity Close Date', fieldName: 'CloseDate', type: 'date', typeAttributes: { timeZone : 'Asia/Kolkata', day: '2-digit', month: '2-digit', year: 'numeric' }, selected: true },
        { label: 'Opportunity Amount', fieldName: 'Amount', type: 'currency', selected: true },        
        { label: 'Next Steps', fieldName: 'NextStep', type: 'text', selected: true },
        { label: 'Account Name', fieldName: 'AccountName', type: 'text', selected: true }
    ];
    showExportModal = false;
    
    
    @wire(getOpportunityCount, { oppyName: '$searchOppyName', closeDate: '$searchCloseDate', amount: '$searchAmount', accountName: '$searchAccountName' })
    wiredOppyCount({ data, error }) {
        if (data) {
            this.totalPages = Math.ceil(data / this.pageSize);
        } else if (error) {
             this.totalPages = error;
            console.error('Error fetching opportunity count:', error);
        }
    }
    

    connectedCallback() {
        this.getOpportunity();
    }   
    
    async getOpportunity() {
        console.log('Fetching total counts:', this.totalPages, 'Current Page:', this.currentPage, 'Page Size:', this.pageSize);
        this.offsetVal = (this.currentPage - 1) * this.pageSize;

        getOpportunityviaPagination({ oppyName: this.searchOppyName, closeDate: this.searchCloseDate, 
            amount: this.searchAmount, accountName: this.searchAccountName, pageSize: this.pageSize, offsetVal: this.offsetVal })
            .then((result) => {
                this.hasSearched = true;
                this.filteredOpportunities = result.map(opp => ({
                    ...opp,
                    AccountName: opp.Account ? opp.Account.Name : ''
                }));
                this.error = undefined;                
            })
            .catch((error) => {
                this.hasSearched = true;
                this.error = error;
                this.filteredOpportunities = undefined;
            });

    }

    handleOpenExportModal() {
        this.showExportModal = true;
    }

    handleCloseExportModal() {
        this.showExportModal = false;
    }

    handlePrevious() {
        if (this.currentPage > 1) {
            this.currentPage--;
            this.getOpportunity();
        }
    }

    handleNext() {
        if (this.currentPage < this.totalPages) {
            this.currentPage++;
            this.getOpportunity();
        }
    }

    get isPreviousDisabled() {
        return this.currentPage === 1;
    }

    get isNextDisabled() {
        return this.currentPage === this.totalPages;
    }

    handleInputChange(event) {
        const field = event.target.label;
        const value = event.target.value;

        if (field === 'Opportunity Name') {
            this.searchOppyName = value;
        } else if (field === 'Close Date') {
            this.searchCloseDate = value;
        } else if (field === 'Amount') {
            this.searchAmount = value;
        } else if (field === 'Account Name') {
            this.searchAccountName = value;
        }
        this.getOpportunity();
    }

    handleExportColumnSelection(event) {
        const fieldName = event.target.dataset.field;
        const column = this.columns.find(col => col.fieldName === fieldName);
        if (column) {
            column.selected = event.target.checked;
        }
        
    }

    saveExportCSV() {
        const selectedColumns = this.columns.filter(col => col.selected);
        console.log('Selected columns for export:', selectedColumns.length);
        if (selectedColumns.length === 0) {
            alert('Please select at least one column to export.');
            return;
        }
        
        const headers = selectedColumns.map(col => col.label).join(',');
        console.log('Selected headers for export:', headers);   
        saveLogCSVDownload({            
            oppyName: this.searchOppyName || '',
            closeDate: this.searchCloseDate || '',
            amount: this.searchAmount || '',
            accountName: this.searchAccountName || '',            
            selectedColumns: headers
        })
        .then((result) => {
            console.log('CSV download logged successfully', result);            
            // Close modal
            this.showExportModal = false;
        })
        .catch((error) => {
            console.error('Error logging CSV download:', error);
            alert('Warning: Could not log download, but file will still download.');
            // Still proceed with download even if logging fails
            this.downloadCSV(csv, fileName);
            this.showExportModal = false;
        });

    
    }


}