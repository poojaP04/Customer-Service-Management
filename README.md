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

## Application Screenshots

### Case Management Interface

**1. Case Management Dashboard**

![Case Management Home](07-Screenshots/01-Case-Management-Home.png)

**2. Create New Case**

![New Case Form](07-Screenshots/02-New-Case-Form.png)

**3. Edit Case**

![Edit Case Form](07-Screenshots/03-Edit-Case-Form.png)

**4. Case Search and Filters**

![Case Search and Filters](07-Screenshots/04-Case-Search-and-Filters.png)

### SLA Management and Queue Assignment

**5. SLA and Queue Assignment**

![SLA and Queue Assignment](07-Screenshots/05-SLA-and-Queue-Assignment.png)

### Case Resolution and Validation

**6. Case Closure Validation**

![Case Closure Validation](07-Screenshots/06-Case-Closure-Validation.png)

**7. Successful Case Closure – Edit Form**

![Successful Case Closure Form](07-Screenshots/07-Successful-Case-Closure.png)

**8. Successful Case Closure – Confirmation**

![Successful Case Closure Confirmation](07-Screenshots/08-Successful-Case-Closure_Success.png)

## Author

**Pooja Parvekar**

Salesforce Developer

[GitHub Repository](https://github.com/poojaP04/Customer-Service-Management)