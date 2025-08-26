--
-- PostgreSQL database dump
--

-- Dumped from database version 16.8 (OnGres 16.8-build-6.41)
-- Dumped by pg_dump version 17.5

--
-- Name: public_mart; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA public_mart;


--
-- Name: mart_sync_success; Type: VIEW; Schema: public_mart; Owner: -
--

CREATE VIEW public_mart.mart_sync_success AS
 WITH sync_status AS (
         SELECT core_airbyte_sync_status.sync_unique_key,
            core_airbyte_sync_status.status,
            core_airbyte_sync_status.volume_rows,
            core_airbyte_sync_status.volume_mb,
            core_airbyte_sync_status.source_connector_name,
            core_airbyte_sync_status.destination_connector_name,
            core_airbyte_sync_status.sync_started,
            core_airbyte_sync_status.sync_updated,
            core_airbyte_sync_status.job_id,
            core_airbyte_sync_status.config_type,
            core_airbyte_sync_status.jobs_created_at,
            core_airbyte_sync_status.event_at,
            core_airbyte_sync_status.jobs_cpu_request,
            core_airbyte_sync_status.jobs_memory_request,
            core_airbyte_sync_status.jobs_source_docker_image,
            core_airbyte_sync_status.jobs_destination_docker_image,
            core_airbyte_sync_status.ended_at,
            core_airbyte_sync_status.standard_sync_summary,
            core_airbyte_sync_status.attempt_volume_mb,
            core_airbyte_sync_status.attempt_volume_rows,
            core_airbyte_sync_status.failure_reasons,
            core_airbyte_sync_status.count_state_messages_from_source,
            core_airbyte_sync_status.count_state_messages_from_destination,
            core_airbyte_sync_status.max_seconds_before_source_state_message_emitted,
            core_airbyte_sync_status.max_seconds_between_state_message_emit_and_commit,
            core_airbyte_sync_status.attempt_id,
            core_airbyte_sync_status.attempt_ended,
            core_airbyte_sync_status.attempt_duration,
            core_airbyte_sync_status.attempt_running,
            core_airbyte_sync_status.attempt_failed,
            core_airbyte_sync_status.attempt_succeeded_first_attempt,
            core_airbyte_sync_status.attempt_succeeded,
            core_airbyte_sync_status.source2destination_name
           FROM public_core.core_airbyte_sync_status
        )
 SELECT source2destination_name,
    count(*) AS total_attempts,
    COALESCE(sum(
        CASE
            WHEN attempt_succeeded THEN 1
            ELSE 0
        END), (0)::bigint) AS attempt_succeeded,
    COALESCE(sum(
        CASE
            WHEN attempt_failed THEN 1
            ELSE 0
        END), (0)::bigint) AS attempt_failed,
    COALESCE(sum(
        CASE
            WHEN attempt_succeeded_first_attempt THEN 1
            ELSE 0
        END), (0)::bigint) AS attempt_succeeded_first_attempt,
    (((COALESCE(sum(
        CASE
            WHEN attempt_succeeded THEN 1
            ELSE 0
        END), (0)::bigint))::numeric * 100.0) / (count(*))::numeric) AS success_rate,
    (((COALESCE(sum(
        CASE
            WHEN attempt_succeeded_first_attempt THEN 1
            ELSE 0
        END), (0)::bigint))::numeric * 100.0) / (count(*))::numeric) AS success_rate_first_attempt,
    COALESCE(sum(
        CASE
            WHEN attempt_running THEN 1
            ELSE 0
        END), (0)::bigint) AS attempt_running,
    sum(attempt_duration) AS sum_attempt_duration,
    sum(volume_rows) AS sum_volume_rows,
    sum(volume_mb) AS sum_volume_mb
   FROM sync_status
  GROUP BY source2destination_name;


--
-- Name: mart_sync_success_day; Type: VIEW; Schema: public_mart; Owner: -
--

CREATE VIEW public_mart.mart_sync_success_day AS
 WITH sync_status AS (
         SELECT core_airbyte_sync_status.sync_unique_key,
            core_airbyte_sync_status.status,
            core_airbyte_sync_status.volume_rows,
            core_airbyte_sync_status.volume_mb,
            core_airbyte_sync_status.source_connector_name,
            core_airbyte_sync_status.destination_connector_name,
            core_airbyte_sync_status.sync_started,
            core_airbyte_sync_status.sync_updated,
            core_airbyte_sync_status.job_id,
            core_airbyte_sync_status.config_type,
            core_airbyte_sync_status.jobs_created_at,
            core_airbyte_sync_status.event_at,
            core_airbyte_sync_status.jobs_cpu_request,
            core_airbyte_sync_status.jobs_memory_request,
            core_airbyte_sync_status.jobs_source_docker_image,
            core_airbyte_sync_status.jobs_destination_docker_image,
            core_airbyte_sync_status.ended_at,
            core_airbyte_sync_status.standard_sync_summary,
            core_airbyte_sync_status.attempt_volume_mb,
            core_airbyte_sync_status.attempt_volume_rows,
            core_airbyte_sync_status.failure_reasons,
            core_airbyte_sync_status.count_state_messages_from_source,
            core_airbyte_sync_status.count_state_messages_from_destination,
            core_airbyte_sync_status.max_seconds_before_source_state_message_emitted,
            core_airbyte_sync_status.max_seconds_between_state_message_emit_and_commit,
            core_airbyte_sync_status.attempt_id,
            core_airbyte_sync_status.attempt_ended,
            core_airbyte_sync_status.attempt_duration,
            core_airbyte_sync_status.attempt_running,
            core_airbyte_sync_status.attempt_failed,
            core_airbyte_sync_status.attempt_succeeded_first_attempt,
            core_airbyte_sync_status.attempt_succeeded,
            core_airbyte_sync_status.source2destination_name
           FROM public_core.core_airbyte_sync_status
        )
 SELECT source2destination_name,
    date(sync_updated) AS sync_updated,
    count(*) AS total_attempts,
    COALESCE(sum(
        CASE
            WHEN attempt_succeeded THEN 1
            ELSE 0
        END), (0)::bigint) AS attempt_succeeded,
    COALESCE(sum(
        CASE
            WHEN attempt_failed THEN 1
            ELSE 0
        END), (0)::bigint) AS attempt_failed,
    COALESCE(sum(
        CASE
            WHEN attempt_succeeded_first_attempt THEN 1
            ELSE 0
        END), (0)::bigint) AS attempt_succeeded_first_attempt,
    (((COALESCE(sum(
        CASE
            WHEN attempt_succeeded THEN 1
            ELSE 0
        END), (0)::bigint))::numeric * 100.0) / (count(*))::numeric) AS success_rate,
    (((COALESCE(sum(
        CASE
            WHEN attempt_succeeded_first_attempt THEN 1
            ELSE 0
        END), (0)::bigint))::numeric * 100.0) / (count(*))::numeric) AS success_rate_first_attempt,
    COALESCE(sum(
        CASE
            WHEN attempt_running THEN 1
            ELSE 0
        END), (0)::bigint) AS attempt_running,
    sum(attempt_duration) AS sum_attempt_duration,
    sum(volume_rows) AS sum_volume_rows,
    sum(volume_mb) AS sum_volume_mb
   FROM sync_status
  GROUP BY source2destination_name, (date(sync_updated));


--
-- PostgreSQL database dump complete
--

