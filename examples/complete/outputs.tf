output "arn" {
  value       = module.sqs.arn
  description = "The ARN of the SQS queue."
}

output "url" {
  value       = module.sqs.url
  description = "The URL of the SQS queue."
}

output "dlq_arn" {
  value       = module.sqs.dlq_arn
  description = "The ARN of the dead-letter queue."
}

output "tags" {
  value       = module.sqs.tags
  description = "A mapping of tags to assign to the sqs."
}
