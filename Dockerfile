FROM postgres:15

ENV POSTGRES_DB=cyber_insurance
ENV POSTGRES_USER=postgres
ENV POSTGRES_PASSWORD=postgres

COPY DB/CyberInsu.sql /docker-entrypoint-initdb.d/init.sql
