# Connecting the API to a database (RDS)

The API stops using its in-memory data and stores users in a PostgreSQL database created with Amazon RDS. The ECS task receives the connection data through environment variables.

## Step 1: Create the RDS PostgreSQL database

I created a PostgreSQL 18 instance named `cloud-template-db` using the "Dev/Test" template, a single instance (no Multi-AZ), class `db.t3.micro` and 20 GiB of `gp3` storage. The master user is `postgres` with a self-managed password, and no initial database name is set, so the default `postgres` database is used. For the network I selected the `amsa2526-vpc` VPC, its DB subnet group, no public access and the existing `amsa2526-DBSecurityGroup` security group. I turned off the RDS proxy, enhanced monitoring and deletion protection, and left Database Insights in standard mode.

![RDS creation form](01_rds_formulario.png)

![Database being created](02_rds_creando.png)

Once it finished, the console confirmed that the database was created.

![Database created](03_rds_creada.png)

## Step 2: Add the environment variables to the task definition

I created revision 2 of the task definition `cloud-template-task` and added these environment variables to the `api` container: `PROD=true`, `DB_USER=postgres`, `DB_HOST` (the RDS endpoint), `DB_PORT=5432`, `DB_NAME=postgres` and `DB_PASSWORD` (typed in the form, so it is not shown in the screenshot). In a real production setup the password should come from AWS Secrets Manager or Parameter Store instead of plain text.

![Environment variables](04_taskdef_env_vars.png)

![Task definition revision 2](05_taskdef_revision2.png)

## Step 3: Update the service

I updated `cloud-template-task-service` to use revision 2 and forced a new deployment. The deployment finished successfully.

![Service updated](06_servicio_actualizado.png)

ECS started a new task with revision 2 and stopped the old one (revision 1), so the new task is the only one running.

![Task running](07_tarea_running.png)

The new task got a new public IP, because it changes with every deployment.

![Public IP of the task](08_tarea_ip_publica.png)

## Step 4: Test the API against the database

I opened the Swagger UI at `http://<public IP>:8000/docs`.

![Swagger UI](09_swagger_docs.png)

I created a user with `POST /users/` and the API answered `201` with the new user and its `id`, which means it was saved in RDS.

![POST /users/](10_post_users_201.png)

Then `GET /users/` returned the stored users with a `200` response, so the data is read back from the database.

![GET /users/](11_get_users_200.png)
