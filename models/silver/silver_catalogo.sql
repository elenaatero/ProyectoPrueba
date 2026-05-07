{{
    config(
        materialized = 'table',
        schema       = 'SILVER',
        description  = 'Catálogo de productos limpio con rangos derivados de precio, margen y antigüedad.'
    )
}}

with source as (

    select * from {{ source('bronze', 'catalogo_productos') }}

),

cleaned as (

    select
        -- clave
        trim(isbn)                                                          as isbn,

        -- datos bibliográficos
        trim(titulo)                                                        as titulo,
        trim(autor)                                                         as autor,
        trim(editorial)                                                     as editorial,
        trim(categoria)                                                     as categoria,
        trim(subcategoria)                                                  as subcategoria,
        try_cast(año_publicacion as integer)                                as anio_publicacion,
        trim(idioma)                                                        as idioma,
        trim(formato)                                                       as formato,
        try_cast(paginas as integer)                                        as paginas,

        -- precios y margen
        round(try_cast(precio_venta_pvp as numeric(10, 2)), 2)              as precio_pvp,
        round(try_cast(precio_coste     as numeric(10, 2)), 2)              as precio_coste,
        round(try_cast(margen_bruto_pct as numeric(6, 2)),  2)              as margen_bruto_pct,

        -- rangos derivados de precio
        case
            when try_cast(precio_venta_pvp as numeric(10,2)) < 12   then 'Bajo'
            when try_cast(precio_venta_pvp as numeric(10,2)) < 25   then 'Medio'
            else                                                          'Alto'
        end                                                                 as rango_precio,

        -- rangos derivados de margen
        case
            when try_cast(margen_bruto_pct as numeric(6,2)) < 30    then 'Margen bajo'
            when try_cast(margen_bruto_pct as numeric(6,2)) < 45    then 'Margen medio'
            else                                                          'Margen alto'
        end                                                                 as rango_margen,

        -- antigüedad del título
        year(current_date()) - try_cast(año_publicacion as integer)        as anios_desde_publicacion,

        -- disponibilidad (normalizado a boolean)
        iff(trim(disponible_online)  = 'Sí', true, false)                  as disponible_online,
        iff(trim(disponible_tienda)  = 'Sí', true, false)                  as disponible_tienda,
        iff(trim(activo)             = 'Sí', true, false)                  as activo,

        -- fecha alta catálogo
        try_cast(fecha_alta_catalogo as date)                               as fecha_alta_catalogo,

        -- metadatos de carga
        current_timestamp()                                                 as _loaded_at

    from source

)

select * from cleaned
