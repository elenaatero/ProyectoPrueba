{{
    config(
        materialized = 'table',
        schema       = 'SILVER',
        description  = 'Ventas limpias y tipadas. Incluye campos derivados de importe y flags de negocio.'
    )
}}

with source as (

    select * from {{ source('bronze', 'ventas') }}

),

cleaned as (

    select
        -- claves
        venta_id,
        tienda_id,
        empleado_id,
        cliente_id,

        -- fecha
        try_cast(fecha as date)                                             as fecha,

        -- canal normalizado
        trim(canal)                                                         as canal,

        -- geografía
        try_cast(cod_municipio_venta_ine as integer)                        as cod_municipio_venta_ine,

        -- volumen
        total_lineas,
        total_unidades,

        -- importes
        round(try_cast(importe_bruto_total as numeric(12, 2)), 2)           as importe_bruto,
        round(try_cast(importe_neto_total  as numeric(12, 2)), 2)           as importe_neto,

        -- campos derivados de importe
        round(
            try_cast(importe_bruto_total as numeric(12, 2)) -
            try_cast(importe_neto_total  as numeric(12, 2)), 2
        )                                                                   as descuento_total,

        round(
            iff(
                try_cast(importe_bruto_total as numeric(12, 2)) = 0, null,
                (try_cast(importe_bruto_total as numeric(12, 2)) -
                 try_cast(importe_neto_total  as numeric(12, 2))) /
                 try_cast(importe_bruto_total as numeric(12, 2)) * 100
            ), 2
        )                                                                   as descuento_pct,

        round(
            iff(
                total_unidades = 0, null,
                try_cast(importe_neto_total as numeric(12, 2)) / total_unidades
            ), 2
        )                                                                   as ticket_medio,

        -- flags de negocio
        iff(cliente_id = 'SIN_REGISTRO', true, false)                      as es_venta_anonima,
        iff(cod_municipio_venta_ine is not null, true, false)               as tiene_municipio,

        -- metadatos de carga
        current_timestamp()                                                 as _loaded_at

    from source

)

select * from cleaned
