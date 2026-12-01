
import { LightningElement } from 'lwc';

import getCases from '@salesforce/apex/CaseManagementController.getCases';
import getCasesPage from '@salesforce/apex/CaseManagementController.getCasesPage';
import updateCaseStatus from '@salesforce/apex/CaseManagementController.updateCaseStatus';
import createCase from '@salesforce/apex/CaseManagementController.createCase';
import updateCase from '@salesforce/apex/CaseManagementController.updateCase';
import deleteCase from '@salesforce/apex/CaseManagementController.deleteCase';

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
    isSaving = false;

    errorMessage;
    showSuggestions = false;
    isBrowseModalOpen = false;
    hasMoreCases = false;
    nextOffset = 0;

    // Create/Edit modal
    isCaseModalOpen = false;
    isEditMode = false;
    selectedCaseId;

    subject = '';
    description = '';
    resolutionNotes = '';
    priority = 'Medium';
    status = 'New';
    origin = 'Web';
    accountId = null;
    contactId = null;

    // Delete confirmation
    isDeleteConfirmOpen = false;
    deleteCaseId;
    deleteCaseSubject = '';

    statusOptions = [
        { label: 'All Statuses', value: 'All' },
        { label: 'New', value: 'New' },
        { label: 'Working', value: 'Working' },
        { label: 'Escalated', value: 'Escalated' },
        { label: 'Closed', value: 'Closed' }
    ];

    caseStatusOptions = [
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

    casePriorityOptions = [
        { label: 'High', value: 'High' },
        { label: 'Medium', value: 'Medium' },
        { label: 'Low', value: 'Low' }
    ];

    originOptions = [
        { label: 'Web', value: 'Web' },
        { label: 'Phone', value: 'Phone' },
        { label: 'Email', value: 'Email' }
    ];

    connectedCallback() {
        this.loadCases();
    }

    // LOAD CASES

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

    // SEARCH AND SUGGESTIONS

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

    // BROWSE CASES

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

    // FILTERS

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

    // UPDATE CASE STATUS
    // Closing a Case opens the edit form so Resolution Notes can be entered.

    async handleStatusUpdate(event) {
        const caseId = event.currentTarget.dataset.id;
        const newStatus = event.detail.value;

        if (!caseId || !newStatus || newStatus === 'All') {
            return;
        }

        const selectedCase = this.cases.find(
            caseRecord => caseRecord.Id === caseId
        );

        if (!selectedCase) {
            return;
        }

        if (newStatus === 'Closed') {
            this.selectedCaseId = selectedCase.Id;
            this.subject = selectedCase.Subject || '';
            this.description = selectedCase.Description || '';
            this.resolutionNotes =
                selectedCase.Resolution_Notes__c || '';
            this.priority = selectedCase.Priority || 'Medium';
            this.status = 'Closed';
            this.origin = selectedCase.Origin || 'Web';

            this.isEditMode = true;
            this.isCaseModalOpen = true;

            this.showToast(
                'Action required',
                'Please enter Resolution Notes before closing this Case.',
                'info'
            );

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

    // CREATE CASE

    handleNewCase() {
        this.resetForm();
        this.isEditMode = false;
        this.isCaseModalOpen = true;
    }

    // EDIT CASE

    handleEditCase(event) {
        const caseId = event.currentTarget.dataset.id;

        const selectedCase = this.cases.find(
            caseRecord => caseRecord.Id === caseId
        );

        if (!selectedCase) {
            return;
        }

        this.selectedCaseId = selectedCase.Id;
        this.subject = selectedCase.Subject || '';
        this.description = selectedCase.Description || '';
        this.resolutionNotes =
            selectedCase.Resolution_Notes__c || '';
        this.priority = selectedCase.Priority || 'Medium';
        this.status = selectedCase.Status || 'New';
        this.origin = selectedCase.Origin || 'Web';

        this.isEditMode = true;
        this.isCaseModalOpen = true;
    }

    // FORM HANDLING

    handleFormChange(event) {
        const fieldName = event.target.dataset.field;

        if (fieldName) {
            this[fieldName] = event.target.value;
        }
    }

    handleAccountChange(event) {
        this.accountId = event.detail.recordId;
    }

    handleContactChange(event) {
        this.contactId = event.detail.recordId;
    }

    handleCloseCaseModal() {
        if (this.isSaving) {
            return;
        }

        this.isCaseModalOpen = false;
        this.resetForm();
    }

    resetForm() {
        this.selectedCaseId = null;
        this.subject = '';
        this.description = '';
        this.resolutionNotes = '';
        this.priority = 'Medium';
        this.status = 'New';
        this.origin = 'Web';
        this.accountId = null;
        this.contactId = null;
        this.isEditMode = false;
    }

    // SAVE CASE: CREATE OR UPDATE

    async handleSaveCase() {
        const inputs = [
            ...this.template.querySelectorAll(
                '[data-required="true"]'
            )
        ];

        const isValid = inputs.reduce(
            (valid, input) => {
                input.reportValidity();
                return valid && input.checkValidity();
            },
            true
        );

        if (!isValid) {
            return;
        }

        if (
            this.status === 'Closed' &&
            !this.resolutionNotes?.trim()
        ) {
            this.showToast(
                'Validation Error',
                'Resolution Notes are required to close a Case.',
                'error'
            );
            return;
        }

        this.isSaving = true;

        try {
            if (this.isEditMode) {
                await updateCase({
                    caseId: this.selectedCaseId,
                    subject: this.subject,
                    description: this.description,
                    resolutionNotes: this.resolutionNotes,
                    priority: this.priority,
                    status: this.status,
                    origin: this.origin
                });

                this.showToast(
                    'Success',
                    'Case updated successfully.',
                    'success'
                );

            } else {
                await createCase({
                    subject: this.subject,
                    description: this.description,
                    resolutionNotes: this.resolutionNotes,
                    priority: this.priority,
                    origin: this.origin,
                    status: this.status,
                    accountId: this.accountId,
                    contactId: this.contactId
                });

                this.showToast(
                    'Success',
                    'Case created successfully.',
                    'success'
                );
            }

            this.isCaseModalOpen = false;
            this.resetForm();

            await this.loadCases();

        } catch (error) {
            this.showToast(
                'Error',
                error?.body?.message || 'Unable to save Case.',
                'error'
            );

        } finally {
            this.isSaving = false;
        }
    }

    // DELETE CASE

    handleDeleteCase(event) {
        const caseId = event.currentTarget.dataset.id;

        const selectedCase = this.cases.find(
            caseRecord => caseRecord.Id === caseId
        );

        if (!selectedCase) {
            return;
        }

        this.deleteCaseId = selectedCase.Id;
        this.deleteCaseSubject = selectedCase.Subject;
        this.isDeleteConfirmOpen = true;
    }

    handleCancelDelete() {
        this.isDeleteConfirmOpen = false;
        this.deleteCaseId = null;
        this.deleteCaseSubject = '';
    }

    async handleConfirmDelete() {
        if (!this.deleteCaseId) {
            return;
        }

        this.isSaving = true;

        try {
            await deleteCase({
                caseId: this.deleteCaseId
            });

            this.showToast(
                'Success',
                'Case deleted successfully.',
                'success'
            );

            this.handleCancelDelete();

            await this.loadCases();

        } catch (error) {
            this.showToast(
                'Error',
                error?.body?.message || 'Unable to delete Case.',
                'error'
            );

        } finally {
            this.isSaving = false;
        }
    }

    // TOAST

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }

    // GETTERS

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

    get modalTitle() {
        return this.isEditMode ? 'Edit Case' : 'Create New Case';
    }

    get saveButtonLabel() {
        return this.isEditMode ? 'Update Case' : 'Create Case';
    }

    get isCreateMode() {
        return !this.isEditMode;
    }
}
