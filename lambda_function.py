import json
import boto3

sns = boto3.client('sns')
TOPIC_ARN="<SNS_TOPIC_ARN_PLACEHOLDER>"

def lambda_handler(event, context):
    print("event", json.dumps(event))

    try:
        instance_id = event["detail"]["instance-id"]
        new_state = event["detail"]["state"]
        message = f"ec2 Instance {instance_id} changed state to {new_state}"
        subject = f"ec2 state change Alert: {instance_id}"

        sns.publish(
            TopicArn=TOPIC_ARN,
            Message=message,
            Subject=subject
        )
        return {"statuscode":200 , "body":message}
    except Exception as e :
        print("error:",str(e))
        raise e