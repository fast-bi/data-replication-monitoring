--
-- PostgreSQL database dump
--

-- Dumped from database version 16.8 (OnGres 16.8-build-6.41)
-- Dumped by pg_dump version 17.5

--
-- Name: public_core; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA public_core;


--
-- Name: join_cloud_attempts_jobs; Type: VIEW; Schema: public_core; Owner: -
--

CREATE VIEW public_core.join_cloud_attempts_jobs AS
 WITH attempts_raw_data AS (
         SELECT stg_airbyte__attempts.sync_unique_key,
            stg_airbyte__attempts.id,
            stg_airbyte__attempts.job_id,
            stg_airbyte__attempts.output,
            stg_airbyte__attempts.status,
            stg_airbyte__attempts.log_path,
            stg_airbyte__attempts.attempt_id,
            stg_airbyte__attempts.temporal_workflow_id,
            stg_airbyte__attempts.standard_sync_summary,
            stg_airbyte__attempts.volume_rows,
            stg_airbyte__attempts.volume_mb,
            stg_airbyte__attempts.number_of_streams,
            stg_airbyte__attempts.count_state_messages_from_source,
            stg_airbyte__attempts.count_state_messages_from_destination,
            stg_airbyte__attempts.max_seconds_before_source_state_message_emitted,
            stg_airbyte__attempts.mean_seconds_before_source_state_message_emitted,
            stg_airbyte__attempts.max_seconds_between_state_message_emit_and_commit,
            stg_airbyte__attempts.ean_seconds_between_state_message_emit_and_commit,
            stg_airbyte__attempts.failure_reasons,
            stg_airbyte__attempts.failure_type,
            stg_airbyte__attempts.failure_origin,
            stg_airbyte__attempts.internal_message,
            stg_airbyte__attempts.external_message,
            stg_airbyte__attempts.created_at,
            stg_airbyte__attempts.ended_at,
            stg_airbyte__attempts.updated_at,
            stg_airbyte__attempts.loaded_at,
            stg_airbyte__attempts.dt
           FROM public_staging.stg_airbyte__attempts__mtr stg_airbyte__attempts
        ), jobs_raw_data AS (
         SELECT stg_airbyte__jobs.job_id,
            stg_airbyte__jobs.connection_id,
            stg_airbyte__jobs.status,
            stg_airbyte__jobs.config_type,
            stg_airbyte__jobs.namespace_definition,
            stg_airbyte__jobs.namespace_format,
            stg_airbyte__jobs.prefix,
            stg_airbyte__jobs.source_configuration,
            stg_airbyte__jobs.destination_configuration,
            stg_airbyte__jobs.configured_airbyte_catalog,
            stg_airbyte__jobs.source_docker_image,
            stg_airbyte__jobs.destination_docker_image,
            stg_airbyte__jobs.state,
            stg_airbyte__jobs.resource_requirements,
            stg_airbyte__jobs.cpu_request,
            stg_airbyte__jobs.memory_request,
            stg_airbyte__jobs.created_at,
            stg_airbyte__jobs.updated_at,
            stg_airbyte__jobs.dt
           FROM public_staging.stg_airbyte__jobs__mtr stg_airbyte__jobs
        ), attempts_data AS (
         SELECT DISTINCT attempts_raw_data.id,
            attempts_raw_data.dt,
            attempts_raw_data.job_id,
            attempts_raw_data.output,
            attempts_raw_data.status,
            attempts_raw_data.log_path,
            attempts_raw_data.attempt_id,
            attempts_raw_data.temporal_workflow_id,
            (attempts_raw_data.standard_sync_summary)::text AS standard_sync_summary,
            attempts_raw_data.volume_rows,
            attempts_raw_data.volume_mb,
            attempts_raw_data.sync_unique_key,
            attempts_raw_data.count_state_messages_from_source,
            attempts_raw_data.count_state_messages_from_destination,
            attempts_raw_data.max_seconds_before_source_state_message_emitted,
            attempts_raw_data.mean_seconds_before_source_state_message_emitted,
            attempts_raw_data.max_seconds_between_state_message_emit_and_commit,
            attempts_raw_data.ean_seconds_between_state_message_emit_and_commit,
            attempts_raw_data.failure_type,
            attempts_raw_data.failure_origin,
            attempts_raw_data.internal_message,
            attempts_raw_data.external_message,
            attempts_raw_data.created_at,
            attempts_raw_data.updated_at,
            attempts_raw_data.ended_at
           FROM attempts_raw_data
        ), attempts_incl_row_num AS (
         SELECT attempts_raw_data.sync_unique_key,
            attempts_raw_data.job_id,
            attempts_raw_data.attempt_id,
            attempts_raw_data.failure_reasons,
            attempts_raw_data.dt,
            row_number() OVER (PARTITION BY attempts_raw_data.sync_unique_key, attempts_raw_data.job_id, attempts_raw_data.attempt_id, attempts_raw_data.temporal_workflow_id ORDER BY attempts_raw_data.dt DESC, attempts_raw_data.updated_at DESC, attempts_raw_data.ended_at DESC, attempts_raw_data.loaded_at DESC) AS seq
           FROM attempts_raw_data
        ), attempts_failure_reasons_data AS (
         SELECT attempts_incl_row_num.sync_unique_key,
            attempts_incl_row_num.job_id,
            attempts_incl_row_num.attempt_id,
            attempts_incl_row_num.failure_reasons,
            attempts_incl_row_num.dt
           FROM attempts_incl_row_num
          WHERE (attempts_incl_row_num.seq = 1)
        ), jobs_data AS (
         SELECT DISTINCT jobs_raw_data.job_id,
            jobs_raw_data.connection_id,
            jobs_raw_data.status,
            jobs_raw_data.config_type,
            jobs_raw_data.namespace_definition,
            jobs_raw_data.namespace_format,
            jobs_raw_data.prefix,
            jobs_raw_data.source_configuration,
            jobs_raw_data.destination_configuration,
            jobs_raw_data.configured_airbyte_catalog,
            jobs_raw_data.source_docker_image,
            jobs_raw_data.destination_docker_image,
            jobs_raw_data.state,
            jobs_raw_data.resource_requirements,
            jobs_raw_data.created_at,
            jobs_raw_data.updated_at,
            jobs_raw_data.dt,
                CASE
                    WHEN (jobs_raw_data.cpu_request = '{}'::text) THEN NULL::text
                    ELSE jobs_raw_data.cpu_request
                END AS cpu_request,
                CASE
                    WHEN (jobs_raw_data.memory_request = '{}'::text) THEN NULL::text
                    ELSE jobs_raw_data.memory_request
                END AS memory_request
           FROM jobs_raw_data
        ), attempt_columns AS (
         SELECT attempts_data.sync_unique_key,
            jobs_data.connection_id,
            jobs_data.job_id,
            jobs_data.config_type,
            attempts_data.dt,
            jobs_data.created_at AS jobs_created_at,
            attempts_data.created_at AS event_at,
            jobs_data.cpu_request AS jobs_cpu_request,
            jobs_data.memory_request AS jobs_memory_request,
            jobs_data.source_docker_image AS jobs_source_docker_image,
            jobs_data.destination_docker_image AS jobs_destination_docker_image,
            attempts_data.ended_at,
            attempts_data.standard_sync_summary,
            attempts_data.volume_mb AS attempt_volume_mb,
            attempts_data.volume_rows AS attempt_volume_rows,
            attempts_failure_reasons_data.failure_reasons,
            attempts_data.count_state_messages_from_source,
            attempts_data.count_state_messages_from_destination,
            attempts_data.max_seconds_before_source_state_message_emitted,
            attempts_data.max_seconds_between_state_message_emit_and_commit,
            (attempts_data.attempt_id + 1) AS attempt_id,
            (attempts_data.ended_at IS NOT NULL) AS attempt_ended,
            date_part('epoch'::text, (attempts_data.ended_at - attempts_data.created_at)) AS attempt_duration,
            (attempts_data.status = 'running'::public.attempt_status) AS attempt_running,
            (attempts_data.status = 'failed'::public.attempt_status) AS attempt_failed,
            ((attempts_data.status = 'succeeded'::public.attempt_status) AND (attempts_data.attempt_id = 0)) AS attempt_succeeded_first_attempt,
            (attempts_data.status = 'succeeded'::public.attempt_status) AS attempt_succeeded
           FROM ((attempts_data
             LEFT JOIN attempts_failure_reasons_data ON (((attempts_data.job_id = attempts_failure_reasons_data.job_id) AND (attempts_data.attempt_id = attempts_failure_reasons_data.attempt_id) AND (attempts_data.sync_unique_key = attempts_failure_reasons_data.sync_unique_key) AND (attempts_data.dt = attempts_failure_reasons_data.dt))))
             JOIN jobs_data ON (((attempts_data.job_id = jobs_data.job_id) AND (jobs_data.dt >= (attempts_data.dt - '4 days'::interval day)))))
        )
 SELECT sync_unique_key,
    connection_id,
    job_id,
    config_type,
    dt,
    jobs_created_at,
    event_at,
    jobs_cpu_request,
    jobs_memory_request,
    jobs_source_docker_image,
    jobs_destination_docker_image,
    ended_at,
    standard_sync_summary,
    attempt_volume_mb,
    attempt_volume_rows,
    failure_reasons,
    count_state_messages_from_source,
    count_state_messages_from_destination,
    max_seconds_before_source_state_message_emitted,
    max_seconds_between_state_message_emit_and_commit,
    attempt_id,
    attempt_ended,
    attempt_duration,
    attempt_running,
    attempt_failed,
    attempt_succeeded_first_attempt,
    attempt_succeeded
   FROM attempt_columns;


--
-- Name: core_airbyte_sync_status; Type: VIEW; Schema: public_core; Owner: -
--

CREATE VIEW public_core.core_airbyte_sync_status AS
 WITH jobs AS (
         SELECT stg_airbyte__jobs.job_id,
            stg_airbyte__jobs.connection_id,
            stg_airbyte__jobs.status,
            stg_airbyte__jobs.config_type,
            stg_airbyte__jobs.namespace_definition,
            stg_airbyte__jobs.namespace_format,
            stg_airbyte__jobs.prefix,
            stg_airbyte__jobs.source_configuration,
            stg_airbyte__jobs.destination_configuration,
            stg_airbyte__jobs.configured_airbyte_catalog,
            stg_airbyte__jobs.source_docker_image,
            stg_airbyte__jobs.destination_docker_image,
            stg_airbyte__jobs.state,
            stg_airbyte__jobs.resource_requirements,
            stg_airbyte__jobs.cpu_request,
            stg_airbyte__jobs.memory_request,
            stg_airbyte__jobs.created_at,
            stg_airbyte__jobs.updated_at,
            stg_airbyte__jobs.dt
           FROM public_staging.stg_airbyte__jobs__mtr stg_airbyte__jobs
        ), connection AS (
         SELECT stg_airbyte__connection.connection_id,
            stg_airbyte__connection.name,
            stg_airbyte__connection.manual,
            stg_airbyte__connection.prefix,
            stg_airbyte__connection.status,
            stg_airbyte__connection.catalog,
            stg_airbyte__connection.schedule,
            stg_airbyte__connection.source_id,
            stg_airbyte__connection.destination_id,
            stg_airbyte__connection.namespace_format,
            stg_airbyte__connection.namespace_definition,
            stg_airbyte__connection.resource_requirements,
            stg_airbyte__connection.time_unit,
            stg_airbyte__connection.units
           FROM public_staging.stg_airbyte__connection__mtr stg_airbyte__connection
        ), actor AS (
         SELECT stg_airbyte__actor.connector_id,
            stg_airbyte__actor.connector_name,
            stg_airbyte__actor.tombstone,
            stg_airbyte__actor.connector_type,
            stg_airbyte__actor.workspace_id,
            stg_airbyte__actor.configuration,
            stg_airbyte__actor.connector_definition_id
           FROM public_staging.stg_airbyte__actor__mtr stg_airbyte__actor
        ), attempts AS (
         SELECT stg_airbyte__attempts.sync_unique_key,
            stg_airbyte__attempts.id,
            stg_airbyte__attempts.job_id,
            stg_airbyte__attempts.output,
            stg_airbyte__attempts.status,
            stg_airbyte__attempts.log_path,
            stg_airbyte__attempts.attempt_id,
            stg_airbyte__attempts.temporal_workflow_id,
            stg_airbyte__attempts.standard_sync_summary,
            stg_airbyte__attempts.volume_rows,
            stg_airbyte__attempts.volume_mb,
            stg_airbyte__attempts.number_of_streams,
            stg_airbyte__attempts.count_state_messages_from_source,
            stg_airbyte__attempts.count_state_messages_from_destination,
            stg_airbyte__attempts.max_seconds_before_source_state_message_emitted,
            stg_airbyte__attempts.mean_seconds_before_source_state_message_emitted,
            stg_airbyte__attempts.max_seconds_between_state_message_emit_and_commit,
            stg_airbyte__attempts.ean_seconds_between_state_message_emit_and_commit,
            stg_airbyte__attempts.failure_reasons,
            stg_airbyte__attempts.failure_type,
            stg_airbyte__attempts.failure_origin,
            stg_airbyte__attempts.internal_message,
            stg_airbyte__attempts.external_message,
            stg_airbyte__attempts.created_at,
            stg_airbyte__attempts.ended_at,
            stg_airbyte__attempts.updated_at,
            stg_airbyte__attempts.loaded_at,
            stg_airbyte__attempts.dt
           FROM public_staging.stg_airbyte__attempts__mtr stg_airbyte__attempts
        ), attempts_jobs AS (
         SELECT join_cloud_attempts_jobs.sync_unique_key,
            join_cloud_attempts_jobs.connection_id,
            join_cloud_attempts_jobs.job_id,
            join_cloud_attempts_jobs.config_type,
            join_cloud_attempts_jobs.dt,
            join_cloud_attempts_jobs.jobs_created_at,
            join_cloud_attempts_jobs.event_at,
            join_cloud_attempts_jobs.jobs_cpu_request,
            join_cloud_attempts_jobs.jobs_memory_request,
            join_cloud_attempts_jobs.jobs_source_docker_image,
            join_cloud_attempts_jobs.jobs_destination_docker_image,
            join_cloud_attempts_jobs.ended_at,
            join_cloud_attempts_jobs.standard_sync_summary,
            join_cloud_attempts_jobs.attempt_volume_mb,
            join_cloud_attempts_jobs.attempt_volume_rows,
            join_cloud_attempts_jobs.failure_reasons,
            join_cloud_attempts_jobs.count_state_messages_from_source,
            join_cloud_attempts_jobs.count_state_messages_from_destination,
            join_cloud_attempts_jobs.max_seconds_before_source_state_message_emitted,
            join_cloud_attempts_jobs.max_seconds_between_state_message_emit_and_commit,
            join_cloud_attempts_jobs.attempt_id,
            join_cloud_attempts_jobs.attempt_ended,
            join_cloud_attempts_jobs.attempt_duration,
            join_cloud_attempts_jobs.attempt_running,
            join_cloud_attempts_jobs.attempt_failed,
            join_cloud_attempts_jobs.attempt_succeeded_first_attempt,
            join_cloud_attempts_jobs.attempt_succeeded
           FROM public_core.join_cloud_attempts_jobs
        ), attempt_data AS (
         SELECT attempts.sync_unique_key,
            jobs.status,
            attempts.volume_rows,
            attempts.volume_mb,
            actor_source.connector_name AS source_connector_name,
            actor_destination.connector_name AS destination_connector_name,
            jobs.created_at AS sync_started,
            jobs.updated_at AS sync_updated,
            attempts_jobs.job_id,
            attempts_jobs.config_type,
            attempts_jobs.jobs_created_at,
            attempts_jobs.event_at,
            attempts_jobs.jobs_cpu_request,
            attempts_jobs.jobs_memory_request,
            attempts_jobs.jobs_source_docker_image,
            attempts_jobs.jobs_destination_docker_image,
            attempts_jobs.ended_at,
            attempts_jobs.standard_sync_summary,
            attempts_jobs.attempt_volume_mb,
            attempts_jobs.attempt_volume_rows,
            attempts_jobs.failure_reasons,
            attempts_jobs.count_state_messages_from_source,
            attempts_jobs.count_state_messages_from_destination,
            attempts_jobs.max_seconds_before_source_state_message_emitted,
            attempts_jobs.max_seconds_between_state_message_emit_and_commit,
            attempts_jobs.attempt_id,
            attempts_jobs.attempt_ended,
            attempts_jobs.attempt_duration,
            attempts_jobs.attempt_running,
            attempts_jobs.attempt_failed,
            attempts_jobs.attempt_succeeded_first_attempt,
            attempts_jobs.attempt_succeeded,
            (((actor_source.connector_name)::text || '->'::text) || (actor_destination.connector_name)::text) AS source2destination_name
           FROM (((((jobs
             LEFT JOIN attempts ON ((jobs.job_id = attempts.job_id)))
             LEFT JOIN connection ON ((jobs.connection_id = connection.connection_id)))
             LEFT JOIN actor actor_source ON ((connection.source_id = actor_source.connector_id)))
             LEFT JOIN actor actor_destination ON ((connection.destination_id = actor_destination.connector_id)))
             LEFT JOIN attempts_jobs ON ((attempts.sync_unique_key = attempts_jobs.sync_unique_key)))
        )
 SELECT sync_unique_key,
    status,
    volume_rows,
    volume_mb,
    source_connector_name,
    destination_connector_name,
    sync_started,
    sync_updated,
    job_id,
    config_type,
    jobs_created_at,
    event_at,
    jobs_cpu_request,
    jobs_memory_request,
    jobs_source_docker_image,
    jobs_destination_docker_image,
    ended_at,
    standard_sync_summary,
    attempt_volume_mb,
    attempt_volume_rows,
    failure_reasons,
    count_state_messages_from_source,
    count_state_messages_from_destination,
    max_seconds_before_source_state_message_emitted,
    max_seconds_between_state_message_emit_and_commit,
    attempt_id,
    attempt_ended,
    attempt_duration,
    attempt_running,
    attempt_failed,
    attempt_succeeded_first_attempt,
    attempt_succeeded,
    source2destination_name
   FROM attempt_data;


--
-- Name: join_cloud_attempts_jobs_24h; Type: VIEW; Schema: public_core; Owner: -
--

CREATE VIEW public_core.join_cloud_attempts_jobs_24h AS
 WITH attempts_raw_data AS (
         SELECT stg_airbyte__attempts.sync_unique_key,
            stg_airbyte__attempts.id,
            stg_airbyte__attempts.job_id,
            stg_airbyte__attempts.output,
            stg_airbyte__attempts.status,
            stg_airbyte__attempts.log_path,
            stg_airbyte__attempts.attempt_id,
            stg_airbyte__attempts.temporal_workflow_id,
            stg_airbyte__attempts.standard_sync_summary,
            stg_airbyte__attempts.volume_rows,
            stg_airbyte__attempts.volume_mb,
            stg_airbyte__attempts.number_of_streams,
            stg_airbyte__attempts.count_state_messages_from_source,
            stg_airbyte__attempts.count_state_messages_from_destination,
            stg_airbyte__attempts.max_seconds_before_source_state_message_emitted,
            stg_airbyte__attempts.mean_seconds_before_source_state_message_emitted,
            stg_airbyte__attempts.max_seconds_between_state_message_emit_and_commit,
            stg_airbyte__attempts.ean_seconds_between_state_message_emit_and_commit,
            stg_airbyte__attempts.failure_reasons,
            stg_airbyte__attempts.failure_type,
            stg_airbyte__attempts.failure_origin,
            stg_airbyte__attempts.internal_message,
            stg_airbyte__attempts.external_message,
            stg_airbyte__attempts.created_at,
            stg_airbyte__attempts.ended_at,
            stg_airbyte__attempts.updated_at,
            stg_airbyte__attempts.loaded_at,
            stg_airbyte__attempts.dt
           FROM public_staging.stg_airbyte__attempts__mtr stg_airbyte__attempts
          WHERE ((stg_airbyte__attempts.created_at >= (now() - '24:00:00'::interval)) AND (stg_airbyte__attempts.created_at <= now()))
        ), jobs_raw_data AS (
         SELECT stg_airbyte__jobs.job_id,
            stg_airbyte__jobs.connection_id,
            stg_airbyte__jobs.status,
            stg_airbyte__jobs.config_type,
            stg_airbyte__jobs.namespace_definition,
            stg_airbyte__jobs.namespace_format,
            stg_airbyte__jobs.prefix,
            stg_airbyte__jobs.source_configuration,
            stg_airbyte__jobs.destination_configuration,
            stg_airbyte__jobs.configured_airbyte_catalog,
            stg_airbyte__jobs.source_docker_image,
            stg_airbyte__jobs.destination_docker_image,
            stg_airbyte__jobs.state,
            stg_airbyte__jobs.resource_requirements,
            stg_airbyte__jobs.cpu_request,
            stg_airbyte__jobs.memory_request,
            stg_airbyte__jobs.created_at,
            stg_airbyte__jobs.updated_at,
            stg_airbyte__jobs.dt
           FROM public_staging.stg_airbyte__jobs__mtr stg_airbyte__jobs
          WHERE ((stg_airbyte__jobs.created_at >= (now() - '24:00:00'::interval)) AND (stg_airbyte__jobs.created_at <= now()))
        ), attempts_data AS (
         SELECT DISTINCT attempts_raw_data.id,
            attempts_raw_data.dt,
            attempts_raw_data.job_id,
            attempts_raw_data.output,
            attempts_raw_data.status,
            attempts_raw_data.log_path,
            attempts_raw_data.attempt_id,
            attempts_raw_data.temporal_workflow_id,
            (attempts_raw_data.standard_sync_summary)::text AS standard_sync_summary,
            attempts_raw_data.volume_rows,
            attempts_raw_data.volume_mb,
            attempts_raw_data.sync_unique_key,
            attempts_raw_data.count_state_messages_from_source,
            attempts_raw_data.count_state_messages_from_destination,
            attempts_raw_data.max_seconds_before_source_state_message_emitted,
            attempts_raw_data.mean_seconds_before_source_state_message_emitted,
            attempts_raw_data.max_seconds_between_state_message_emit_and_commit,
            attempts_raw_data.ean_seconds_between_state_message_emit_and_commit,
            attempts_raw_data.failure_type,
            attempts_raw_data.failure_origin,
            attempts_raw_data.internal_message,
            attempts_raw_data.external_message,
            attempts_raw_data.created_at,
            attempts_raw_data.updated_at,
            attempts_raw_data.ended_at
           FROM attempts_raw_data
        ), attempts_incl_row_num AS (
         SELECT attempts_raw_data.sync_unique_key,
            attempts_raw_data.job_id,
            attempts_raw_data.attempt_id,
            attempts_raw_data.failure_reasons,
            attempts_raw_data.dt,
            row_number() OVER (PARTITION BY attempts_raw_data.sync_unique_key, attempts_raw_data.job_id, attempts_raw_data.attempt_id, attempts_raw_data.temporal_workflow_id ORDER BY attempts_raw_data.dt DESC, attempts_raw_data.updated_at DESC, attempts_raw_data.ended_at DESC, attempts_raw_data.loaded_at DESC) AS seq
           FROM attempts_raw_data
        ), attempts_failure_reasons_data AS (
         SELECT attempts_incl_row_num.sync_unique_key,
            attempts_incl_row_num.job_id,
            attempts_incl_row_num.attempt_id,
            attempts_incl_row_num.failure_reasons,
            attempts_incl_row_num.dt
           FROM attempts_incl_row_num
          WHERE (attempts_incl_row_num.seq = 1)
        ), jobs_data AS (
         SELECT DISTINCT jobs_raw_data.job_id,
            jobs_raw_data.connection_id,
            jobs_raw_data.status,
            jobs_raw_data.config_type,
            jobs_raw_data.namespace_definition,
            jobs_raw_data.namespace_format,
            jobs_raw_data.prefix,
            jobs_raw_data.source_configuration,
            jobs_raw_data.destination_configuration,
            jobs_raw_data.configured_airbyte_catalog,
            jobs_raw_data.source_docker_image,
            jobs_raw_data.destination_docker_image,
            jobs_raw_data.state,
            jobs_raw_data.resource_requirements,
            jobs_raw_data.created_at,
            jobs_raw_data.updated_at,
            jobs_raw_data.dt,
                CASE
                    WHEN (jobs_raw_data.cpu_request = '{}'::text) THEN NULL::text
                    ELSE jobs_raw_data.cpu_request
                END AS cpu_request,
                CASE
                    WHEN (jobs_raw_data.memory_request = '{}'::text) THEN NULL::text
                    ELSE jobs_raw_data.memory_request
                END AS memory_request
           FROM jobs_raw_data
        ), attempt_columns AS (
         SELECT attempts_data.sync_unique_key,
            jobs_data.connection_id,
            jobs_data.job_id,
            jobs_data.config_type,
            attempts_data.dt,
            jobs_data.created_at AS jobs_created_at,
            attempts_data.created_at AS event_at,
            jobs_data.cpu_request AS jobs_cpu_request,
            jobs_data.memory_request AS jobs_memory_request,
            jobs_data.source_docker_image AS jobs_source_docker_image,
            jobs_data.destination_docker_image AS jobs_destination_docker_image,
            attempts_data.ended_at,
            attempts_data.standard_sync_summary,
            attempts_data.volume_mb AS attempt_volume_mb,
            attempts_data.volume_rows AS attempt_volume_rows,
            attempts_failure_reasons_data.failure_reasons,
            attempts_data.count_state_messages_from_source,
            attempts_data.count_state_messages_from_destination,
            attempts_data.max_seconds_before_source_state_message_emitted,
            attempts_data.max_seconds_between_state_message_emit_and_commit,
            (attempts_data.attempt_id + 1) AS attempt_id,
            (attempts_data.ended_at IS NOT NULL) AS attempt_ended,
            date_part('epoch'::text, (attempts_data.ended_at - attempts_data.created_at)) AS attempt_duration,
            (attempts_data.status = 'running'::public.attempt_status) AS attempt_running,
            (attempts_data.status = 'failed'::public.attempt_status) AS attempt_failed,
            ((attempts_data.status = 'succeeded'::public.attempt_status) AND (attempts_data.attempt_id = 0)) AS attempt_succeeded_first_attempt,
            (attempts_data.status = 'succeeded'::public.attempt_status) AS attempt_succeeded
           FROM ((attempts_data
             LEFT JOIN attempts_failure_reasons_data ON (((attempts_data.job_id = attempts_failure_reasons_data.job_id) AND (attempts_data.attempt_id = attempts_failure_reasons_data.attempt_id) AND (attempts_data.sync_unique_key = attempts_failure_reasons_data.sync_unique_key) AND (attempts_data.dt = attempts_failure_reasons_data.dt))))
             JOIN jobs_data ON (((attempts_data.job_id = jobs_data.job_id) AND (jobs_data.dt >= (attempts_data.dt - '4 days'::interval day)))))
        )
 SELECT sync_unique_key,
    connection_id,
    job_id,
    config_type,
    dt,
    jobs_created_at,
    event_at,
    jobs_cpu_request,
    jobs_memory_request,
    jobs_source_docker_image,
    jobs_destination_docker_image,
    ended_at,
    standard_sync_summary,
    attempt_volume_mb,
    attempt_volume_rows,
    failure_reasons,
    count_state_messages_from_source,
    count_state_messages_from_destination,
    max_seconds_before_source_state_message_emitted,
    max_seconds_between_state_message_emit_and_commit,
    attempt_id,
    attempt_ended,
    attempt_duration,
    attempt_running,
    attempt_failed,
    attempt_succeeded_first_attempt,
    attempt_succeeded
   FROM attempt_columns;


--
-- Name: core_airbyte_sync_status_24h; Type: VIEW; Schema: public_core; Owner: -
--

CREATE VIEW public_core.core_airbyte_sync_status_24h AS
 WITH jobs AS (
         SELECT stg_airbyte__jobs.job_id,
            stg_airbyte__jobs.connection_id,
            stg_airbyte__jobs.status,
            stg_airbyte__jobs.config_type,
            stg_airbyte__jobs.namespace_definition,
            stg_airbyte__jobs.namespace_format,
            stg_airbyte__jobs.prefix,
            stg_airbyte__jobs.source_configuration,
            stg_airbyte__jobs.destination_configuration,
            stg_airbyte__jobs.configured_airbyte_catalog,
            stg_airbyte__jobs.source_docker_image,
            stg_airbyte__jobs.destination_docker_image,
            stg_airbyte__jobs.state,
            stg_airbyte__jobs.resource_requirements,
            stg_airbyte__jobs.cpu_request,
            stg_airbyte__jobs.memory_request,
            stg_airbyte__jobs.created_at,
            stg_airbyte__jobs.updated_at,
            stg_airbyte__jobs.dt
           FROM public_staging.stg_airbyte__jobs__mtr stg_airbyte__jobs
          WHERE ((stg_airbyte__jobs.created_at >= (now() - '24:00:00'::interval)) AND (stg_airbyte__jobs.created_at <= now()))
        ), connection AS (
         SELECT stg_airbyte__connection.connection_id,
            stg_airbyte__connection.name,
            stg_airbyte__connection.manual,
            stg_airbyte__connection.prefix,
            stg_airbyte__connection.status,
            stg_airbyte__connection.catalog,
            stg_airbyte__connection.schedule,
            stg_airbyte__connection.source_id,
            stg_airbyte__connection.destination_id,
            stg_airbyte__connection.namespace_format,
            stg_airbyte__connection.namespace_definition,
            stg_airbyte__connection.resource_requirements,
            stg_airbyte__connection.time_unit,
            stg_airbyte__connection.units
           FROM public_staging.stg_airbyte__connection__mtr stg_airbyte__connection
        ), actor AS (
         SELECT stg_airbyte__actor.connector_id,
            stg_airbyte__actor.connector_name,
            stg_airbyte__actor.tombstone,
            stg_airbyte__actor.connector_type,
            stg_airbyte__actor.workspace_id,
            stg_airbyte__actor.configuration,
            stg_airbyte__actor.connector_definition_id
           FROM public_staging.stg_airbyte__actor__mtr stg_airbyte__actor
        ), attempts AS (
         SELECT stg_airbyte__attempts.sync_unique_key,
            stg_airbyte__attempts.id,
            stg_airbyte__attempts.job_id,
            stg_airbyte__attempts.output,
            stg_airbyte__attempts.status,
            stg_airbyte__attempts.log_path,
            stg_airbyte__attempts.attempt_id,
            stg_airbyte__attempts.temporal_workflow_id,
            stg_airbyte__attempts.standard_sync_summary,
            stg_airbyte__attempts.volume_rows,
            stg_airbyte__attempts.volume_mb,
            stg_airbyte__attempts.number_of_streams,
            stg_airbyte__attempts.count_state_messages_from_source,
            stg_airbyte__attempts.count_state_messages_from_destination,
            stg_airbyte__attempts.max_seconds_before_source_state_message_emitted,
            stg_airbyte__attempts.mean_seconds_before_source_state_message_emitted,
            stg_airbyte__attempts.max_seconds_between_state_message_emit_and_commit,
            stg_airbyte__attempts.ean_seconds_between_state_message_emit_and_commit,
            stg_airbyte__attempts.failure_reasons,
            stg_airbyte__attempts.failure_type,
            stg_airbyte__attempts.failure_origin,
            stg_airbyte__attempts.internal_message,
            stg_airbyte__attempts.external_message,
            stg_airbyte__attempts.created_at,
            stg_airbyte__attempts.ended_at,
            stg_airbyte__attempts.updated_at,
            stg_airbyte__attempts.loaded_at,
            stg_airbyte__attempts.dt
           FROM public_staging.stg_airbyte__attempts__mtr stg_airbyte__attempts
          WHERE ((stg_airbyte__attempts.created_at >= (now() - '24:00:00'::interval)) AND (stg_airbyte__attempts.created_at <= now()))
        ), attempts_jobs AS (
         SELECT join_cloud_attempts_jobs.sync_unique_key,
            join_cloud_attempts_jobs.connection_id,
            join_cloud_attempts_jobs.job_id,
            join_cloud_attempts_jobs.config_type,
            join_cloud_attempts_jobs.dt,
            join_cloud_attempts_jobs.jobs_created_at,
            join_cloud_attempts_jobs.event_at,
            join_cloud_attempts_jobs.jobs_cpu_request,
            join_cloud_attempts_jobs.jobs_memory_request,
            join_cloud_attempts_jobs.jobs_source_docker_image,
            join_cloud_attempts_jobs.jobs_destination_docker_image,
            join_cloud_attempts_jobs.ended_at,
            join_cloud_attempts_jobs.standard_sync_summary,
            join_cloud_attempts_jobs.attempt_volume_mb,
            join_cloud_attempts_jobs.attempt_volume_rows,
            join_cloud_attempts_jobs.failure_reasons,
            join_cloud_attempts_jobs.count_state_messages_from_source,
            join_cloud_attempts_jobs.count_state_messages_from_destination,
            join_cloud_attempts_jobs.max_seconds_before_source_state_message_emitted,
            join_cloud_attempts_jobs.max_seconds_between_state_message_emit_and_commit,
            join_cloud_attempts_jobs.attempt_id,
            join_cloud_attempts_jobs.attempt_ended,
            join_cloud_attempts_jobs.attempt_duration,
            join_cloud_attempts_jobs.attempt_running,
            join_cloud_attempts_jobs.attempt_failed,
            join_cloud_attempts_jobs.attempt_succeeded_first_attempt,
            join_cloud_attempts_jobs.attempt_succeeded
           FROM public_core.join_cloud_attempts_jobs_24h join_cloud_attempts_jobs
        ), attempt_data AS (
         SELECT attempts.sync_unique_key,
            jobs.status,
            attempts.volume_rows,
            attempts.volume_mb,
            actor_source.connector_name AS source_connector_name,
            actor_destination.connector_name AS destination_connector_name,
            jobs.created_at AS sync_started,
            jobs.updated_at AS sync_updated,
            attempts_jobs.job_id,
            attempts_jobs.config_type,
            attempts_jobs.jobs_created_at,
            attempts_jobs.event_at,
            attempts_jobs.jobs_cpu_request,
            attempts_jobs.jobs_memory_request,
            attempts_jobs.jobs_source_docker_image,
            attempts_jobs.jobs_destination_docker_image,
            attempts_jobs.ended_at,
            attempts_jobs.standard_sync_summary,
            attempts_jobs.attempt_volume_mb,
            attempts_jobs.attempt_volume_rows,
            attempts_jobs.failure_reasons,
            attempts_jobs.count_state_messages_from_source,
            attempts_jobs.count_state_messages_from_destination,
            attempts_jobs.max_seconds_before_source_state_message_emitted,
            attempts_jobs.max_seconds_between_state_message_emit_and_commit,
            attempts_jobs.attempt_id,
            attempts_jobs.attempt_ended,
            attempts_jobs.attempt_duration,
            attempts_jobs.attempt_running,
            attempts_jobs.attempt_failed,
            attempts_jobs.attempt_succeeded_first_attempt,
            attempts_jobs.attempt_succeeded,
            (((actor_source.connector_name)::text || '->'::text) || (actor_destination.connector_name)::text) AS source2destination_name
           FROM (((((jobs
             LEFT JOIN attempts ON ((jobs.job_id = attempts.job_id)))
             LEFT JOIN connection ON ((jobs.connection_id = connection.connection_id)))
             LEFT JOIN actor actor_source ON ((connection.source_id = actor_source.connector_id)))
             LEFT JOIN actor actor_destination ON ((connection.destination_id = actor_destination.connector_id)))
             LEFT JOIN attempts_jobs ON ((attempts.sync_unique_key = attempts_jobs.sync_unique_key)))
        )
 SELECT sync_unique_key,
    status,
    volume_rows,
    volume_mb,
    source_connector_name,
    destination_connector_name,
    sync_started,
    sync_updated,
    job_id,
    config_type,
    jobs_created_at,
    event_at,
    jobs_cpu_request,
    jobs_memory_request,
    jobs_source_docker_image,
    jobs_destination_docker_image,
    ended_at,
    standard_sync_summary,
    attempt_volume_mb,
    attempt_volume_rows,
    failure_reasons,
    count_state_messages_from_source,
    count_state_messages_from_destination,
    max_seconds_before_source_state_message_emitted,
    max_seconds_between_state_message_emit_and_commit,
    attempt_id,
    attempt_ended,
    attempt_duration,
    attempt_running,
    attempt_failed,
    attempt_succeeded_first_attempt,
    attempt_succeeded,
    source2destination_name
   FROM attempt_data;


--
-- PostgreSQL database dump complete
--

