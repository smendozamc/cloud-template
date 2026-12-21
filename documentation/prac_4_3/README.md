# Deploying the ECS service

The API image is stored in a private AWS ECR repository and run on AWS ECS with Fargate, using the lab network created with CloudFormation.

## Step 1: Create the ECR repository and push the image

I created a private ECR repository named `cloud-template` (default encryption, mutable tags) in `us-east-1`. Then I logged Docker into the registry with the AWS CLI credentials, built the image from the Dockerfile of this project, tagged it as `latest` and pushed it. The first screenshot lists the repository and the second one shows the `latest` image inside it.

![ECR repository list](00_ecr_listado_repositorios.png)

![Image pushed to ECR](01_ecr_repositorio.png)

## Step 2: Create the task definition

I created the task definition `cloud-template-task` for AWS Fargate on Linux/X86_64, using the smallest size possible (0.25 vCPU and 0.5 GiB of memory) and the `LabRole` as task and execution role. It has one container named `api` that uses the ECR image and exposes port 8000.

![Task definition](02_ecs_task_definition.png)

## Step 3: Create the service with auto scaling

Before creating the service I deployed the CloudFormation template of the course (`amsa2526` stack), which creates the ECS cluster, the VPC `amsa2526-vpc`, the public subnet and the security group `amsa2526-svc-sg`. In that cluster I created the service `cloud-template-task-service` with the task definition above and 1 desired task. In the network section I selected the `amsa2526-vpc` VPC, the public subnet, the existing security group `amsa2526-svc-sg` and turned the public IP on.

![Service network configuration](03_ecs_servicio_redes.png)

I also enabled service auto scaling with a minimum of 1 and a maximum of 5 tasks, using a target tracking policy on the average CPU utilization (target value 70).

![Service auto scaling](04_ecs_autoscaling.png)

The service was deployed successfully.

![Service created](05_ecs_servicio_creado.png)

## Step 4: Check that the task is running

The task of the service reached the `Running` state. In its network details I got the public IP of the task.

![Task running](06_ecs_tarea_running.png)

![Task public IP](07_ecs_tarea_ip_publica.png)

## Step 5: Test the public API

I opened `http://32.200.123.104:8000/docs` in the browser and the FastAPI documentation of the API was served from the task.

![API docs](08_api_docs_ip_publica.png)

Finally, I sent a `GET /users/` request from the documentation page and the API answered with code 200 and an empty list, because there are no users yet.

![GET /users/ request and response](09_api_get_users.png)
