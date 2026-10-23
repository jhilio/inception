.ONESHELL:

secrets:
	mkdir -p secrets
	printf '%s' 'your_database_password' > secrets/db_password.txt
	printf '%s' 'your_admin_password' > secrets/wp_admin_password.txt
	printf '%s' 'your_user_password' > secrets/wp_password.txt
	chmod 600 secrets/*.txt


up: secrets
	cd srcs
	docker compose up -d 

down:
	cd srcs
	docker compose down

re: down up

test: secrets
	cd srcs
	docker compose down
	docker compose up -d --build 
	docker compose logs -f

log:
	cd srcs
	docker compose logs -f
