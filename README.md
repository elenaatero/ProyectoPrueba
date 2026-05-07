# dbt Librería — Proyecto Silver

Proyecto dbt para transformar la capa Bronze (CSV raw) a la capa Silver (datos limpios y tipados) en Snowflake.

## Estructura del proyecto

```
dbt_libreria/
├── dbt_project.yml              # Configuración general del proyecto
├── models/
│   ├── bronze/
│   │   └── sources.yml          # Declaración de fuentes Bronze
│   └── silver/
│       ├── schema.yml           # Tests y documentación de modelos Silver
│       ├── silver_ventas.sql
│       ├── silver_lineas_venta.sql
│       ├── silver_clientes.sql
│       ├── silver_tiendas.sql
│       ├── silver_empleados.sql
│       ├── silver_municipios.sql
│       └── silver_catalogo.sql
└── README.md
```

## Capas

| Capa   | Schema Snowflake | Descripción |
|--------|-----------------|-------------|
| Bronze | `BRONZE`        | Datos raw cargados directamente desde el CSV |
| Silver | `SILVER`        | Datos limpios, tipados y con campos derivados |

## Modelos Silver

| Modelo                  | Fuente Bronze        | Filas aprox. | Notas |
|-------------------------|----------------------|-------------|-------|
| `silver_ventas`         | `ventas`             | 8.000       | Incluye descuento_pct, ticket_medio, flags |
| `silver_lineas_venta`   | `lineas_de_venta`    | ~20.000     | Granularidad isbn × transacción |
| `silver_clientes`       | `clientes`           | 801         | Incluye SIN_REGISTRO |
| `silver_tiendas`        | `tiendas`            | 13          | Join automático con municipios |
| `silver_empleados`      | `empleados`          | 66          | Incluye ONLINE virtual |
| `silver_municipios`     | `municipios`         | 20          | Rangos de renta y población |
| `silver_catalogo`       | `catalogo_productos` | ~500        | Rangos de precio y margen |

## Cómo ejecutar en dbt Cloud

1. Conecta tu repositorio en dbt Cloud
2. Configura la conexión a Snowflake (account, database, warehouse, role)
3. Crea un Job con los comandos:

```bash
dbt run --select silver
dbt test --select silver
```

4. Opcional — genera la documentación:

```bash
dbt docs generate
```

## Configuración de Snowflake requerida

Antes de ejecutar necesitas tener en Snowflake:
- Un database (ej: `LIBRERIA_DB`)
- Un schema `BRONZE` con las tablas cargadas desde el CSV
- Un schema `SILVER` donde dbt creará los modelos
- Un warehouse activo y un role con permisos de lectura en BRONZE y escritura en SILVER

## Próximo paso — Capa Gold

Una vez estabilizada la Silver, los modelos Gold (tablas dimensionales y de hechos)
leerán desde Silver usando `{{ ref('silver_ventas') }}` en lugar de desde Bronze.
Los modelos Gold corresponderán al modelo dimensional diseñado:
- `dim_tiempo`, `dim_tienda`, `dim_empleado`, `dim_cliente`, `dim_producto`, `dim_geografia`, `dim_segmento_cliente`
- `fct_ventas`, `fct_rendimiento_empleado`, `fct_ventas_linea`, `fct_penetracion_geo`
