{{
    config(
        materialized = 'table',
        schema       = 'SILVER',
        description  = 'Tiendas físicas y canal online. Enriquecidas con datos del municipio via join a municipios.'
    )
}}

with tiendas as (

    select * from {{ source('bronze', 'tiendas') }}

),

municipios as (

    select * from {{ source('bronze', 'municipios') }}

),

joined as (

    select
        -- clave
        t.tienda_id,

        -- datos de tienda
        trim(t.nombre)                                                      as nombre,
        trim(t.municipio)                                                   as municipio,
        try_cast(t.m2 as integer)                                           as m2,
        try_cast(t.empleados as integer)                                    as num_empleados,

        -- datos del municipio (enriquecimiento)
        m.cod_municipio_ine,
        m.provincia,
        m.ccaa,
        m.tipo_zona,
        m.renta_media,
        m.poblacion,

        -- campo derivado
        iff(t.tienda_id = 'ONLINE', 'Online', 'Tienda física')             as canal,

        -- metadatos de carga
        current_timestamp()                                                 as _loaded_at

    from tiendas t
    left join municipios m
        on trim(t.municipio) = trim(m.municipio)

)

select * from joined
