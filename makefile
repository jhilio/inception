.ONESHELL:
.PHONY: secrets
.SILENT: 

secrets:
	mkdir -p secrets
	printf '%s' 'db_admin_password' > secrets/db_admin_password.txt
	printf '%s' 'db_user_password' > secrets/db_user_password.txt
	printf '%s' 'db_wp_password' > secrets/db_wp_password.txt
#
	printf '%s' 'wp_admin_password' > secrets/wp_admin_password.txt
	printf '%s' 'wp_user_password' > secrets/wp_user_password.txt
	chmod 600 secrets/*.txt
	echo """THIS IS ONLY A TEMPLATE
	PLEASE FILL IN REAL SECRETS"""


dir:
	mkdir -p /home/azur/data/wordpressdatabase/
	mkdir -p /home/azur/data/mariadatabase/
	mkdir -p /home/azur/data/redisdatabase/

up: dir
	cd srcs
	docker compose up -d 

down: dir
	cd srcs
	docker compose down

re: down up


status: 
	cd srcs
	docker compose ps

test: dir
	cd srcs
	docker compose down
	docker compose up -d --build 
	docker compose logs -f

log:
	cd srcs
	docker compose logs -f
