--
-- PostgreSQL database dump
--

-- Dumped from database version 16.8 (OnGres 16.8-build-6.41)
-- Dumped by pg_dump version 17.5

--
-- Name: public_staging; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA public_staging;


SET default_table_access_method = heap;

--
-- Name: stg_airbyte__attempts__mtr; Type: MATERIALIZED VIEW; Schema: public_staging; Owner: -
--

CREATE MATERIALIZED VIEW public_staging.stg_airbyte__attempts__mtr AS
 WITH source AS (
         SELECT attempts.id,
            attempts.job_id,
            attempts.attempt_number,
            attempts.log_path,
            attempts.output,
            attempts.status,
            attempts.created_at,
            attempts.updated_at,
            attempts.ended_at,
            NULL::text AS temporal_workflow_id,
            attempts.failure_summary,
            attempts.processing_task_queue
           FROM public.attempts
        ), renamed AS (
         SELECT (source.id)::text AS sync_unique_key,
            (source.id)::integer AS id,
            (source.job_id)::integer AS job_id,
            source.output,
            source.status,
            source.log_path,
            source.attempt_number AS attempt_id,
            source.temporal_workflow_id,
            json_extract_path((source.output)::json, VARIADIC ARRAY['sync'::text, 'standardSyncSummary'::text]) AS standard_sync_summary,
            COALESCE(((((((source.output)::json -> 'sync'::text) -> 'standardSyncSummary'::text) -> 'totalStats'::text) ->> 'recordsEmitted'::text))::integer, 0) AS volume_rows,
            COALESCE((((((((source.output)::json -> 'sync'::text) -> 'standardSyncSummary'::text) -> 'totalStats'::text) ->> 'bytesEmitted'::text))::double precision / ((1024 * 1024))::double precision), (0)::double precision) AS volume_mb,
            json_extract_path_text((source.output)::json, VARIADIC ARRAY['sync'::text, 'output_catalog'::text]) AS number_of_streams,
            COALESCE(((((((source.output)::json -> 'sync'::text) -> 'standardSyncSummary'::text) -> 'totalStats'::text) ->> 'sourceStateMessagesEmitted'::text))::integer, 0) AS count_state_messages_from_source,
            COALESCE(((((((source.output)::json -> 'sync'::text) -> 'standardSyncSummary'::text) -> 'totalStats'::text) ->> 'destinationStateMessagesEmitted'::text))::integer, 0) AS count_state_messages_from_destination,
            COALESCE(((((((source.output)::json -> 'sync'::text) -> 'standardSyncSummary'::text) -> 'totalStats'::text) ->> 'maxSecondsBeforeSourceStateMessageEmitted'::text))::integer, 0) AS max_seconds_before_source_state_message_emitted,
            COALESCE(((((((source.output)::json -> 'sync'::text) -> 'standardSyncSummary'::text) -> 'totalStats'::text) ->> 'meanSecondsBeforeSourceStateMessageEmitted'::text))::integer, 0) AS mean_seconds_before_source_state_message_emitted,
            COALESCE(((((((source.output)::json -> 'sync'::text) -> 'standardSyncSummary'::text) -> 'totalStats'::text) ->> 'maxSecondsBetweenStateMessageEmittedandCommitted'::text))::integer, 0) AS max_seconds_between_state_message_emit_and_commit,
            COALESCE(((((((source.output)::json -> 'sync'::text) -> 'standardSyncSummary'::text) -> 'totalStats'::text) ->> 'meanSecondsBetweenStateMessageEmittedandCommitted'::text))::integer, 0) AS ean_seconds_between_state_message_emit_and_commit,
            json_extract_path_text((source.failure_summary)::json, VARIADIC ARRAY['failures'::text]) AS failure_reasons,
            json_extract_path_text((source.failure_summary)::json, VARIADIC ARRAY['failures'::text, 'failureType'::text]) AS failure_type,
            json_extract_path_text((source.failure_summary)::json, VARIADIC ARRAY['failures'::text, 'failureOrigin'::text]) AS failure_origin,
            json_extract_path_text((source.failure_summary)::json, VARIADIC ARRAY['failures'::text, 'internalMessage'::text]) AS internal_message,
            json_extract_path_text((source.failure_summary)::json, VARIADIC ARRAY['failures'::text, 'externalMessage'::text]) AS external_message,
            (source.created_at)::timestamp without time zone AS created_at,
            (source.ended_at)::timestamp without time zone AS ended_at,
            (source.updated_at)::timestamp without time zone AS updated_at,
            (source.created_at)::timestamp without time zone AS loaded_at,
            date(source.updated_at) AS dt
           FROM source
        )
 SELECT sync_unique_key,
    id,
    job_id,
    output,
    status,
    log_path,
    attempt_id,
    temporal_workflow_id,
    standard_sync_summary,
    volume_rows,
    volume_mb,
    number_of_streams,
    count_state_messages_from_source,
    count_state_messages_from_destination,
    max_seconds_before_source_state_message_emitted,
    mean_seconds_before_source_state_message_emitted,
    max_seconds_between_state_message_emit_and_commit,
    ean_seconds_between_state_message_emit_and_commit,
    failure_reasons,
    failure_type,
    failure_origin,
    internal_message,
    external_message,
    created_at,
    ended_at,
    updated_at,
    loaded_at,
    dt
   FROM renamed
  WITH NO DATA;


--
-- Name: stg_airbyte__jobs__mtr; Type: MATERIALIZED VIEW; Schema: public_staging; Owner: -
--

CREATE MATERIALIZED VIEW public_staging.stg_airbyte__jobs__mtr AS
 WITH source AS (
         SELECT jobs.id,
            jobs.config_type,
            jobs.scope,
            jobs.config,
            jobs.status,
            jobs.started_at,
            jobs.created_at,
            jobs.updated_at
           FROM public.jobs
        ), renamed AS (
         SELECT (source.id)::integer AS job_id,
            (source.scope)::uuid AS connection_id,
            source.status,
            source.config_type,
            json_extract_path_text((source.config)::json, VARIADIC ARRAY['sync'::text, 'namespaceDefinition'::text]) AS namespace_definition,
            json_extract_path_text((source.config)::json, VARIADIC ARRAY['sync'::text, 'namespaceFormat'::text]) AS namespace_format,
            json_extract_path_text((source.config)::json, VARIADIC ARRAY['sync'::text, 'prefix'::text]) AS prefix,
            json_extract_path_text((source.config)::json, VARIADIC ARRAY['sync'::text, 'sourceConfiguration'::text]) AS source_configuration,
            json_extract_path_text((source.config)::json, VARIADIC ARRAY['sync'::text, 'destinationConfiguration'::text]) AS destination_configuration,
            json_extract_path_text((source.config)::json, VARIADIC ARRAY['sync'::text, 'configuredAirbyteCatalog'::text]) AS configured_airbyte_catalog,
            json_extract_path_text((source.config)::json, VARIADIC ARRAY['sync'::text, 'sourceDockerImage'::text]) AS source_docker_image,
            json_extract_path_text((source.config)::json, VARIADIC ARRAY['sync'::text, 'destinationDockerImage'::text]) AS destination_docker_image,
            json_extract_path_text((source.config)::json, VARIADIC ARRAY['sync'::text, 'state'::text]) AS state,
            json_extract_path_text((source.config)::json, VARIADIC ARRAY['sync'::text, 'resourceRequirements'::text]) AS resource_requirements,
            json_extract_path_text((source.config)::json, VARIADIC ARRAY['sync'::text, 'resourceRequirements'::text, 'cpu_request'::text]) AS cpu_request,
            json_extract_path_text((source.config)::json, VARIADIC ARRAY['sync'::text, 'resourceRequirements'::text, 'memory_request'::text]) AS memory_request,
            (source.created_at)::timestamp without time zone AS created_at,
            (source.updated_at)::timestamp without time zone AS updated_at,
            date(source.updated_at) AS dt
           FROM source
        )
 SELECT job_id,
    connection_id,
    status,
    config_type,
    namespace_definition,
    namespace_format,
    prefix,
    source_configuration,
    destination_configuration,
    configured_airbyte_catalog,
    source_docker_image,
    destination_docker_image,
    state,
    resource_requirements,
    cpu_request,
    memory_request,
    created_at,
    updated_at,
    dt
   FROM renamed
  WITH NO DATA;


--
-- Name: stg_airbyte__actor__mtr; Type: MATERIALIZED VIEW; Schema: public_staging; Owner: -
--

CREATE MATERIALIZED VIEW public_staging.stg_airbyte__actor__mtr AS
 WITH source AS (
         SELECT actor.id,
            actor.workspace_id,
            actor.actor_definition_id,
            actor.name,
            actor.configuration,
            actor.actor_type,
            actor.tombstone,
            actor.created_at,
            actor.updated_at
           FROM public.actor
        ), renamed AS (
         SELECT source.id AS connector_id,
            source.name AS connector_name,
            source.tombstone,
            source.actor_type AS connector_type,
            source.workspace_id,
            source.configuration,
            source.actor_definition_id AS connector_definition_id
           FROM source
        )
 SELECT connector_id,
    connector_name,
    tombstone,
    connector_type,
    workspace_id,
    configuration,
    connector_definition_id
   FROM renamed
  WITH NO DATA;


--
-- Name: stg_airbyte__connection__mtr; Type: MATERIALIZED VIEW; Schema: public_staging; Owner: -
--

CREATE MATERIALIZED VIEW public_staging.stg_airbyte__connection__mtr AS
 WITH source AS (
         SELECT connection.id,
            connection.namespace_definition,
            connection.namespace_format,
            connection.prefix,
            connection.source_id,
            connection.destination_id,
            connection.name,
            connection.catalog,
            connection.status,
            connection.schedule,
            connection.manual,
            connection.resource_requirements,
            connection.created_at,
            connection.updated_at,
            connection.source_catalog_id,
            connection.schedule_type,
            connection.schedule_data,
            connection.non_breaking_change_preference,
            connection.breaking_change,
            connection.field_selection_data
           FROM public.connection
        ), renamed AS (
         SELECT source.id AS connection_id,
            source.name,
            source.manual,
            source.prefix,
            source.status,
            source.catalog,
            source.schedule,
            source.source_id,
            source.destination_id,
            source.namespace_format,
            source.namespace_definition,
            source.resource_requirements,
            json_extract_path_text((source.schedule)::json, VARIADIC ARRAY['t'::text, 'i'::text, 'm'::text, 'e'::text, 'U'::text, 'n'::text, 'i'::text, 't'::text]) AS time_unit,
            (json_extract_path_text((source.schedule)::json, VARIADIC ARRAY['u'::text, 'n'::text, 'i'::text, 't'::text, 's'::text]))::integer AS units
           FROM source
        )
 SELECT connection_id,
    name,
    manual,
    prefix,
    status,
    catalog,
    schedule,
    source_id,
    destination_id,
    namespace_format,
    namespace_definition,
    resource_requirements,
    time_unit,
    units
   FROM renamed
  WITH NO DATA;


--
-- Name: stg_airbyte__actor_definition__mtr; Type: MATERIALIZED VIEW; Schema: public_staging; Owner: -
--

CREATE MATERIALIZED VIEW public_staging.stg_airbyte__actor_definition__mtr AS
 WITH source AS (
         SELECT actor_definition.id,
            actor_definition.name,
            actor_definition_version.docker_repository,
            actor_definition_version.docker_image_tag,
            actor_definition_version.documentation_url,
            actor_definition.icon,
            actor_definition.actor_type,
            actor_definition.source_type,
            actor_definition_version.spec,
            actor_definition.created_at,
            actor_definition.updated_at,
            actor_definition.tombstone,
            actor_definition_version.release_stage,
            actor_definition_version.release_date,
            actor_definition.resource_requirements,
            actor_definition.public,
            actor_definition.custom,
            actor_definition_version.protocol_version,
            actor_definition_version.normalization_repository,
            actor_definition_version.normalization_tag,
            actor_definition_version.supports_dbt
           FROM (public.actor_definition
             JOIN public.actor_definition_version ON ((actor_definition.id = actor_definition_version.actor_definition_id)))
        ), renamed AS (
         SELECT md5((source.id || (source.docker_image_tag)::text)) AS connector_definition_unique_id,
            source.id AS connector_definition_id,
            source.icon,
            source.name AS connector_name,
            source.spec,
            source.actor_type AS connector_type,
            source.source_type AS connector_category,
            source.docker_image_tag,
            source.docker_repository,
            source.documentation_url,
            source.tombstone,
            source.release_date,
            source.release_stage,
            source.resource_requirements
           FROM source
        )
 SELECT connector_definition_unique_id,
    connector_definition_id,
    icon,
    connector_name,
    spec,
    connector_type,
    connector_category,
    docker_image_tag,
    docker_repository,
    documentation_url,
    tombstone,
    release_date,
    release_stage,
    resource_requirements
   FROM renamed
  WITH NO DATA;


--
-- Name: stg_airbyte__workspace__mtr; Type: MATERIALIZED VIEW; Schema: public_staging; Owner: -
--

CREATE MATERIALIZED VIEW public_staging.stg_airbyte__workspace__mtr AS
 WITH source AS (
         SELECT workspace.id,
            workspace.customer_id,
            workspace.name,
            workspace.slug,
            workspace.email,
            workspace.initial_setup_complete,
            workspace.anonymous_data_collection,
            workspace.send_newsletter,
            workspace.send_security_updates,
            workspace.display_setup_wizard,
            workspace.tombstone,
            workspace.notifications,
            workspace.first_sync_complete,
            workspace.feedback_complete,
            workspace.created_at,
            workspace.updated_at,
            workspace.webhook_operation_configs
           FROM public.workspace
        ), renamed AS (
         SELECT source.id AS workspace_id,
            source.name AS workspace_name,
            source.slug,
            source.email,
            source.tombstone,
            source.customer_id,
            source.notifications,
            source.send_newsletter,
            source.feedback_complete,
            source.first_sync_complete,
            source.display_setup_wizard,
            source.send_security_updates,
            source.initial_setup_complete,
            source.anonymous_data_collection
           FROM source
        )
 SELECT workspace_id,
    workspace_name,
    slug,
    email,
    tombstone,
    customer_id,
    notifications,
    send_newsletter,
    feedback_complete,
    first_sync_complete,
    display_setup_wizard,
    send_security_updates,
    initial_setup_complete,
    anonymous_data_collection
   FROM renamed
  WITH NO DATA;


--
-- Name: connector_definition_id_idx; Type: INDEX; Schema: public_staging; Owner: -
--

CREATE INDEX connector_definition_id_idx ON public_staging.stg_airbyte__actor__mtr USING btree (connector_definition_id);


--
-- Name: idx_unique_actor_definition_mtr; Type: INDEX; Schema: public_staging; Owner: -
--

CREATE UNIQUE INDEX idx_unique_actor_definition_mtr ON public_staging.stg_airbyte__actor_definition__mtr USING btree (connector_definition_unique_id);


--
-- Name: idx_unique_actor_mtr; Type: INDEX; Schema: public_staging; Owner: -
--

CREATE UNIQUE INDEX idx_unique_actor_mtr ON public_staging.stg_airbyte__actor__mtr USING btree (connector_id);


--
-- Name: idx_unique_connection_mtr; Type: INDEX; Schema: public_staging; Owner: -
--

CREATE UNIQUE INDEX idx_unique_connection_mtr ON public_staging.stg_airbyte__connection__mtr USING btree (connection_id);


--
-- Name: idx_unique_jobs_mtr; Type: INDEX; Schema: public_staging; Owner: -
--

CREATE UNIQUE INDEX idx_unique_jobs_mtr ON public_staging.stg_airbyte__jobs__mtr USING btree (job_id);


--
-- Name: idx_unique_workspace_mtr; Type: INDEX; Schema: public_staging; Owner: -
--

CREATE UNIQUE INDEX idx_unique_workspace_mtr ON public_staging.stg_airbyte__workspace__mtr USING btree (workspace_id);


--
-- Name: job_id_idx; Type: INDEX; Schema: public_staging; Owner: -
--

CREATE INDEX job_id_idx ON public_staging.stg_airbyte__jobs__mtr USING btree (job_id);


--
-- Name: mrt_workspace_id_idx; Type: INDEX; Schema: public_staging; Owner: -
--

CREATE INDEX mrt_workspace_id_idx ON public_staging.stg_airbyte__workspace__mtr USING btree (workspace_id);


--
-- Name: stg_airbyte__attempts__mtr_sync_unique_key_idx; Type: INDEX; Schema: public_staging; Owner: -
--

CREATE UNIQUE INDEX stg_airbyte__attempts__mtr_sync_unique_key_idx ON public_staging.stg_airbyte__attempts__mtr USING btree (sync_unique_key);


--
-- Name: workspace_id_idx; Type: INDEX; Schema: public_staging; Owner: -
--

CREATE INDEX workspace_id_idx ON public_staging.stg_airbyte__actor__mtr USING btree (workspace_id);


--
-- PostgreSQL database dump complete
--

