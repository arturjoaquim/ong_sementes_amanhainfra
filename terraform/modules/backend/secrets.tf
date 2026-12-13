# -------------------------------------------------------------------------
# SECRETS DE E-MAIL (SMTP BREVO / AWS SES) E BOOTSTRAP DO ADMINISTRADOR
# Os valores iniciais sao criados vazios e ignorados pelo Terraform apos
# a criacao para que sejam preenchidos manualmente no AWS Secrets Manager.
# -------------------------------------------------------------------------

#trivy:ignore:AVD-AWS-0098 Chave KMS gerenciada pela AWS (aws/secretsmanager) utilizada por otimizacao de custos da ONG ($0 vs $1/mes por CMK).
resource "aws_secretsmanager_secret" "mail_credentials" {
  name                    = "${var.project_name}-${var.environment}-mail-credentials"
  description             = "Credenciais SMTP (Brevo ou AWS SES) usadas pelo backend para envio de e-mails"
  recovery_window_in_days = 7

  tags = {
    Name        = "${var.project_name}-${var.environment}-mail-credentials"
    Environment = var.environment
  }
}

resource "aws_secretsmanager_secret_version" "mail_credentials" {
  secret_id = aws_secretsmanager_secret.mail_credentials.id
  secret_string = jsonencode({
    username = ""
    password = ""
  })

  lifecycle {
    ignore_changes = [secret_string]
  }
}

#trivy:ignore:AVD-AWS-0098 Chave KMS gerenciada pela AWS (aws/secretsmanager) utilizada por otimizacao de custos da ONG ($0 vs $1/mes por CMK).
resource "aws_secretsmanager_secret" "admin_bootstrap" {
  name                    = "${var.project_name}-${var.environment}-admin-bootstrap"
  description             = "Login e e-mail do administrador inicial para provisionamento seguro no primeiro boot"
  recovery_window_in_days = 7

  tags = {
    Name        = "${var.project_name}-${var.environment}-admin-bootstrap"
    Environment = var.environment
  }
}

resource "aws_secretsmanager_secret_version" "admin_bootstrap" {
  secret_id = aws_secretsmanager_secret.admin_bootstrap.id
  secret_string = jsonencode({
    login = ""
    email = ""
  })

  lifecycle {
    ignore_changes = [secret_string]
  }
}
