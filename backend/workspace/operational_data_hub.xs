workspace "operational_data_hub" {
  description = "Xano as a governed operational-data API over Snowflake: shared-secret access control, input validation, a 15-minute read-through cache, audit logging, and one normalized response envelope. Snowflake stays the source of truth."

  env = {
    SNOWFLAKE_ACCOUNT: ""
    SNOWFLAKE_PASSWORD: ""
    SNOWFLAKE_USERNAME: ""
    SNOWFLAKE_DATABASE: ""
    SNOWFLAKE_SCHEMA: ""
    SNOWFLAKE_WAREHOUSE: ""
    SNOWFLAKE_ROLE: ""
    API_AUTH_SECRET: ""
  }

  acceptance = {ai_terms: false}
  preferences = {
    internal_docs    : false
    track_performance: true
    sql_names        : false
    sql_columns      : true
  }
}
