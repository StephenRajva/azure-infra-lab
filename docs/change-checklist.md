# Change checklist (template)

| Field | Entry |
|---|---|
| Change ID / ticket | |
| Requested by / approved by | |
| Environment | lab / dev (never production without approval) |
| Summary of change | |
| Risk (low/medium/high) and impact | |
| Planned window (IST) | |

## Before
- [ ] Change is made in Bicep (not by clicking in the portal), so the repo stays the source of truth
- [ ] `./scripts/validate.sh` passes (build, lint, validate)
- [ ] `what-if` output reviewed; only the expected resources change
- [ ] Backup recovery point exists from the last 24 hours (for VM changes)
- [ ] Rollback plan written (previous commit / previous parameter value)

## During
- [ ] Deploy with `./scripts/deploy.sh`
- [ ] Watch the deployment in the portal (Subscription → Deployments)

## After (post-change validation)
- [ ] SSH and HTTP checks from the admin IP succeed
- [ ] Heartbeat query shows the VM reporting
- [ ] No unexpected alerts in the next 30 minutes
- [ ] Documentation and diagrams updated; ticket closed with evidence
