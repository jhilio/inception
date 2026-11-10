.ONESHELL:

secrets:
	mkdir -p secrets
	printf '%s' 'db_admin_password' > secrets/db_admin_password.txt
	printf '%s' 'db_user_password' > secrets/db_user_password.txt
	printf '%s' 'db_wp_password' > secrets/db_wp_password.txt
#
	printf '%s' 'wp_admin_password' > secrets/wp_admin_password.txt
	printf '%s' 'wp_user_password' > secrets/wp_user_password.txt
	chmod 600 secrets/*.txt


dir:
	mkdir -p ~/data/wordpressdatabase/
	mkdir -p ~/data/mariadatabase/

up: dir
	cd srcs
	docker compose up -d 

down: dir
	cd srcs
	docker compose down

re: down up

test: dir
	cd srcs
	docker compose down
	docker compose up -d --build 
	docker compose logs -f

log:
	cd srcs
	docker compose logs -f
