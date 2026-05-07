{{
    config(
        materialized = 'table',
        schema       = 'SILVER',
        description  = 'Líneas de venta limpias. Una fila por isbn × transacción. Incluye margen derivado.'
    )
}}

with source as (

    select * from {{ source('bronze', 'lineas_de_venta') }}

),

cleaned as (

    select
        -- claves
        linea_id,
        venta_id,
        isbn,
        num_linea,
        categoria,

        -- precios y cantidades
        try_cast(precio_unitario as numeric(10, 2))                         as precio_unitario,
        try_cast(unidades        as integer)                                as unidades,

        -- importes
        round(try_cast(importe_bruto as numeric(12, 2)), 2)                 as importe_bruto,
        round(try_cast(descuento_pct as numeric(6, 2)),  2)                 as descuento_pct,
        round(try_cast(importe_neto  as numeric(12, 2)), 2)                 as importe_neto,

        -- descuento en importe
        round(
            try_cast(importe_bruto as numeric(12, 2)) -
            try_cast(importe_neto  as numeric(12, 2)), 2
        )                                                                   as descuento_importe,

        -- metadatos de carga
        current_timestamp()                                                 as _loaded_at

    from source

)

select * from cleaned
