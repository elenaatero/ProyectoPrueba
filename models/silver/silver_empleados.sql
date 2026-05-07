{{
    config(
        materialized = 'table',
        schema       = 'SILVER',
        description  = 'Empleados limpios con campos derivados de antigüedad, categoría de puesto y coste anual estimado.'
    )
}}

with source as (

    select * from {{ source('bronze', 'empleados') }}

),

cleaned as (

    select
        -- claves
        empleado_id,
        tienda_id,

        -- datos personales
        trim(nombre)                                                        as nombre,
        trim(genero)                                                        as genero,
        try_cast(edad as integer)                                           as edad,

        -- puesto
        trim(puesto)                                                        as puesto,

        -- categoría derivada del puesto
        case
            when trim(puesto) ilike '%director%'    then 'Dirección'
            when trim(puesto) ilike '%responsable%' then 'Mando intermedio'
            when trim(puesto) ilike '%senior%'      then 'Operativo senior'
            else                                         'Operativo'
        end                                                                 as categoria_puesto,

        -- fechas y antigüedad
        try_cast(fecha_contratacion as date)                                as fecha_contratacion,

        round(
            datediff('day',
                try_cast(fecha_contratacion as date),
                current_date()
            ) / 365.25, 1
        )                                                                   as antiguedad_anios,

        -- salario y coste
        round(try_cast(salario_mensual_bruto as numeric(10, 2)), 2)         as salario_mensual_bruto,
        round(try_cast(salario_mensual_bruto as numeric(10, 2)) * 12, 2)    as coste_anual_estimado,

        -- flag registro virtual
        iff(empleado_id = 'ONLINE', true, false)                           as es_virtual,

        -- metadatos de carga
        current_timestamp()                                                 as _loaded_at

    from source

)

select * from cleaned
