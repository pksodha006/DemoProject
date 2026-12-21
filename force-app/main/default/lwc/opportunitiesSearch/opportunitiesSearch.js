import { LightningElement, track, wire } from 'lwc';
import getOpportunities from '@salesforce/apex/OpportunityController.getOpportunities';
import logCSVDownload from '@salesforce/apex/OpportunityController.logCSVDownload';

export default class OpportunitiesSearch extends LightningElement {
    
    searchOppyName = '';
    searchCloseDate = '';
    searchAmount = '';
    searchAccountName = '';
    @track filteredOpportunities = [];
    hasSearched = false;

    @track paginatedData = [];
    currentPage = 1;
    pageSize = 10;
    totalPages = 0;


    columns = [
        { label: 'Opportunity Name', fieldName: 'Name', type: 'text', selected: true },
        { label: 'Opportunity Description', fieldName: 'Description', type: 'text', selected: true },
        { label: 'Opportunity Close Date', fieldName: 'CloseDate', type: 'date', typeAttributes: { timeZone : 'Asia/Kolkata', day: '2-digit', month: '2-digit', year: 'numeric' }, selected: true },
        { label: 'Opportunity Amount', fieldName: 'Amount', type: 'currency', selected: true },        
        { label: 'Next Steps', fieldName: 'NextStep', type: 'text', selected: true },
        { label: 'Account Name', fieldName: 'AccountName', type: 'text', selected: true }
    ];
    showExportModal = false;
   
    @wire(getOpportunities, { oppyName: '$searchOppyName', closeDate: '$searchCloseDate', amount: '$searchAmount', accountName: '$searchAccountName' }) 
    wiredOppyData({ data, error }) {
        if (data) {
            this.hasSearched = true;
            this.filteredOpportunities = data.map(opp => ({
                    ...opp,
                    AccountName: opp.Account ? opp.Account.Name : ''
                }));
            this.totalPages = Math.ceil(data.length / this.pageSize);
            this.updatePaginatedData();
        }   
        else if (error) {
            console.error('Error fetching accounts:', error);
        }      
    }
    
    updatePaginatedData() {
        const start = (this.currentPage - 1) * this.pageSize;
        const end = this.currentPage * this.pageSize;
        
        console.log('res filter before slice Len-> ',this.filteredOpportunities.length);       
        this.paginatedData = this.filteredOpportunities.slice(start, end);
        console.log('res filter filter after slice Len-> ',this.paginatedData.length);
    }

    handlePrevious() {
        if (this.currentPage > 1) {
            this.currentPage--;
            this.updatePaginatedData();
        }
    }

    handleNext() {
        if (this.currentPage < this.totalPages) {
            this.currentPage++;
            this.updatePaginatedData();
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
        this.currentPage = 1;
        this.updatePaginatedData();
    }

    /*
    handleSearch() {
        //this.hasSearched = true;
        
        getOpportunities({ oppyName: this.searchOppyName, closeDate: this.searchCloseDate, 
            amount: this.searchAmount, accountName: this.searchAccountName })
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
    */
    
    handleOpenExportModal() {
        this.showExportModal = true;
    }

    handleCloseExportModal() {
        this.showExportModal = false;
    }

    handleColumnSelection(event) {
        const fieldName = event.target.dataset.field;
        const column = this.columns.find(col => col.fieldName === fieldName);
        if (column) {
            column.selected = event.target.checked;
        }
    }

    handleExportCSV() {       
        const selectedColumns = this.columns.filter(col => col.selected);
        console.log('Selected columns for export:', selectedColumns);
        if (selectedColumns.length === 0) {
            alert('Please select at least one column to export.');
            return;
        }

        // Create CSV header
        const headers = selectedColumns.map(col => col.label).join(',');
        console.log('Selected headers for export:', headers);        
        // Create CSV rows
        const rows = this.filteredOpportunities.map(opp => {
            return selectedColumns.map(col => {
                let value = opp[col.fieldName];
                // Handle empty values
                if (value === null || value === undefined) {
                    value = '';
                }
                // Wrap values in quotes to handle commas and line breaks
                return `"${value}"`;
            }).join(',');
        });

        // Combine header and rows
        const csv = [headers, ...rows].join('\n');

        // Generate filename
        const fileName = 'Opportunities_Search_' + new Date().toISOString() + '.csv';
        
        // Log the CSV download to Salesforce
        logCSVDownload({
            csvContent: csv,
            oppyName: this.searchOppyName || '',
            closeDate: this.searchCloseDate || '',
            amount: this.searchAmount || '',
            accountName: this.searchAccountName || '',            
            fileName: fileName
        })
        .then((result) => {
            console.log('CSV download logged successfully', result);
            // Proceed with download after logging
            this.downloadCSV(csv, fileName);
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

    downloadCSV(csv, fileName) {
        // Create blob and download
        const element = document.createElement('a');
        element.href = 'data:text/csv;charset=utf-8,' + encodeURIComponent(csv);
        element.download = fileName;
        document.body.appendChild(element);
        element.click();
        document.body.removeChild(element);
    }
   
}