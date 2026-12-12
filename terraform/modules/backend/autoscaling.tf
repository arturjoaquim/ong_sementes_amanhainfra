# -------------------------------------------------------------------------
# OTIMIZACAO DE CUSTOS: AGENDAMENTO NOTURNO / FINS DE SEMANA
# -------------------------------------------------------------------------
resource "aws_appautoscaling_target" "ecs_target" {
  count              = var.enable_schedule ? 1 : 0
  max_capacity       = 4
  min_capacity       = 0
  resource_id        = "service/${aws_ecs_cluster.main.name}/${aws_ecs_service.backend.name}"
  scalable_dimension = "ecs:service:DesiredCount"
  service_namespace  = "ecs"
}

# Desliga as tarefas as 22:00 (Segunda a Sexta) e Fins de semana
resource "aws_appautoscaling_scheduled_action" "scale_down" {
  count              = var.enable_schedule ? 1 : 0
  name               = "${var.project_name}-${var.environment}-scale-down"
  service_namespace  = aws_appautoscaling_target.ecs_target[0].service_namespace
  resource_id        = aws_appautoscaling_target.ecs_target[0].resource_id
  scalable_dimension = aws_appautoscaling_target.ecs_target[0].scalable_dimension
  schedule           = "cron(0 22 ? * MON-FRI *)"
  timezone           = var.schedule_timezone

  scalable_target_action {
    min_capacity = 0
    max_capacity = 0
  }
}

# Liga as tarefas as 06:30 da manha (Segunda a Sexta)
resource "aws_appautoscaling_scheduled_action" "scale_up" {
  count              = var.enable_schedule ? 1 : 0
  name               = "${var.project_name}-${var.environment}-scale-up"
  service_namespace  = aws_appautoscaling_target.ecs_target[0].service_namespace
  resource_id        = aws_appautoscaling_target.ecs_target[0].resource_id
  scalable_dimension = aws_appautoscaling_target.ecs_target[0].scalable_dimension
  schedule           = "cron(30 6 ? * MON-FRI *)"
  timezone           = var.schedule_timezone

  scalable_target_action {
    min_capacity = 1
    max_capacity = 4
  }
}
