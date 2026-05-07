{{
    config(
        materialized = 'table',
        schema       = 'SILVER',
        description  = 'Clientes limpios. Incluye el registro especial SIN_REGISTRO con flag es_anonimo.'
    )
}}

with source as (

    select * from {{ source('bronze', 'clientes') }}

),

cleaned as (

    select
        -- clave
        cliente_id,

        -- datos personales
        trim(nombre)                                                        as nombre,
        try_cast(edad as integer)                                           as edad,
        trim(segmento_edad)                                                 as segmento_edad,

        -- geografía
        trim(municipio)                                                     as municipio,
        trim(provincia)                                                     as provincia,
        trim(ccaa)                                                          as ccaa,

        -- comportamiento
        trim(canal_preferido)                                               as canal_preferido,
        try_cast(fecha_alta as date)                                        as fecha_alta,
        trim(newsletter)                                                    as newsletter,

        -- flag anonimato
        iff(cliente_id = 'SIN_REGISTRO', true, false)                      as es_anonimo,

        -- metadatos de carga
        current_timestamp()                                                 as _loaded_at

    from source

)

select * from cleaned
