# Deployment Guide – Customer Service Management

## 1. Prerequisites

- Salesforce Developer Edition or compatible Salesforce org.
- Salesforce CLI installed.
- Visual Studio Code.
- Salesforce Extension Pack.
- Git.

## 2. Clone the Repository

```bash
git clone https://github.com/poojaP04/Customer-Service-Management.git
cd Customer-Service-Management
```

## 3. Authorize Salesforce Org

```bash
sf org login web --alias ProjectOrg
```

## 4. Deploy Salesforce Metadata

```bash
sf project deploy start --source-dir force-app --target-org ProjectOrg
```

## 5. Run Apex Tests

```bash
sf apex run test --target-org ProjectOrg --result-format human
```

## 6. Post-Deployment Configuration Checklist

- [ ] Verify Case and Service Request objects.
- [ ] Verify required custom fields.
- [ ] Verify support queues.
- [ ] Activate Case Assignment Flow.
- [ ] Activate SLA Management Flow.
- [ ] Activate SLA Escalation Flow.
- [ ] Verify Case Management Permission Set.
- [ ] Assign the Permission Set to the required user.
- [ ] Verify Apex Class Access.
- [ ] Verify Lightning Web Component.
- [ ] Verify Case Management Lightning page and navigation.

## 7. Post-Deployment Testing

Refer to `05-Testing/Test-Scenarios.md` for functional and Apex testing scenarios.

**Note:** Deployment commands deploy metadata, but org-specific configuration and Flow activation should be verified separately.