# Odoo 18 Stack - Entorno de Pruebas

Stack ligero para levantar Odoo 18 rápidamente en entornos de laboratorio y pruebas (por ejemplo, Killercoda o similares). No está destinado a producción.

## Qué incluye

- **nginx:alpine** como proxy inverso en el puerto 80.
- **odoo:18.0** como aplicación principal.
- **postgres:18-alpine** como base de datos.
- Volúmenes persistentes para datos de Odoo y Postgres.
- Carpeta `addons/` para montar módulos externos como repositorios Git independientes.

## Cómo levantar el stack

1. Cloná este repositorio.
2. Ejecutá el script de setup:

```bash
./setup.sh
```

3. El script te pedirá URLs de repositorios de addons para clonar en `addons/`. Dejalas vacías si no querés bajar ninguno ahora.
4. Cuando termine, accedé a Odoo en `http://localhost:8069` (o el puerto que exponga tu laboratorio).
5. Creá la base de datos desde la interfaz web de Odoo.

## Cómo agregar módulos

Cada módulo se clona como un repositorio Git independiente dentro de `addons/`. Eso permite:

- Mantener el historial de cada módulo por separado.
- No subir código personal o privado al repositorio principal.
- Agregar o quitar módulos sin afectar el resto del stack.

Ejemplo dentro de `setup.sh`: se te pedirá la URL del repo y se clonará automáticamente en `addons/`.

## Variables de entorno

Este stack no usa archivo `.env`. Las credenciales de la base de datos están definidas directamente en `docker-compose.yml`:

- Usuario: `odoo`
- Contraseña: `odoo`
- Base de datos: `odoo`

## Advertencia de seguridad

**No subas código privado, módulos de empresa ni información confidencial a este repositorio ni a plataformas de laboratorio públicas como Killercoda.**

- Los laboratorios son entornos temporales y compartidos. Todo lo que subas puede ser accesible por otros usuarios.
- Este stack está pensado para experimentar con Odoo y probar módulos públicos o propios que no sean sensibles.
- Para módulos de empresa o código privado, usá tu propio equipo o servidor privado.

## Estructura de carpetas

```
odoo-stack/
├── addons/           # Módulos externos (se ignora el contenido en Git, solo se sube .gitkeep)
├── config/           # odoo.conf local (no se sube al repositorio por .gitignore)
├── nginx/            # Configuración de nginx
├── docker-compose.yml
├── setup.sh
├── .gitignore
└── README.md
```

## Requisitos

- Docker y Docker Compose (o el plugin `docker compose`).
- Git para clonar addons externos.
