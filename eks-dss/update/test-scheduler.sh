export AWS_REGION=us-east-1
ENV=dev
AT=$(TZ=America/Los_Angeles date -v+3M +%Y-%m-%dT%H:%M:00)
for s in app db-1a db-1b db-1c admin; do
  T=$(aws scheduler get-schedule --name dss-$ENV-down-$s --query Target --output json)
  aws scheduler create-schedule --name test-down-$s \
    --schedule-expression "at($AT)" --schedule-expression-timezone America/Los_Angeles \
    --flexible-time-window Mode=OFF --action-after-completion DELETE --target "$T"
done
echo "Fires at $AT"
