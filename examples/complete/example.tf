provider "aws" {
  region = "eu-west-1"
}

data "aws_caller_identity" "current" {}

# Example SNS topic that is allowed to publish to the queue.
resource "aws_sns_topic" "events" {
  name = "sqs-complete-events"
}

module "sqs" {
  source = "./../../"

  name        = "sqs-complete"
  environment = "test"
  label_order = ["name", "environment"]

  visibility_timeout_seconds = 60
  receive_wait_time_seconds  = 20
  message_retention_seconds  = 345600

  # Encryption with the AWS-managed SQS KMS key (takes precedence over SQS-managed SSE).
  kms_master_key_id                 = "alias/aws/sqs"
  kms_data_key_reuse_period_seconds = 3600

  # Dead-letter queue: messages received 5 times without being deleted move here.
  create_dlq                    = true
  dlq_max_receive_count         = 5
  dlq_message_retention_seconds = 1209600

  # Queue policy managed through aws_sqs_queue_policy.
  create_queue_policy = true
  queue_policy_statements = {
    AllowSNSPublish = {
      actions    = ["sqs:SendMessage"]
      principals = [{ type = "Service", identifiers = ["sns.amazonaws.com"] }]
      conditions = [{
        test     = "ArnEquals"
        variable = "aws:SourceArn"
        values   = [aws_sns_topic.events.arn]
      }]
    }
    AllowAccountConsume = {
      actions    = ["sqs:ReceiveMessage", "sqs:DeleteMessage", "sqs:GetQueueAttributes"]
      principals = [{ type = "AWS", identifiers = [format("arn:aws:iam::%s:root", data.aws_caller_identity.current.account_id)] }]
    }
  }
}
