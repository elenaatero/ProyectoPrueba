{{
    config(
        materialized = 'table',
        schema       = 'SILVER',
        description  = 'Municipios limpios con campos derivados de rango de renta y población.'
    )
}}

with source as (

    select * from {{ source('bronze', 'municipios') }}

),

cleaned as (

    select
        -- claves
        try_cast(cod_municipio_ine   as integer)                            as cod_municipio_ine,
        try_cast(cod_provincia_ine   as integer)                            as cod_provincia_ine,
        try_cast(cod_ccaa_ine        as integer)                            as cod_ccaa_ine,

        -- nombres
        trim(municipio)                                                     as municipio,
        trim(provincia)                                                     as provincia,
        trim(ccaa)                                                          as ccaa,
        trim(tipo_zona)                                                     as tipo_zona,

        -- datos socioeconómicos
        try_cast(renta_media as integer)                                    as renta_media,
        try_cast(poblacion   as integer)                                    as poblacion,

        -- rangos derivados de renta
        case
            when try_cast(renta_media as integer) < 25000  then 'Renta baja'
            when try_cast(renta_media as integer) < 45000  then 'Renta media'
            else                                                'Renta alta'
        end                                                                 as rango_renta,

        -- rangos derivados de población
        case
            when try_cast(poblacion as integer) < 100000   then 'Pequeña'
            when try_cast(poblacion as integer) < 500000   then 'Mediana'
            else                                                'Grande'
        end                                                                 as rango_poblacion,

        -- metadatos de carga
        current_timestamp()                                                 as _loaded_at

    from source

)

select * from cleaned
