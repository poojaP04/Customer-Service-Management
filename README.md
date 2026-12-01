# Customer Service & Case Management Platform

A Salesforce Service Cloud application designed to streamline customer support operations through automated Case management, queue assignment, SLA tracking, escalation, and a custom Lightning Web Component interface.

![Salesforce](https://img.shields.io/badge/Salesforce-Service%20Cloud-00A1E0)
![Apex](https://img.shields.io/badge/Backend-Apex-1798C1)
![LWC](https://img.shields.io/badge/Frontend-LWC-6B5CE7)
![Automation](https://img.shields.io/badge/Automation-Flows-orange)
![GitHub](https://img.shields.io/badge/Version%20Control-GitHub-181717)

---

## 1. Project Overview

The Customer Service & Case Management Platform is a Salesforce Service Cloud project that helps support teams manage customer service requests throughout their lifecycle, from Case creation and assignment to resolution and closure.

The solution combines Salesforce configuration, Apex programming, Lightning Web Components (LWC), Record-Triggered Flows, and Scheduled Flows to automate support processes and improve Case visibility.

### Solution Architecture

![Customer Service Management Architecture](03-Architecture/Solution-Architecture-Diagram.png)

For detailed technical information, see [Solution Architecture](03-Architecture/Solution-Architecture.md).

---

## 2. Key Features

### 2.1 Case Management

- Create, view, edit, search, and delete Cases.
- Search Cases using Case Number or Subject.
- Filter Cases by Status and Priority.
- Display Cases using pagination and Load More functionality.
- Manage Resolution Notes during Case updates and closure.
- Update Case Status through the custom interface.

### 2.2 Automated Case Assignment

Implemented automated Case assignment using Record-Triggered Flows.

Cases are routed to support queues based on Service Category.

**Configured support queues:**
- Technical Support Queue
- Billing Support Queue
- General Support Queue

### 2.3 SLA Management

Implemented priority-based SLA targets.

| Case Priority | SLA Target |
|---|---:|
| High | 4 hours |
| Medium | 24 hours |
| Low | 72 hours |

Key capabilities:
- Automatically calculate SLA targets based on Case Priority.
- Track SLA status.
- Identify SLA breaches.
- Support automated SLA escalation.
- Track Case resolution against SLA targets.

### 2.4 Case Resolution Management

- Track Case Resolution Date.
- Enforce mandatory Resolution Notes before Case closure.
- Validate Case closure using Salesforce Validation Rules.
- Evaluate SLA achievement based on resolution time.
- Track resolved and closed Cases.

### 2.5 Custom Lightning Web Component

Developed a custom Case Management interface using Lightning Web Components.

**Interface capabilities:**
- Case listing and search.
- Status and Priority filters.
- Create Case form.
- Edit Case form.
- Delete Case functionality.
- Pagination and Load More.
- Resolution Notes management.
- Case Status updates.

### 2.6 Security Configuration

Configured Salesforce security components to demonstrate controlled access.

- Dedicated `Case Management User` Permission Set.
- Case Object Permissions.
- Field-Level Security.
- Apex Class Access.
- Apex sharing and user-mode security.

---

## 3. Salesforce Technologies Used

| Category | Technologies |
|---|---|
| Platform | Salesforce Service Cloud |
| Programming | Apex Classes, Apex Triggers |
| Query Language | SOQL |
| Frontend | Lightning Web Components (LWC) |
| Automation | Record-Triggered Flows, Scheduled Flows |
| Data Model | Standard and Custom Objects |
| Assignment | Salesforce Queues |
| Validation | Validation Rules |
| Security | Permission Sets, Field-Level Security |
| Development Tools | VS Code, Salesforce CLI |
| Version Control | Git, GitHub |

---

## 4. Project Architecture and Documentation

The project follows a structured development approach with separate documentation for requirements, architecture, development, testing, and deployment.

- **Business Requirements:** Business objectives and process documentation.
- **Functional Requirements:** Functional specifications, user stories, and acceptance criteria.
- **Architecture:** Solution architecture, technical architecture, data model, and security model.
- **Development:** Apex, Flows, LWC, and implementation planning.
- **Testing:** Functional and Apex test scenarios.
- **Deployment:** Setup and deployment instructions.

---

## 5. Testing

### Apex Unit Testing

Apex test execution completed successfully.

| Test Metric | Result |
|---|---:|
| Total Apex Tests | 25 |
| Passed | 25 |
| Failed | 0 |

### Functional Testing

The following scenarios were manually verified:

- Case creation, editing, and deletion.
- Case search by Subject and Case Number.
- Status and Priority filtering.
- Combined filtering.
- Pagination and Load More.
- Automated queue assignment.
- Priority-based SLA calculations.
- SLA escalation automation.
- Case closure validation.
- Mandatory Resolution Notes.
- Case Resolution Date tracking.
- Custom LWC functionality.

For detailed test scenarios, see [Test Scenarios](05-Testing/Test-Scenarios.md).

---

## 6. Project Setup and Deployment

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

### Deploy Salesforce Metadata

```bash
sf project deploy start --source-dir force-app --target-org ProjectOrg
```

### Run Apex Tests

```bash
sf apex run test --target-org ProjectOrg --result-format human
```

### Post-Deployment Configuration

After deployment:

1. Verify required objects and custom fields.
2. Verify Salesforce queues.
3. Activate the required Flows.
4. Configure Permission Sets and Apex Class Access.
5. Assign the required permissions to users.
6. Verify the Lightning Web Component.
7. Activate and configure the Case Management Lightning page.
8. Execute functional test scenarios.

For detailed instructions, see [Deployment Guide](06-Deployment/Deployment-Guide.md).

---

## 7. Project Structure

```text
Customer-Service-Management/
│
├── 01-Business-Requirements/
│   ├── BRD.md
│   └── Business-Process.md
│
├── 02-Functional-Requirements/
│   ├── Acceptance-Criteria.md
│   ├── FRD.md
│   └── User-Stories.md
│
├── 03-Architecture/
│   ├── Data-Model.md
│   ├── Security-Model.md
│   ├── Solution-Architecture.md
│   ├── Solution-Architecture-Diagram.png
│   └── Technical-Architecture.md
│
├── 04-Development/
│   ├── Apex/
│   ├── Flows/
│   ├── Integrations/
│   ├── LWC/
│   └── Implementation-Plan.md
│
├── 05-Testing/
│   └── Test-Scenarios.md
│
├── 06-Deployment/
│   └── Deployment-Guide.md
│
├── 07-Screenshots/
│   └── Application Screenshots
│
├── config/
├── force-app/
│   └── main/
│       └── default/
│           ├── applications/
│           ├── aura/
│           ├── classes/
│           ├── contentassets/
│           ├── flexipages/
│           ├── flows/
│           ├── layouts/
│           ├── lwc/
│           ├── notificationtypes/
│           ├── objects/
│           ├── permissionsets/
│           ├── queues/
│           ├── staticresources/
│           ├── tabs/
│           └── triggers/
│
├── manifest/
├── scripts/
├── sfdx-project.json
└── README.md
```

---

## 8. Application Screenshots

The following screenshots demonstrate the application's main functionality.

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

---

## 9. Future Enhancements

- REST API integration with external systems.
- Enhanced integration error handling and logging.
- Additional automated test scenarios.
- Enhanced reports and dashboards.
- Extended Case analytics and monitoring.

---

## 10. Author

**Pooja Parvekar**

Salesforce Developer

**GitHub Repository:**  
https://github.com/poojaP04/Customer-Service-Management

**Project Domain:** Salesforce Service Cloud | Case Management | Automation | Apex | LWC