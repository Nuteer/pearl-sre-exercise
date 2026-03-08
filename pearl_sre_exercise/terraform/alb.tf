
resource "aws_lb" "drafty" {
  name               = "drafty-bird-alb"
  load_balancer_type = "application"
  internal           = false
}
