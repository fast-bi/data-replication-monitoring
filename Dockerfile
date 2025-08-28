##
#  Generic dockerfile for dbt image building.
#  See README for operational details
##
FROM bitnami/postgresql:17.5.0
LABEL maintainer=support@fast.bi
USER 0
RUN mkdir fastbi
COPY ./monitoring_schema/  /fastbi/monitoring_schema/
RUN chmod +x /fastbi/monitoring_schema/run_refresh.sh
USER 70


ENTRYPOINT [ "./fastbi/monitoring_schema/run_refresh.sh" ]