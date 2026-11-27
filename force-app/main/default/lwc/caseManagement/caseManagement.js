
import { LightningElement } from 'lwc';
import getCases from '@salesforce/apex/CaseManagementController.getCases';
import getCasesPage from '@salesforce/apex/CaseManagementController.getCasesPage';
import updateCaseStatus from '@salesforce/apex/CaseManagementController.updateCaseStatus';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const PAGE_SIZE = 50;

export default class CaseManagement extends LightningElement {
    cases = [];
    suggestedCases = [];
    browseCases = [];

    searchKey = '';
    statusFilter = 'All';
    priorityFilter = 'All';

    isLoading = false;
    isLoadingMore = false;
    errorMessage;
    showSuggestions = false;
    isBrowseModalOpen = false;
    hasMoreCases = false;
    nextOffset = 0;

    statusOptions = [
        { label: 'All Statuses', value: 'All' },
        { label: 'New', value: 'New' },
        { label: 'Working', value: 'Working' },
        { label: 'Escalated', value: 'Escalated' },
        { label: 'Closed', value: 'Closed' }
    ];

    priorityOptions = [
        { label: 'All Priorities', value: 'All' },
        { label: 'High', value: 'High' },
        { label: 'Medium', value: 'Medium' },
        { label: 'Low', value: 'Low' }
    ];

    connectedCallback() {
        this.loadCases();
    }

    // Load the first page or reset results after a search/filter change.
    async loadCases() {
        this.isLoading = true;
        this.errorMessage = undefined;
        this.nextOffset = 0;
        this.hasMoreCases = false;

        try {
            const results = await getCasesPage({
                searchKey: this.searchKey,
                statusFilter: this.statusFilter,
                priorityFilter: this.priorityFilter,
                pageSize: PAGE_SIZE,
                offsetValue: 0
            });

            this.cases = results || [];
            this.nextOffset = this.cases.length;
            this.hasMoreCases = this.cases.length === PAGE_SIZE;
        } catch (error) {
            this.cases = [];
            this.errorMessage =
                error?.body?.message || 'Unable to load Cases.';
            this.showToast('Error', this.errorMessage, 'error');
        } finally {
            this.isLoading = false;
        }
    }

    // Append the next page to the existing results.
    async handleLoadMore() {
        if (this.isLoadingMore || !this.hasMoreCases) {
            return;
        }

        this.isLoadingMore = true;

        try {
            const results = await getCasesPage({
                searchKey: this.searchKey,
                statusFilter: this.statusFilter,
                priorityFilter: this.priorityFilter,
                pageSize: PAGE_SIZE,
                offsetValue: this.nextOffset
            });

            const newCases = results || [];
            this.cases = [...this.cases, ...newCases];
            this.nextOffset += newCases.length;
            this.hasMoreCases = newCases.length === PAGE_SIZE;
        } catch (error) {
            this.showToast(
                'Error',
                error?.body?.message || 'Unable to load more Cases.',
                'error'
            );
        } finally {
            this.isLoadingMore = false;
        }
    }

    // Search suggestions
    handleSearchChange(event) {
        this.searchKey = event.target.value;
        this.loadSuggestions();
    }

    handleSearch() {
        this.showSuggestions = false;
        this.loadCases();
    }

    async loadSuggestions() {
        try {
            const results = await getCases({
                searchKey: this.searchKey,
                statusFilter: 'All',
                priorityFilter: 'All'
            });

            this.suggestedCases = (results || []).slice(0, 10);
            this.showSuggestions = true;
        } catch (error) {
            this.suggestedCases = [];
            this.showSuggestions = false;
        }
    }

    handleSearchFocus() {
        this.loadSuggestions();
    }

    handleSearchBlur() {
        setTimeout(() => {
            this.showSuggestions = false;
        }, 200);
    }

    handleSuggestionSelect(event) {
        const caseNumber = event.currentTarget.dataset.caseNumber;

        if (!caseNumber) {
            return;
        }

        this.searchKey = caseNumber;
        this.statusFilter = 'All';
        this.priorityFilter = 'All';
        this.showSuggestions = false;
        this.loadCases();
    }

    // Browse Cases modal
    async handleBrowseCases() {
        this.isLoading = true;
        this.showSuggestions = false;

        try {
            const results = await getCases({
                searchKey: '',
                statusFilter: 'All',
                priorityFilter: 'All'
            });

            this.browseCases = results || [];
            this.isBrowseModalOpen = true;
        } catch (error) {
            this.showToast(
                'Error',
                error?.body?.message || 'Unable to browse Cases.',
                'error'
            );
        } finally {
            this.isLoading = false;
        }
    }

    handleCloseBrowseModal() {
        this.isBrowseModalOpen = false;
    }

    handleBrowseSelect(event) {
        event.preventDefault();
        event.stopPropagation();

        const caseNumber = event.currentTarget.dataset.caseNumber;

        if (!caseNumber) {
            return;
        }

        this.searchKey = caseNumber;
        this.statusFilter = 'All';
        this.priorityFilter = 'All';
        this.showSuggestions = false;
        this.isBrowseModalOpen = false;
        this.loadCases();
    }

    // Filters
    handleStatusChange(event) {
        this.statusFilter = event.detail.value;
        this.loadCases();
    }

    handlePriorityChange(event) {
        this.priorityFilter = event.detail.value;
        this.loadCases();
    }

    handleClearFilters() {
        this.searchKey = '';
        this.statusFilter = 'All';
        this.priorityFilter = 'All';
        this.showSuggestions = false;
        this.loadCases();
    }

    // Update Case status
    async handleStatusUpdate(event) {
        const caseId = event.target.dataset.id;
        const newStatus = event.detail.value;

        if (!caseId || !newStatus || newStatus === 'All') {
            return;
        }

        this.isLoading = true;

        try {
            await updateCaseStatus({
                caseId: caseId,
                newStatus: newStatus
            });

            this.showToast(
                'Success',
                'Case status updated successfully.',
                'success'
            );

            await this.loadCases();
        } catch (error) {
            this.showToast(
                'Error',
                error?.body?.message || 'Unable to update Case status.',
                'error'
            );
        } finally {
            this.isLoading = false;
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({ title, message, variant })
        );
    }

    get hasCases() {
        return this.cases.length > 0;
    }

    get caseCount() {
        return this.cases.length;
    }

    get resultLabel() {
        return this.caseCount === 1 ? 'Case' : 'Cases';
    }

    get hasSuggestions() {
        return this.suggestedCases.length > 0;
    }

    get hasBrowseCases() {
        return this.browseCases.length > 0;
    }

    get allCasesLoaded() {
         return this.cases.length > 0 && !this.hasMoreCases;
    }
}
