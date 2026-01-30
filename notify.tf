resource "aws_sns_topic" "ec2_alert" {
  name = "ec2_state_change_alerts"
}

resource "aws_sns_topic_subscription" "email_subscription" {
  topic_arn = aws_sns_topic.ec2_alert.arn
  endpoint  = var.email_id
  protocol  = "email"
}

data "aws_iam_policy_document" "lambda_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "lambda_role" {
  name               = "ec2_state_change_lambda_role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
}

data "aws_iam_policy_document" "lambda_policy" {
  statement {
    actions   = ["sns:publish", "logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "lambda_policy" {
  name        = "ec2_state_change_lambda_policy"
  policy      = data.aws_iam_policy_document.lambda_policy.json
  description = "policy for lambda to publish to sns and write logs."
}

resource "aws_iam_role_policy_attachment" "attach_lambda_policy" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}

resource "aws_lambda_function" "ec2_state_change_handler" {
  filename         = "lambda_function.zip"
  function_name    = "ec2_state_change_handler"
  role             = aws_iam_role.lambda_role.arn
  handler          = "lambda_function.lambda_handler"
  runtime          = "python3.9"
  source_code_hash = filebase64sha256("lambda_function.zip")
  environment {
    variables = {
      SNS_TOPIC_ARN = aws_sns_topic.ec2_alert.arn
    }
  }
}

resource "aws_cloudwatch_event_rule" "ec2_state_change_rule" {
  name          = "ec2_state_change_rule"
  description   = "Trigger on EC2 state change"
  event_pattern = <<EOF
  {
    "source": ["aws.ec2"],
    "detail-type": ["EC2 Instance State-change Notification"]
  }
  EOF
}

resource "aws_cloudwatch_event_target" "lambda_target" {
  rule      = aws_cloudwatch_event_rule.ec2_state_change_rule.name
  target_id = "invokeLambda"
  arn       = aws_lambda_function.ec2_state_change_handler.arn
}

resource "aws_lambda_permission" "allow_eventbridge" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.ec2_state_change_handler.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.ec2_state_change_rule.arn
}
