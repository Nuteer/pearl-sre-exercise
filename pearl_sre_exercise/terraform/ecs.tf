
resource "aws_ecs_cluster" "drafty" {
  name = "drafty-bird-cluster"
}

resource "aws_ecs_service" "drafty_service" {
  name            = "drafty-bird"
  cluster         = aws_ecs_cluster.drafty.id
  desired_count   = 2
  launch_type     = "FARGATE"

  deployment_minimum_healthy_percent = 100
  deployment_maximum_percent         = 200
}
