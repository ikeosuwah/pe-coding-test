import boto3
import json
import logging
import os

logger = logging.getLogger()
logger.setLevel(logging.INFO)

ec2 = boto3.client("ec2")
sns = boto3.client("sns")

EC2_INSTANCE_ID = os.environ["EC2_INSTANCE_ID"]
SNS_TOPIC_ARN = os.environ["SNS_TOPIC_ARN"]

def lambda_handler(event, context):
    logger.info("Received alert event: %s", json.dumps(event))

    # Restart EC2 instance
    ec2.reboot_instances(InstanceIds=[EC2_INSTANCE_ID])
    logger.info(f"Reboot initiated for EC2 instance {EC2_INSTANCE_ID}")

    # Send SNS notification
    message = f"EC2 instance {EC2_INSTANCE_ID} was restarted due to high latency on /api/data"
    sns.publish(
        TopicArn=SNS_TOPIC_ARN,
        Subject="EC2 Restart Triggered by Sumo Logic Alert",
        Message=message
    )

    return {
        "statusCode": 200,
        "body": "EC2 reboot triggered and notification sent"
    }
