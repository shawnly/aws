Your guide is already in the zip: [OPERATIONS.md](/mnt/project-files/dss-eks/OPERATIONS.md) has all the commands. Below is a short version for your USS integration testing. Run everything on the **admin EC2** (SSM, then `sudo -i`, `cd ~/dss-eks`).

**1. Watch the DSS logs live during a test** (open a second SSM session for this):
```
kubectl logs -l app=dss-core-service --prefix -f --tail=20
```
Your USS calls are spread across 3 DSS pods, so `--prefix` shows which pod logged each line.

**2. Save the logs for each test run.** Pod logs are lost when a pod restarts, so capture them:
```
mkdir -p ~/test-logs
kubectl logs -l app=dss-core-service --prefix -f --tail=-1 > ~/test-logs/dss-$(date +%Y%m%d-%H%M).log &
# ... run your USS test ...
kill %1
grep -i -E 'error|warn' ~/test-logs/dss-*.log | tail -50
```

**3. Stop and start the DSS** (the database keeps running):
```
kubectl scale deployment/dss-core-service --replicas=0     # stop
kubectl scale deployment/dss-core-service --replicas=3     # start
kubectl rollout restart deployment/dss-core-service        # restart, no downtime
kubectl get pods -l app=dss-core-service                   # 3 Running = OK
curl -s https://<domain>/healthy; echo
```

**4. Database status and logs:**
```
kubectl get pods -l app.kubernetes.io/name=cockroachdb     # 3 Running
kubectl logs dss-cockroachdb-0 -c db --tail=100            # also -1 and -2
( source env/test.env; source scripts/crdb-common.sh; crdb_connect
  $SQL -e "SELECT node_id, address, is_live FROM crdb_internal.gossip_liveness l JOIN crdb_internal.gossip_nodes n USING (node_id);"
  $SQL -e "SELECT count(*) FROM scd.subscriptions;" )
```
All 3 nodes should show `is_live = true`. The last line shows test data growing as your USS creates subscriptions.

**5. If a USS call fails, check in this order:**
1. **HTTP code at the USS:** `401` means token problem (`aud`, key, expiry). `403` means missing scope. `400` means bad request body (the response says which field). `5xx` means look at the DSS log.
2. **DSS log** around the time of the failed call: `grep` your saved log for the time or the entity ID.
3. **Events:** `kubectl get events --sort-by=.lastTimestamp | tail -20` shows restarts and failed health checks.
4. **ALB:** target health, from section 1 of `OPERATIONS.md`.

**Before a big test,** take a backup (`scripts/backup-db.sh env/test.env`) so you can return to a known state with `restore-db.sh`.

If you need more detail during testing, the DSS has a full request and response logging switch (`--dump_requests`). It isn't wired into our deploy yet, and I can add it as a test-only option if you want.
