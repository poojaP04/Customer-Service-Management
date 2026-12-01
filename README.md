# Customer Service & Case Management Platform

A Salesforce Service Cloud project built to streamline customer support operations through automated Case management, queue assignment, SLA tracking, escalation, and a custom Lightning Web Component interface.

## Project Overview

The Customer Service & Case Management Platform helps support teams manage customer Cases throughout their lifecycle, from creation and assignment to resolution and closure.

The solution combines Salesforce configuration, Apex, Lightning Web Components (LWC), and automation using Record-Triggered and Scheduled Flows.

## Key Features

### 1. Case Management
- Create, view, edit, search, and delete Cases.
- Filter Cases by Status and Priority.
- View additional records using pagination and Load More.
- Manage Resolution Notes during Case updates and closure.

### 2. Automated Case Assignment
- Automatically assign Cases to support queues based on Service Category.
- Configured support queues:
  - Technical Support
  - Billing Support
  - General Support

### 3. SLA Management
Priority-based SLA targets:

| Priority | SLA Target |
|---|---:|
| High | 4 hours |
| Medium | 24 hours |
| Low | 72 hours |

- Automatically calculate SLA targets.
- Track SLA status.
- Identify SLA breaches.
- Support automated escalation.

### 4. Case Resolution
- Track Case Resolution Date.
- Validate mandatory Resolution Notes before Case closure.
- Evaluate SLA achievement based on resolution time.

### 5. Custom Lightning Web Component
Developed a custom Case Management interface using LWC with:
- Case listing and search.
- Status and Priority filters.
- Create and Edit forms.
- Delete functionality.
- Pagination.
- Resolution Notes management.

### 6. Security
- Configured a dedicated `Case Management User` Permission Set.
- Configured Case object permissions.
- Configured field-level security.
- Added Apex Class Access.
- Used sharing and user-mode security in Apex.

## Technologies Used

- Salesforce Service Cloud
- Apex Classes and Triggers
- SOQL
- Lightning Web Components (LWC)
- Record-Triggered Flows
- Scheduled Flows
- Salesforce Queues
- Validation Rules
- Permission Sets and Field-Level Security
- Salesforce CLI
- Visual Studio Code
- Git and GitHub

## Testing

- Apex test classes executed successfully.
- 25 Apex tests passed with zero failures.
- Tested Case creation, editing, deletion, searching, and filtering.
- Verified queue assignment.
- Verified priority-based SLA calculations.
- Tested Case closure validation and Resolution Notes.
- Verified LWC functionality and pagination.

## Project Setup

### Prerequisites

- Salesforce Developer Edition or compatible Salesforce org.
- Salesforce CLI.
- Visual Studio Code.
- Salesforce Extension Pack.
- Git.

### Clone the Repository

```bash
git clone https://github.com/poojaP04/Customer-Service-Management.git
```

### Open the Project

```bash
cd Customer-Service-Management
code .
```

### Authorize Your Salesforce Org

```bash
sf org login web --alias ProjectOrg
```

### Deploy the Project

```bash
sf project deploy start --source-dir force-app --target-org ProjectOrg
```

After deployment, configure the required Salesforce components and permissions, and activate the relevant Flows.

## Project Structure

```text
Customer-Service-Management/
│
├── force-app/
│   └── main/
│       └── default/
│           ├── classes/
│           ├── triggers/
│           ├── flows/
│           ├── objects/
│           ├── lwc/
│           └── queues/
│
├── 03-Architecture/
│   └── Solution-Architecture.md
│
├── sfdx-project.json
└── README.md
```

## Future Enhancements

- REST API integration.
- Enhanced error handling and integration logging.
- Additional automated test scenarios.
- Improved reporting and dashboards.

## Author

**Pooja Parvekar**

Salesforce Developer

[GitHub Repository](https://github.com/poojaP04/Customer-Service-Management)