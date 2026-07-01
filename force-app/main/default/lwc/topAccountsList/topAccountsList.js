import { LightningElement, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { refreshApex } from '@salesforce/apex';
import getTopAccountsByRevenue from '@salesforce/apex/TopAccountsController.getTopAccountsByRevenue';

const COLUMNS = [
    {
        label: 'Account Name',
        fieldName: 'accountUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'Name' },
            target: '_self'
        }
    },
    {
        label: 'Annual Revenue',
        fieldName: 'AnnualRevenue',
        type: 'currency',
        cellAttributes: { alignment: 'left' }
    },
    { label: 'Industry', fieldName: 'Industry', type: 'text' }
];

export default class TopAccountsList extends NavigationMixin(LightningElement) {
    columns = COLUMNS;
    accounts = [];
    error;
    wiredAccountsResult;

    @wire(getTopAccountsByRevenue)
    wiredAccounts(result) {
        this.wiredAccountsResult = result;
        const { data, error } = result;
        if (data) {
            // Add a URL field so the datatable can render name as a record link
            this.accounts = data.map((account) => ({
                ...account,
                accountUrl: `/lightning/r/Account/${account.Id}/view`
            }));
            this.error = undefined;
        } else if (error) {
            this.error = this.reduceError(error);
            this.accounts = [];
        }
    }

    get hasAccounts() {
        return this.accounts.length > 0;
    }

    get showEmptyState() {
        return !this.error && !this.hasAccounts;
    }

    handleRefresh() {
        refreshApex(this.wiredAccountsResult);
    }

    reduceError(error) {
        if (Array.isArray(error?.body)) {
            return error.body.map((e) => e.message).join(', ');
        }
        return error?.body?.message || 'An unexpected error occurred while loading accounts.';
    }
}
