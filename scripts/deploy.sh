#!/bin/sh
set -e
export AWS_DEFAULT_REGION=us-east-1
NAME=cicd-demo-$1
sed -e "s|__FAMILY__|$NAME|" -e "s|__IMAGE__|$2|" ecs/taskdef.json > taskdef.tmp.json
ARN=$(aws ecs register-task-definition --cli-input-json file://taskdef.tmp.json --query taskDefinition.taskDefinitionArn --output text)
aws ecs update-service --cluster cicd-demo --service $NAME --task-definition $ARN > /dev/null
aws ecs wait services-stable --cluster cicd-demo --services $NAME
LIVE=$(aws ecs describe-services --cluster cicd-demo --services $NAME --query 'services[0].taskDefinition' --output text)
[ "$LIVE" = "$ARN" ] || { echo "Deploy failed, rolled back"; exit 1; }
