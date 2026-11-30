# HANDOFF — Medical CMS Platform

**Proyecto:** Medical CMS Platform
**Estado:** Desarrollo activo
**Rama actual:** `develop`
**Última actualización:** 2026-08-13
**Último commit:** `bd03f`
**Mensaje del commit:** `feat: add clinic model and database initialization`

---

# 1. Propósito de este documento

Este documento funciona como punto de continuidad del proyecto.

Su objetivo es permitir retomar el desarrollo en una nueva conversación sin perder:

- contexto técnico;
- decisiones tomadas;
- estructura actual;
- avances realizados;
- problemas solucionados;
- conceptos aprendidos;
- metodología de trabajo;
- próximos pasos.

La prioridad no es solamente construir el sistema, sino utilizar el proyecto como medio para aprender desarrollo backend de forma progresiva y adquirir independencia al programar.

---

# 2. Proyecto

## Nombre

```text
Medical CMS Platform

Descripción

Plataforma SaaS orientada a la gestión integral de clínicas, consultorios y profesionales de la salud.

El sistema está pensado para permitir la administración de diferentes áreas de una organización médica desde una plataforma centralizada.

3. Objetivo general

Construir una plataforma backend profesional utilizando:

Descripción

Plataforma SaaS orientada a la gestión integral de clínicas, consultorios y profesionales de la salud.

El sistema está pensado para permitir la administración de diferentes áreas de una organización médica desde una plataforma centralizada.

3. Objetivo general

Construir una plataforma backend profesional utilizando:

El desarrollo se realiza de forma progresiva, priorizando primero una base sólida antes de agregar funcionalidades complejas.

4. Stack tecnológico actual
Backend
Python
FastAPI
SQLAlchemy 2.0
Psycopg 3
Base de datos
PostgreSQL 17
Infraestructura
Docker
Docker Compose
Frontend

Actualmente se mantiene separado del backend.

Tecnologías previstas:

HTML5
CSS3
JavaScript
5. Entorno de desarrollo

Sistema operativo:

Windows 11

Editor:

Visual Studio Code

Entorno virtual:

.venv

El entorno virtual se encuentra dentro del repositorio.

Los comandos Python se ejecutan normalmente con el entorno virtual activado.

Ejemplo:

(.venv) PS H:\...\medical-cms-platform>
6. Repositorio Git

Repositorio:

medical-cms-platform

Rama principal de trabajo:

develop

Rama estable:

main

La estrategia actual es desarrollar en:

develop

y posteriormente integrar los cambios en:

main
7. Estado de Git

Último commit:

bd03f

Mensaje:

feat: add clinic model and database initialization

El commit contiene:

configuración de SQLAlchemy;
inicialización de base de datos;
primer modelo Clinic;
registro de modelos;
documentación del bloque;
eliminación de archivos de documentación vacíos.

Antes de continuar, verificar siempre:

git status

El estado esperado después del push es:

nothing to commit, working tree clean
8. Docker y PostgreSQL

PostgreSQL se ejecuta mediante Docker Compose.

La imagen utilizada es:

postgres:17

El contenedor actual es:

medical-cms-platform-postgres-1

El puerto publicado es:

5432:5432

La base de datos utilizada por la aplicación es:

medical_cms
9. Verificación de PostgreSQL

Para iniciar el entorno:

docker compose up -d

Para comprobar el estado:

docker compose ps

El contenedor debe aparecer como:

Up

Ejemplo:

medical-cms-platform-postgres-1
postgres:17
Up
0.0.0.0:5432->5432/tcp
10. Configuración de SQLAlchemy

El archivo principal de conexión es:

backend/app/database.py

Actualmente contiene una estructura equivalente a:

from sqlalchemy import create_engine
from sqlalchemy.orm import DeclarativeBase, sessionmaker


from app.config.settings import settings




DATABASE_URL = (
    f"postgresql+psycopg://"
    f"{settings.db_user}:{settings.db_password}"
    f"@{settings.db_host}:{settings.db_port}"
    f"/{settings.db_name}"
)




engine = create_engine(DATABASE_URL)




class Base(DeclarativeBase):
    pass




SessionLocal = sessionmaker(
    autocommit=False,
    autoflush=False,
    bind=engine,
)

Además existe la dependencia:

def get_db():
    db = SessionLocal()


    try:
        yield db
    finally:
        db.close()
11. Concepto de engine

engine representa la conexión/configuración que SQLAlchemy utiliza para comunicarse con PostgreSQL.

Se comprobó:

python -c "from app.database import engine; print(engine)"

Resultado:

Engine(postgresql+psycopg://postgres:***@localhost:5432/medical_cms)

Esto confirmó que SQLAlchemy está utilizando:

PostgreSQL
+
Psycopg
+
medical_cms
12. Verificación de conexión

Se ejecutó una consulta sencilla:

python -c "from app.database import engine; from sqlalchemy import text; connection = engine.connect(); print(connection.execute(text('SELECT 1')).scalar()); connection.close()"

Resultado:

1

Esto confirmó que:

FastAPI/Python
       ↓
SQLAlchemy
       ↓
Psycopg
       ↓
PostgreSQL

pueden comunicarse correctamente.

13. Concepto de Session

Se configuró:

SessionLocal = sessionmaker(...)

Una instancia:

db = SessionLocal()

produce:

<class 'sqlalchemy.orm.session.Session'>

La Session será utilizada para trabajar con los datos.

Conceptualmente:

Session
   ↓
prepara y gestiona operaciones
   ↓
SQLAlchemy
   ↓
PostgreSQL

Todavía estamos comenzando a trabajar con este concepto.

14. Concepto de get_db()

La dependencia actual es:

def get_db():
    db = SessionLocal()


    try:
        yield db
    finally:
        db.close()

yield se utiliza aquí para entregar temporalmente la sesión al código que la necesita.

Después de terminar el uso de la sesión:

finally:
    db.close()

la sesión se cierra.

Conceptualmente:

Crear Session
     ↓
Entregar Session
     ↓
Utilizar Session
     ↓
Cerrar Session
15. FastAPI

El punto de entrada principal es:

backend/app/main.py

La aplicación se crea mediante:

app = FastAPI(
    title=settings.app_name,
    description="API principal para gestión de clínicas y consultorios médicos",
    version=settings.app_version,
    debug=settings.debug,
)

Actualmente existe un endpoint inicial:

@app.get("/")
def root():
    return {
        "message": "✅ Medical CMS API funcionando correctamente",
        "status": "🟢 Online",
    }

También se verificó que la aplicación puede cargarse:

python -c "from app.main import app; print(app)"

Resultado:

<fastapi.applications.FastAPI object ...>
16. Servidor FastAPI

Para iniciar el servidor:

uvicorn app.main:app --reload

Resultado esperado:

Uvicorn running on http://127.0.0.1:8000
Application startup complete.

La ruta:

GET /

responde correctamente con:

{
    "message": "✅ Medical CMS API funcionando correctamente",
    "status": "🟢 Online"
}
17. Primer modelo SQLAlchemy

Se creó:

backend/app/models/clinic.py

Contenido actual:

from sqlalchemy.orm import Mapped, mapped_column


from app.database import Base




class Clinic(Base):
    __tablename__ = "clinics"


    id: Mapped[int] = mapped_column(primary_key=True)
    name: Mapped[str] = mapped_column(nullable=False)
18. Concepto de Clinic

Clinic es una clase Python que representa una entidad del sistema.

Conceptualmente:

Clinic
   ↓
modelo Python
   ↓
SQLAlchemy
   ↓
tabla clinics

La clase hereda de:

Base

para que SQLAlchemy pueda reconocerla como modelo.

19. __tablename__

Se definió:

__tablename__ = "clinics"

Esto indica el nombre de la tabla en PostgreSQL.

Por lo tanto:

Python:
Clinic


PostgreSQL:
clinics
20. Mapped

Se está utilizando la sintaxis moderna de SQLAlchemy 2.0.

Ejemplo:

id: Mapped[int]

indica que el atributo:

id

forma parte del mapeo SQLAlchemy y utiliza un tipo:

int

Otro ejemplo:

name: Mapped[str]

indica:

name
↓
texto

Mapped pertenece a SQLAlchemy.

No es una comprensión de listas de Python.

Es una herramienta de tipado y mapeo proporcionada por SQLAlchemy.

21. mapped_column()

Se utiliza para configurar las columnas.

Ejemplo:

id: Mapped[int] = mapped_column(primary_key=True)

Conceptualmente:

Mapped
   ↓
qué tipo de dato representa


mapped_column()
   ↓
cómo se configura la columna
22. Primary Key

El campo:

id: Mapped[int] = mapped_column(primary_key=True)

define la clave primaria.

Su función es identificar de forma única cada registro.

Ejemplo:

id     name
--------------------
1      Clínica Norte
2      Clínica Sur
3      Clínica Central
23. nullable=False

La columna:

name: Mapped[str] = mapped_column(nullable=False)

indica que name no puede quedar vacío (NULL).

Ejemplo:

id     name
--------------------
1      Clínica Norte
2      Clínica Sur
3      NULL            ❌
24. unique=True

unique=True fue estudiado como una restricción que impide valores repetidos.

Ejemplo:

name: Mapped[str] = mapped_column(unique=True)

impediría:

Clínica Norte
Clínica Norte

No se aplicó actualmente a Clinic.name porque diferentes clínicas podrían tener el mismo nombre.

La decisión depende de las reglas reales del negocio.

25. Base.metadata

Los modelos registrados forman parte de:

Base.metadata

Se comprobó:

python -c "from app.database import Base; from app.models.clinic import Clinic; print(Base.metadata.tables.keys())"

Resultado:

dict_keys(['clinics'])

Esto demuestra que SQLAlchemy conoce la tabla:

clinics
26. Columnas registradas

Se comprobó:

python -c "from app.database import Base; from app.models.clinic import Clinic; table = Base.metadata.tables['clinics']; print(table.columns.keys())"

Resultado:

['id', 'name']

Por lo tanto SQLAlchemy reconoce:

clinics
├── id
└── name
27. Registro de modelos

Se creó:

backend/app/models/__init__.py

con:

from app.models.clinic import Clinic

Esto permite importar el modelo desde el paquete:

app.models

y ayuda a que el modelo sea cargado antes de ejecutar la creación de tablas.

28. Error de import circular

Durante la configuración apareció:

ImportError: cannot import name 'Clinic'
from partially initialized module 'app.models'
(most likely due to a circular import)

La causa fue utilizar:

from app.models import Clinic

dentro de:

app/models/__init__.py

Esto generaba un ciclo:

app.models
    ↓
models/__init__.py
    ↓
app.models
    ↓
models/__init__.py

La solución fue utilizar:

from app.models.clinic import Clinic

Esto eliminó el ciclo.

29. Inicialización de base de datos

Se creó:

backend/app/database_init.py

Contenido:

from app.database import Base, engine
from app.models import Clinic




Base.metadata.create_all(bind=engine)
30. Base.metadata.create_all()

Esta instrucción:

Base.metadata.create_all(bind=engine)

le indica a SQLAlchemy que cree las tablas conocidas por Base.metadata que todavía no existen en PostgreSQL.

Conceptualmente:

Modelos
   ↓
Base.metadata
   ↓
create_all()
   ↓
engine
   ↓
PostgreSQL
31. Creación de la tabla

Se ejecutó:

python -c "import app.database_init"

El comando terminó sin errores.

Posteriormente se comprobó:

python -c "from sqlalchemy import inspect; from app.database import engine; inspector = inspect(engine); print(inspector.get_table_names())"

Resultado:

['clinics']

Esto confirmó que la tabla existe realmente en PostgreSQL.

32. Estructura real de PostgreSQL

Se ejecutó:

python -c "from sqlalchemy import inspect; from app.database import engine; inspector = inspect(engine); print(inspector.get_columns('clinics'))"

Resultado:

[
    {
        'name': 'id',
        'type': INTEGER(),
        'nullable': False,
        'default': "nextval('clinics_id_seq'::regclass)",
        'autoincrement': True,
        'comment': None
    },
    {
        'name': 'name',
        'type': VARCHAR(),
        'nullable': False,
        'default': None,
        'autoincrement': False,
        'comment': None
    }
]

Esto confirma:

clinics
├── id
│   ├── INTEGER
│   ├── NOT NULL
│   ├── PRIMARY KEY
│   └── autoincrement
│
└── name
    ├── VARCHAR
    └── NOT NULL
33. Primer recorrido completo

Hasta este punto se consiguió completar el primer recorrido real:

Clase Python
     ↓
Modelo SQLAlchemy
     ↓
Base.metadata
     ↓
create_all()
     ↓
Engine
     ↓
PostgreSQL
     ↓
Tabla real

Esto es un hito importante del proyecto.

34. Estructura actual relevante

La estructura relevante del backend actualmente es:

backend/
└── app/
    ├── api/
    ├── config/
    ├── core/
    ├── database/
    ├── database.py
    ├── database_init.py
    ├── dependencies/
    ├── main.py
    ├── middleware/
    ├── models/
    │   ├── __init__.py
    │   └── clinic.py
    ├── repositories/
    ├── routes/
    ├── schemas/
    ├── security/
    ├── services/
    └── utils/

No todas estas carpetas están siendo utilizadas todavía.

Muchas forman parte de la arquitectura prevista para etapas posteriores.

35. Documentación

La documentación del proyecto se mantiene dentro de:

docs/

Estructura actual relevante:

docs/
├── architecture/
├── decisions/
├── history/
├── learning/
├── product/
├── project-management/
├── roadmap/
├── setup/
├── sprints/
├── technical-journal/
├── glossary.md
├── project-history.md
└── README.md
36. Diario técnico

El diario técnico se encuentra en:

docs/technical-journal/

Actualmente se mantiene:

development-log.md

Este archivo contiene información histórica inicial del proyecto.

También se creó:

2026-08-13-sqlalchemy-first-model.md

Este documento contiene la documentación completa del bloque del primer modelo SQLAlchemy.

Los archivos:

day-01.md
day-02.md

estaban vacíos y fueron eliminados.

37. Convención de documentación

A partir de ahora, cuando se documente un bloque:

Se identificará el archivo exacto.
Se entregará el contenido completo.
El contenido estará listo para copiar y guardar.
No se dividirá la documentación en múltiples archivos salvo que sea necesario.
Los documentos deben incluir:
contexto;
situación inicial;
cambios realizados;
conceptos aprendidos;
comandos utilizados;
resultados;
errores encontrados;
soluciones;
estado del bloque;
próximo paso.
38. Metodología de aprendizaje

El usuario se encuentra todavía en una etapa inicial de aprendizaje de programación.

Actualmente lleva aproximadamente cinco meses aprendiendo.

Por esta razón, las explicaciones deben ser:

sencillas;
progresivas;
claras;
con ejemplos concretos;
evitando asumir conocimientos que todavía no fueron explicados;
explicando primero el concepto y después la sintaxis;
mostrando para qué sirve cada elemento;
relacionando código con situaciones reales.
39. Objetivo de aprendizaje

El objetivo no es depender permanentemente de la IA para escribir código.

La meta es desarrollar progresivamente independencia.

El proyecto debe utilizarse como herramienta de aprendizaje.

La IA debe funcionar principalmente como:

Profesor
+
Mentor
+
Revisor
+
Guía

y no solamente como:

Generador automático de código
40. Forma recomendada de explicar código

Para cada concepto nuevo se debe intentar seguir este esquema:

1. ¿Qué es?
2. ¿Para qué sirve?
3. ¿Qué problema resuelve?
4. Sintaxis mínima.
5. Ejemplo sencillo.
6. Ejemplo aplicado al proyecto.
7. Qué ocurre internamente de forma conceptual.
8. Verificación.

Ejemplo:

Si aparece:

id: Mapped[int] = mapped_column(primary_key=True)

primero explicar:

id
↓
nombre del atributo


Mapped[int]
↓
SQLAlchemy sabe que es un valor entero


mapped_column()
↓
configuración de la columna


primary_key=True
↓
identifica de forma única cada registro

Después relacionarlo con PostgreSQL.

41. Evitar sobrecargar al usuario

No introducir demasiados conceptos nuevos simultáneamente.

Si aparece un concepto secundario que no es necesario para continuar, se puede registrar como:

Pendiente de profundizar

y continuar con el objetivo principal.

Ejemplo:

nextval()

fue observado en PostgreSQL, pero no se profundizó porque no era necesario todavía.

42. Uso de la consola

La consola se utiliza principalmente para:

verificar conceptos;
comprobar imports;
comprobar conexiones;
inspeccionar SQLAlchemy;
comprobar PostgreSQL;
validar cambios.

No se debe crear lógica permanente del sistema mediante comandos de consola.

Cuando una funcionalidad forma parte real del proyecto, debe implementarse en su archivo correspondiente.

43. Mejoras de salida de consola

Se planteó mejorar las salidas de consola para hacerlas más visuales.

Por ahora:

NO IMPLEMENTAR

La prioridad actual es comprender primero:

FastAPI;
SQLAlchemy;
sesiones;
modelos;
PostgreSQL;
persistencia.

Las mejoras de presentación de consola se pueden realizar posteriormente.

44. Manejo de errores

Se conversó sobre incorporar manejo de excepciones mediante:

try:
    ...
except:
    ...

Por ahora no se debe introducir manejo de errores complejo sin necesidad.

Primero se debe comprender correctamente:

qué operación hacemos
↓
qué puede fallar
↓
cómo funciona normalmente

Después se incorporarán estrategias de manejo de errores apropiadas.

45. Estado actual del modelo Clinic

Actualmente:

class Clinic(Base):
    __tablename__ = "clinics"


    id: Mapped[int] = mapped_column(primary_key=True)
    name: Mapped[str] = mapped_column(nullable=False)

Todavía no se agregaron:

dirección;
teléfono;
email;
ciudad;
país;
timestamps;
relaciones;
usuarios;
profesionales.

No agregar campos solamente por anticipación.

Primero comprender el flujo básico.

46. Próximo bloque

El siguiente paso recomendado es trabajar con Session.

Objetivo:

Crear el primer registro real.

Flujo:

Crear objeto Clinic
       ↓
Session
       ↓
add()
       ↓
commit()
       ↓
PostgreSQL
       ↓
Registro persistido

Posteriormente:

SELECT
   ↓
consultar registro
   ↓
mostrar resultado
47. Primer objetivo práctico siguiente

Crear algo conceptualmente equivalente a:

clinic = Clinic(
    name="Clínica Central"
)

Después:

db.add(clinic)

Luego:

db.commit()

Y finalmente consultar el registro.

No avanzar a relaciones entre modelos hasta comprender este ciclo.

48. Conceptos pendientes inmediatos

Antes de avanzar demasiado, deben quedar claros:

qué es una Session;
qué hace add();
qué hace commit();
qué hace refresh();
diferencia entre objeto Python y registro SQL;
qué significa INSERT;
cómo consultar registros;
qué hace SELECT;
cómo cerrar correctamente una sesión.
49. Arquitectura conceptual actual

El sistema se está construyendo con esta idea:

Frontend
    ↓
FastAPI
    ↓
Routes / API
    ↓
Services
    ↓
Repositories
    ↓
SQLAlchemy
    ↓
PostgreSQL

No todas las capas están implementadas todavía.

La arquitectura completa se construirá progresivamente.

50. Regla importante para el desarrollo

No introducir tecnologías nuevas sin consultarlo previamente.

El stack acordado actualmente es:

Python
FastAPI
SQLAlchemy 2.0
PostgreSQL
Docker
Docker Compose
HTML
CSS
JavaScript

Si aparece la necesidad de incorporar una nueva tecnología, primero se debe explicar:

qué problema resuelve;
por qué podría ser necesaria;
alternativas;
impacto en el proyecto.

Después se decide si se incorpora.

51. Git — flujo de trabajo

Antes de modificar:

git status

Después de trabajar:

git status

Comprobar problemas de formato:

git --no-pager diff --check

Antes del commit:

git --no-pager diff --cached --stat
git --no-pager diff --cached --check

Después:

git commit -m "tipo: descripción"

Y finalmente:

git push origin develop
52. Convención de commits

Actualmente se utiliza una convención similar a Conventional Commits.

Ejemplos:

feat: add clinic model
fix: resolve database connection issue
docs: update project documentation
refactor: reorganize database module

El último commit utilizó:

feat: add clinic model and database initialization
53. Último commit

Commit:

bd03f

Mensaje:

feat: add clinic model and database initialization

Incluyó:

backend/app/database.py
backend/app/database_init.py
backend/app/main.py
backend/app/models/__init__.py
backend/app/models/clinic.py
docs/technical-journal/2026-08-13-sqlalchemy-first-model.md
docs/technical-journal/day-01.md
docs/technical-journal/day-02.md

Los dos últimos fueron eliminados porque estaban vacíos.

Se conservó:

docs/technical-journal/development-log.md

porque contenía información histórica.

54. Estado funcional actual

Actualmente se ha comprobado:

Docker PostgreSQL
        ↓
Funcionando


SQLAlchemy
        ↓
Conectado


FastAPI
        ↓
Funcionando


Base
        ↓
Configurada


Clinic
        ↓
Modelo creado


Base.metadata
        ↓
Reconoce clinics


PostgreSQL
        ↓
Tabla clinics creada
55. Lo que todavía NO está implementado

Todavía no se ha desarrollado:

CRUD completo de clínicas;
endpoints de clínicas;
schemas Pydantic;
repositories;
services;
autenticación;
usuarios;
JWT;
permisos;
relaciones entre modelos;
migraciones con Alembic;
tests automatizados;
frontend funcional;
integración completa entre frontend y backend.

No implementar estas partes anticipadamente.

Se deben introducir progresivamente.

56. Próximo objetivo técnico

El siguiente objetivo inmediato es:

Persistencia de un registro Clinic

La sesión será el concepto central.

El recorrido será:

Clinic(...)
    ↓
Session.add()
    ↓
Session.commit()
    ↓
PostgreSQL
    ↓
SELECT
    ↓
Resultado

Este bloque debe utilizarse también para reforzar los conceptos de:

ORM
Session
INSERT
SELECT
commit
refresh
persistencia
57. Punto exacto para retomar

Cuando se retome el proyecto, comenzar desde:

Primer registro de Clinic mediante SQLAlchemy Session

No comenzar nuevamente desde Docker ni desde la creación del modelo.

Ya está comprobado:

PostgreSQL funcionando
SQLAlchemy conectado
Clinic creado
Tabla clinics creada
58. Comandos útiles para comprobar el estado
Git
git status
Docker
docker compose ps
Comprobar engine
python -c "from app.database import engine; print(engine)"
Comprobar Base
python -c "from app.database import Base; print(Base)"
Comprobar Clinic
python -c "from app.models.clinic import Clinic; print(Clinic)"
Comprobar tablas SQLAlchemy
python -c "from app.database import Base; from app.models.clinic import Clinic; print(Base.metadata.tables.keys())"
Comprobar PostgreSQL
python -c "from sqlalchemy import inspect; from app.database import engine; inspector = inspect(engine); print(inspector.get_table_names())"
59. Regla de continuidad

Al comenzar una nueva conversación:

Leer este archivo.
Revisar el estado de Git.
Revisar el último commit.
Confirmar que Docker/PostgreSQL continúa funcionando.
Retomar desde el apartado "Próximo objetivo técnico".
No repetir bloques ya completados salvo que exista una duda concreta.
60. Estado final del HANDOFF
Proyecto:
Medical CMS Platform


Rama:
develop


Último commit:
bd03f


Estado:
Primer modelo SQLAlchemy creado y persistido como tabla PostgreSQL.


Modelo:
Clinic


Tabla:
clinics


Base de datos:
medical_cms


PostgreSQL:
17


ORM:
SQLAlchemy 2.0


API:
FastAPI


Contenedores:
Docker Compose


Próximo bloque:
Persistencia del primer registro Clinic mediante Session.
61. Recordatorio de metodología

El proyecto debe continuar desarrollándose de forma:

Pequeño paso
     ↓
Explicación sencilla
     ↓
Ejemplo
     ↓
Aplicación al proyecto
     ↓
Prueba
     ↓
Comprensión
     ↓
Documentación
     ↓
Git
     ↓
Siguiente paso

La prioridad es que cada bloque deje dos resultados:

1. El proyecto avanza.
2. El desarrollador aprende.

El segundo objetivo es tan importante como el primero.


Este `HANDOFF.md` queda como **documento maestro de continuidad** para las próximas conversaciones.

---

# 62. ACTUALIZACIÓN DEL PROYECTO — CONTEXTO POSTERIOR AL HANDOFF ORIGINAL

**Fecha de actualización:** 2026-08-16

Esta sección se agrega al HANDOFF original y constituye la información más reciente del estado del proyecto.

IMPORTANTE:

El contenido anterior del HANDOFF NO debe modificarse.

Esta sección funciona como actualización posterior y debe considerarse prioritaria cuando exista información contradictoria con secciones históricas anteriores.

---

# 63. Metodología de desarrollo y aprendizaje — Regla permanente

La metodología original continúa vigente y NO debe modificarse.

La forma de trabajo debe mantenerse exactamente como se desarrolló durante los primeros bloques:

```text
Concepto
    ↓
Explicación sencilla
    ↓
Ejemplo
    ↓
Aplicación al proyecto
    ↓
Intento propio
    ↓
Corrección
    ↓
Prueba
    ↓
Verificación
    ↓
Documentación
    ↓
Git
    ↓
Siguiente bloque

El proyecto sigue teniendo dos objetivos simultáneos:

avanzar técnicamente el Medical CMS Platform;
desarrollar progresivamente la independencia del desarrollador.

La IA debe continuar funcionando principalmente como:

Profesor
+
Mentor
+
Revisor
+
Guía

y no solamente como:

Generador automático de código

El usuario debe intentar construir las partes nuevas por sí mismo siempre que el concepto ya haya sido explicado.

Cuando un intento propio contenga errores, primero se debe explicar:

qué está intentando hacer;
qué parte está correcta;
qué parte está incorrecta;
por qué está incorrecta;
cómo corregirla.

No entregar automáticamente código completo cuando sea más conveniente permitir un nuevo intento del usuario.

64. Regla nueva — Cambios de arquitectura, stack o tecnología

Se establece explícitamente:

No modificar tecnologías, lenguajes, arquitectura principal ni incorporar nuevas tecnologías sin autorización previa del usuario.

Actualmente NO se autoriza ningún cambio en el stack.

Stack actual confirmado:

Python
FastAPI
SQLAlchemy 2.0
Psycopg 3
PostgreSQL 17
Docker
Docker Compose
HTML5
CSS3
JavaScript

Si durante el desarrollo aparece una propuesta de mejora tecnológica:

explicar qué problema resuelve;
explicar ventajas;
explicar desventajas;
explicar alternativas;
explicar impacto sobre el proyecto existente;
esperar autorización del usuario;
recién después implementar.

La filosofía es:

MEJORAR
≠
REEMPLAZAR TODO

La evolución del sistema debe ser incremental.

65. Nueva visión estratégica del producto

La visión del proyecto evolucionó.

El objetivo ya no se limita a construir un CMS básico para una clínica.

La visión actual es:

Medical CMS Platform
↓
Plataforma SaaS médica
↓
Multi-tenant / Multi-centro
↓
Orientada al mercado argentino
↓
Profesionales médicos
Odontólogos
Ortodoncistas
Especialidades
Subespecialidades
Clínicas
Policonsultorios
Centros de diagnóstico
Hospitales / centros con internación como evolución futura

El sistema debe poder evolucionar hacia una plataforma centralizada capaz de manejar múltiples organizaciones y centros manteniendo aislamiento correcto de datos.

66. Posicionamiento estratégico

No se busca competir contra SAP Healthcare mediante cantidad absoluta de funcionalidades.

La estrategia es competir mediante:

Agilidad
+
Costo
+
Usabilidad
+
Implementación rápida
+
Adaptación al mercado argentino
+
Automatización
+
Interoperabilidad
+
Experiencia moderna

Mercado objetivo inicial recomendado:

Clínicas medianas
10–50 profesionales aproximadamente
Policonsultorios
Centros de diagnóstico
Redes de profesionales
Organizaciones médicas que necesitan crecer

No se debe intentar inicialmente competir directamente por funcionalidad empresarial contra:

SAP
Epic
grandes plataformas hospitalarias enterprise

La ventaja buscada es:

Software moderno
+
SaaS
+
Localización argentina
+
Menor complejidad
+
Menor costo de implementación
+
Automatización
+
UX moderna

La expresión:

"El SAP de las clínicas medianas"

puede utilizarse como referencia estratégica interna.

No se considera todavía un slogan comercial definitivo.

67. Diferenciadores futuros identificados

La investigación de mercado permitió identificar los siguientes posibles diferenciadores.

No todos deben implementarse inmediatamente.

Se mantienen como roadmap estratégico.

Multi-tenant / Multi-centro
        ↓
Inventario inteligente
        ↓
Scraping / integración de medicamentos
        ↓
Receta electrónica
        ↓
Historia clínica asistida por IA
        ↓
WhatsApp / Omnicanalidad
        ↓
Telemedicina
        ↓
Auditoría médica
        ↓
Camas y quirófanos
        ↓
Nomenclador de prestaciones
        ↓
Portal paciente
        ↓
Facturación
        ↓
Auditoría y seguridad avanzada
68. Multi-tenant y Multi-centro

La arquitectura debe evolucionar pensando desde el principio en múltiples organizaciones.

Conceptualmente:

Tenant / Organización
        ↓
Clínicas / Centros
        ↓
Profesionales
        ↓
Pacientes
        ↓
Turnos
        ↓
Historias clínicas
        ↓
Recetas
        ↓
Facturación

Una organización puede tener múltiples centros.

Ejemplo:

Organización Médica Central
    ├── Centro Palermo
    ├── Centro Belgrano
    ├── Centro Caballito
    └── Centro Norte

El objetivo es evitar construir el sistema suponiendo que una instalación equivale a una única clínica.

69. Estrategia de aislamiento de tenants

Se investigó como alternativa utilizar:

Una base de datos PostgreSQL
        ↓
múltiples schemas
        ↓
un schema por tenant / clínica

Ejemplo conceptual:

public
clinica_central
clinica_oeste
clinica_norte

También se investigó el uso de:

SET search_path TO ...

como mecanismo para seleccionar el schema de trabajo.

IMPORTANTE:

Esto NO está aprobado como arquitectura definitiva.

No debe implementarse todavía.

search_path por sí solo no debe considerarse una garantía completa de aislamiento de seguridad.

Antes de adoptar este enfoque será necesario comparar:

Schemas por tenant
vs.
tenant_id en tablas
vs.
Row Level Security
vs.
Arquitectura híbrida

La decisión debe realizarse posteriormente considerando:

seguridad;
complejidad;
migraciones;
rendimiento;
mantenimiento;
backup;
escalabilidad;
recuperación;
aislamiento.
70. Escalabilidad PostgreSQL

Se investigaron buenas prácticas para evitar que una base centralizada se convierta en un problema de rendimiento.

Se consideran especialmente:

Indexación inteligente
+
consultas optimizadas
+
UUIDs para determinadas entidades
+
almacenamiento externo de archivos

No significa que debamos aplicar todas estas decisiones inmediatamente.

Se deben introducir cuando el modelo correspondiente sea diseñado.

71. UUID — decisión futura

Se identificó como posible mejora utilizar UUID para entidades sensibles o que puedan exponerse mediante APIs.

Especialmente:

Patient
MedicalRecord
Prescription
Study
Document

Motivos:

evitar identificadores secuenciales predecibles;
facilitar determinadas integraciones;
facilitar migraciones/fusiones;
desacoplar identificadores internos del orden de creación.

IMPORTANTE:

No cambiar actualmente:

Clinic.id

No realizar una migración a UUID solamente por anticipación.

La decisión deberá evaluarse antes de crear las entidades sensibles correspondientes.

72. Archivos médicos y almacenamiento externo

Las historias clínicas pueden contener archivos grandes:

DICOM
PDF
Imágenes
Estudios
Fotos
Audio
Video

La dirección arquitectónica futura recomendada es:

PostgreSQL
↓
metadatos
+
referencia al archivo


Object Storage
↓
archivo físico

Posibles tecnologías futuras:

AWS S3
Google Cloud Storage
Azure Blob Storage
MinIO
Servidor propio

No se autoriza todavía ninguna tecnología de almacenamiento específica.

La decisión se tomará cuando aparezca la necesidad real del módulo de documentos/estudios.

73. Seguridad y datos médicos

La seguridad pasa a considerarse una característica transversal del sistema.

Las historias clínicas y datos de salud deben manejarse como información especialmente sensible.

Aspectos futuros prioritarios:

Autenticación
        ↓
Autorización
        ↓
Tenant
        ↓
Centro
        ↓
Profesional
        ↓
Paciente
        ↓
Historia clínica

También:

Auditoría
↓
quién
↓
qué hizo
↓
sobre qué dato
↓
cuándo

La Ley 25.326 establece reglas específicas para datos relativos a la salud y exige medidas técnicas y organizativas para preservar seguridad y confidencialidad. Esta normativa deberá considerarse desde el diseño de los módulos clínicos y de seguridad.

74. Auditoría médica

Se identificó como posible diferenciador de alto valor comercial.

Objetivo:

Prestación
    ↓
Código
    ↓
Obra social / Prepaga
    ↓
Reglas
    ↓
¿Requiere autorización?
    ↓
¿Falta documentación?
    ↓
¿Existe riesgo de débito?

La idea es que el sistema pueda detectar problemas antes de que la clínica facture una prestación que luego sea rechazada.

Este módulo se considera futuro.

No implementar todavía.

75. Scraping e inteligencia de inventario

El scraping deja de considerarse únicamente una función para obtener datos.

La visión futura es:

Fuentes externas
      ↓
Medicamentos
      ↓
Código / Troquel
      ↓
Precios
      ↓
Stock
      ↓
Alertas
      ↓
Gestión de inventario

Posibles fuentes y referencias a investigar posteriormente:

Vademécums
Manual Farmacéutico / Kairos
Alfabeta
Proveedores
Fuentes oficiales

IMPORTANTE:

No asumir que una fuente puede scrapearse legal o técnicamente sin restricciones.

Antes de implementar cada integración se deberá comprobar:

disponibilidad;
permisos;
términos de uso;
API oficial si existe;
frecuencia de actualización;
estructura de datos;
estabilidad;
legalidad de la extracción.
76. Obras sociales y prepagas

Se identificó una posible evolución del inventario y facturación:

Paciente
↓
Obra social / Prepaga
↓
Plan
↓
Medicamento / práctica / prestación
↓
Cobertura
↓
Autorización
↓
Facturación

El objetivo sería ayudar a reducir:

errores
+
débitos
+
prestaciones rechazadas

Esta área se considera uno de los posibles diferenciales comerciales del sistema en Argentina.

77. Receta electrónica

La receta electrónica pasa a formar parte de la visión futura del producto.

IMPORTANTE:

No implementar una solución propia suponiendo que basta con generar un PDF firmado.

La normativa argentina vigente establece que las plataformas de prescripción deben cumplir requisitos específicos y estar inscriptas/aprobadas por ReNaPDiS. Además, la Resolución 2214/2025 amplía el alcance de las prescripciones electrónicas a medicamentos, dispositivos, estudios, prácticas y procedimientos, y establece requisitos de interoperabilidad y conservación.

Por lo tanto, cuando llegue este módulo se deberá investigar:

ReNaPDiS
Normativa vigente
Interoperabilidad
CUIR
Repositorios
Prestadores
Farmacias
Plataformas habilitadas

La integración deberá diseñarse a partir de la normativa vigente en el momento de implementación.

78. Firma digital

Se incorporó como conocimiento futuro:

Ley 25.506
Firma electrónica
Firma digital
Certificados
Infraestructura de Firma Digital

La Ley 25.506 reconoce la firma electrónica y digital y establece la eficacia jurídica de la firma digital bajo las condiciones previstas legalmente.

La firma digital también proporciona mecanismos de presunción de autoría e integridad según el marco legal aplicable.

No implementar todavía.

Cuando llegue el módulo de recetas/documentos se deberá investigar:

certificadores licenciados;
certificados;
firma digital remota;
normativa vigente;
interoperabilidad;
requisitos de las plataformas sanitarias.
79. Historias clínicas + IA

Se identificó como posible diferenciador de alto valor.

Concepto:

Médico habla
    ↓
Audio
    ↓
Transcripción
    ↓
Estructuración
    ↓
Resumen
    ↓
Historia clínica

Posibles datos:

Motivo de consulta
Síntomas
Antecedentes
Observaciones
Diagnóstico
Plan
Indicaciones

IMPORTANTE:

La IA debe plantearse inicialmente como:

Asistente del profesional

y no como:

sustituto de decisión clínica

El profesional debe mantener el control sobre la información clínica final.

Se investigarán posteriormente:

LLMs locales
APIs
Speech-to-text
Procesamiento de lenguaje
Privacidad
Anonimización
Auditoría

No implementar todavía.

80. WhatsApp y omnicanalidad

Se identificó como posible diferenciador comercial importante.

Concepto futuro:

Turno
↓
Confirmación
↓
WhatsApp


Turno
↓
Recordatorio
↓
WhatsApp


Cancelación
↓
WhatsApp


Reagendamiento
↓
WhatsApp

También podrían incorporarse:

Email
SMS
Portal paciente

La integración debe evaluarse posteriormente mediante APIs oficiales y requisitos del proveedor correspondiente.

No incorporar ahora.

81. Telemedicina

Se identificó como módulo futuro.

Conceptualmente:

Turno
↓
Videollamada
↓
Historia clínica
↓
Consulta
↓
Registro
↓
Receta / indicaciones

Se mencionaron proveedores como:

Daily.co
Agora

pero ninguno está aprobado todavía como tecnología definitiva.

La selección futura deberá considerar:

seguridad;
privacidad;
estabilidad;
costos;
grabación;
almacenamiento;
integración con HCE;
requisitos legales;
experiencia de usuario.
82. Camas y quirófanos

Como posible evolución hacia clínicas con internación:

Camas
├── Disponible
├── Ocupada
├── Limpieza
└── Mantenimiento

Y:

Quirófanos
├── Disponible
├── Reservado
├── Preparación
└── Ocupado

La interfaz futura podría utilizar un tablero visual similar a Kanban.

No implementar todavía.

83. Nomenclador de prestaciones

Se identificó como posible módulo complementario al scraping de medicamentos.

Conceptualmente:

Práctica médica
↓
Código estándar
↓
Prestación
↓
Facturación

El objetivo sería evitar errores de carga y ayudar a la administración.

Antes de implementarlo habrá que identificar la fuente oficial/actualizada correspondiente y las reglas de uso.

No implementar todavía.

84. Portal del paciente

Módulo futuro:

Portal Paciente
├── Turnos
├── Recetas
├── Estudios
├── Documentos
└── Historial disponible

Objetivo:

reducir la dependencia de la atención administrativa por teléfono o canales manuales.

El portal deberá respetar:

Autenticación
Autorización
Privacidad
Tenant
Auditoría

No implementar todavía.

85. Facturación

Se identificó como módulo futuro:

Consulta
↓
Pago
↓
Facturación
↓
Comprobante

Se investigará posteriormente la integración vigente con los servicios de facturación electrónica de Argentina.

No fijar todavía:

librería
wrapper
API
proveedor

La selección debe realizarse al llegar al módulo y revisar la documentación oficial vigente.

86. Stack tecnológico — conclusión de la investigación

Después de analizar la nueva visión, NO se considera necesario cambiar el stack actual.

Stack confirmado:

Python
FastAPI
SQLAlchemy 2.0
Psycopg 3
PostgreSQL 17
Docker
Docker Compose
HTML
CSS
JavaScript

Ventajas para la evolución futura:

Python
→ IA
→ scraping
→ automatización
→ procesamiento


FastAPI
→ APIs
→ integraciones
→ servicios


SQLAlchemy
→ ORM
→ relaciones
→ consultas
→ PostgreSQL


PostgreSQL
→ datos relacionales
→ integridad
→ indexación
→ auditoría
→ multi-tenant


Docker
→ despliegue
→ aislamiento
→ servicios futuros

No se autoriza ningún cambio de stack actualmente.

87. GitHub — nuevo estado

El repositorio:

medical-cms-platform

ahora se encuentra:

PRIVATE

El único colaborador actualmente es el propietario del proyecto.

Esto se decidió porque el software se considera propietario y todavía se encuentra en desarrollo.

Flujo de trabajo:

Local
↓
develop
↓
commit
↓
push
↓
GitHub privado

No se modificó el flujo de Git.

IMPORTANTE:

Nunca subir al repositorio:

.env
Contraseñas
Tokens
API Keys
JWT secrets
Certificados privados
Claves privadas
Credenciales
Datos reales de pacientes
Historias clínicas reales
Recetas reales
Documentos médicos reales
88. Documentación de bloques completados

Durante las conversaciones posteriores al HANDOFF original se completaron y documentaron los siguientes bloques:

Bloque 2
POST /clinics/

Documento:

docs/technical-journal/2026-08-15-fastapi-first-clinic-endpoint.md
Bloque 3
GET /clinics/
GET /clinics/{clinic_id}

Documento:

docs/technical-journal/2026-08-15-clinic-read-endpoints.md
Bloque 4
PUT /clinics/{clinic_id}

Documento:

docs/technical-journal/2026-08-15-clinic-update-endpoint.md
Bloque 5
DELETE /clinics/{clinic_id}

Documento:

docs/technical-journal/2026-08-15-clinic-delete-endpoint.md

Los documentos se mantienen separados para conservar un historial independiente por bloque.

89. CRUD completo de Clinic

El sistema actualmente posee un CRUD funcional completo para Clinic.

CREATE
POST /clinics/
        ✅


READ
GET /clinics/
        ✅


READ ONE
GET /clinics/{clinic_id}
        ✅


UPDATE
PUT /clinics/{clinic_id}
        ✅


DELETE
DELETE /clinics/{clinic_id}
        ✅
90. Schemas actuales de Clinic

Actualmente deben existir:

ClinicCreate
ClinicUpdate
ClinicResponse

Conceptualmente:

ClinicCreate
↓
entrada para CREATE


ClinicUpdate
↓
entrada para UPDATE


ClinicResponse
↓
salida de API

No crear:

ClinicDelete

porque el DELETE actual no necesita request body.

91. Services actuales de Clinic

El service contiene actualmente:

create_clinic()
get_clinics()
get_clinic()
update_clinic()
delete_clinic()

La responsabilidad conceptual:

create_clinic()
→ crear


get_clinics()
→ obtener todos


get_clinic()
→ obtener uno


update_clinic()
→ actualizar uno


delete_clinic()
→ eliminar uno
92. Refactorización del Bloque 6

Se identificó duplicación en:

get_clinic()
update_clinic()
delete_clinic()

Antes update_clinic() y delete_clinic() repetían:

statement = select(Clinic).where(Clinic.id == clinic_id)
result = db.execute(statement)
clinic = result.scalar_one_or_none()

La refactorización fue:

get_clinic()
      ↑
      ├── GET
      ├── UPDATE
      └── DELETE

Ahora:

clinic = get_clinic(
    db=db,
    clinic_id=clinic_id,
)

se reutiliza desde update_clinic() y delete_clinic().

93. Resultado de la refactorización

La refactorización fue realizada sin introducir nuevas capas.

NO se incorporaron:

GenericRepository
BaseCRUD
BaseService
UnitOfWork
Repository Pattern genérico

La decisión fue mantener la arquitectura sencilla.

Razón:

la eliminación de duplicación conseguida ya aporta valor suficiente y las diferencias entre CREATE, UPDATE y DELETE todavía justifican mantener sus bloques de transacción separados.

94. Pruebas de regresión del Bloque 6

Después de la refactorización se comprobaron:

GET /clinics/3
        ✅


PUT /clinics/10
        ✅


PUT /clinics/10
        ✅


DELETE /clinics/11
        ✅

También se verificó directamente mediante SQLAlchemy que:

get_clinic(10)
→ Clinic encontrada

y:

get_clinics()
→ lista completa

No se detectó que el PUT generara un INSERT.

Durante las pruebas se observó un nuevo registro temporal y posteriormente se comprobó mediante los logs de Uvicorn que dicho registro había sido generado por:

POST /clinics/

y no por:

PUT /clinics/10

Esto confirmó que la refactorización no estaba generando registros adicionales accidentalmente.

95. Codificación UTF-8

Durante el Bloque 6 apareció repetidamente el problema:

No se encontrÃ³ la clÃnica solicitada

El problema correspondía a una representación incorrecta de caracteres.

Se corrigió el archivo:

backend/app/routes/clinic.py

y se verificó mediante Python:

MOJIBAKE: False
UTF8_CORRECTO: True

También se comprobó mediante OpenAPI que GET, PUT y DELETE reciben correctamente:

No se encontró la clínica solicitada

Regla futura:

Archivos del proyecto
↓
UTF-8

No utilizar escapes Unicode como solución normal para textos estáticos en español.

96. Saltos de línea Windows / Git

Durante la comprobación de Git apareció:

LF will be replaced by CRLF

Esto no representa un error funcional.

Es una advertencia relacionada con la normalización de finales de línea en Windows.

No se modificó todavía la configuración de Git ni se agregó .gitattributes.

Si este comportamiento comienza a generar problemas repetitivos en múltiples archivos, se podrá evaluar una política de finales de línea posteriormente.

No realizar cambios solamente por esta advertencia.

97. Estado de base de datos después de las pruebas

Estado conservado observado:

1 → Clínica Central
2 → Clínica del Oeste
3 → Clínica del Norte Premium
5 → Clínica del Sur
7 → Clinica especial del Oeste

Durante las pruebas del Bloque 6 se creó temporalmente:

10 → Clinica para prueba DELETE

Este registro quedó presente al momento de la última verificación.

IMPORTANTE:

Antes de comenzar a trabajar con nuevas entidades, revisar si el registro id = 10 sigue siendo un dato temporal.

No eliminarlo automáticamente sin verificar su estado.

98. Aprendizajes consolidados

Durante los bloques posteriores al HANDOFF original se consolidaron:

FastAPI
├── APIRouter
├── Depends
├── response_model
├── HTTPException
├── path parameters
├── OpenAPI
└── Swagger


Pydantic
├── BaseModel
├── validación de entrada
├── response schemas
└── ClinicCreate / ClinicUpdate / ClinicResponse


SQLAlchemy
├── Session
├── select()
├── where()
├── execute()
├── scalars()
├── all()
├── scalar_one_or_none()
├── add()
├── commit()
├── refresh()
├── delete()
└── rollback()


HTTP
├── POST
├── GET
├── PUT
├── DELETE
├── 200
├── 204
├── 404
└── 422
99. Conceptos HTTP aprendidos

Se consolidó:

POST
↓
crear


GET
↓
consultar


PUT
↓
actualizar


DELETE
↓
eliminar

Respuestas:

200
↓
operación exitosa con contenido


204
↓
operación exitosa sin contenido


404
↓
recurso inexistente


422
↓
datos recibidos inválidos
100. Diferencia entre Service y Endpoint

Se reforzó una separación importante.

El Service se encarga de lógica relacionada con datos:

Service
↓
Clinic / None
True / False

El Endpoint se encarga de traducir ese resultado a HTTP:

Clinic
↓
200


None
↓
404


True
↓
204


False
↓
404

Esto debe mantenerse en futuras entidades.

101. Primera experiencia de refactorización

El Bloque 6 introdujo una nueva etapa del aprendizaje:

Antes:
escribir código que funciona


Ahora:
escribir código que funciona
+
analizar si puede mantenerse mejor

Regla aprendida:

Refactorizar
≠
cambiar mucho código


Refactorizar
=
mejorar el código
manteniendo el comportamiento

No realizar abstracciones únicamente porque "se ven profesionales".

102. Regla para futuras refactorizaciones

Antes de introducir una abstracción:

Identificar una repetición real.
Confirmar que la repetición genera mantenimiento adicional.
Evaluar si la abstracción mantiene claridad.
Evaluar el beneficio.
Evitar sobre-arquitectura.
Probar que el comportamiento anterior sigue funcionando.
103. Estado actual de Clinic
Modelo
✅


Schema Create
✅


Schema Update
✅


Schema Response
✅


Service Create
✅


Service Read
✅


Service Update
✅


Service Delete
✅


Router Create
✅


Router Read
✅


Router Read One
✅


Router Update
✅


Router Delete
✅


Swagger
✅


OpenAPI
✅


PostgreSQL
✅
104. Estado del Bloque 6

Actualmente:

Bloque 6 — Refactorización

Estado:

Análisis
✅


Duplicación identificada
✅


Refactorización de get_clinic()
✅


update_clinic() reutiliza get_clinic()
✅


delete_clinic() reutiliza get_clinic()
✅


Pruebas GET
✅


Pruebas UPDATE
✅


Pruebas DELETE
✅


Verificación PostgreSQL
✅


Codificación UTF-8
✅


Revisión de diff
✅


Documentación
⏳


Commit
⏳


Push
⏳

El bloque se considera técnicamente terminado, pero todavía debe cerrarse formalmente mediante documentación y Git.

105. Próximo paso inmediato

Antes de crear Patient, completar:

Bloque 6
↓
documentación
↓
git add
↓
git diff --cached
↓
commit
↓
push

Después de cerrar Bloque 6:

Clinic CRUD
        ↓
patrón CRUD de referencia
        ↓
diseño de Patient
106. Próxima entidad — Patient

La siguiente entidad principal candidata es:

Patient

Pero NO comenzar directamente escribiendo el modelo.

Primero analizar:

¿Qué es Patient?
¿Qué datos necesita?
¿Qué datos son sensibles?
¿Qué identifica de forma única al paciente?
¿Qué pertenece al tenant?
¿Qué pertenece al centro?
¿Qué relaciones tendrá?
¿Qué identificadores deberá utilizar?

Se debe evaluar especialmente:

UUID
Tenant
Clinic / Center
DNI
Obra Social / Prepaga
Datos de contacto
Auditoría
Privacidad

No agregar campos anticipadamente sin definir primero el dominio.

107. Modelo conceptual futuro de Patient

No es implementación todavía.

Es solamente una referencia conceptual:

Tenant
   ↓
Clinic / Center
   ↓
Patient
   ├── Datos personales
   ├── Identificación
   ├── Contacto
   ├── Cobertura
   ├── Turnos
   ├── Historias clínicas
   ├── Recetas
   ├── Estudios
   └── Documentos

Las relaciones se definirán posteriormente.

108. Nueva regla para entidades médicas

Antes de crear entidades como:

Patient
MedicalRecord
Prescription
Study

se debe evaluar:

Seguridad
+
Privacidad
+
Auditoría
+
Tenant
+
Identificador
+
Relaciones

No empezar por el CRUD simplemente porque ya sabemos hacerlo.

Primero definir correctamente el modelo de negocio.

109. Diferencia entre CRUD de ejemplo y dominio real

Clinic fue utilizado como entidad de aprendizaje.

Su CRUD sirvió para aprender:

CREATE
READ
UPDATE
DELETE

Pero las entidades médicas futuras pueden tener reglas mucho más complejas.

Por ejemplo:

Patient
↓
no debería eliminarse físicamente de cualquier forma

y:

MedicalRecord
↓
requiere trazabilidad
↓
auditoría
↓
historial

Por lo tanto no asumir que todos los recursos del sistema tendrán exactamente el mismo comportamiento que Clinic.

110. Estrategia futura de CRUD

El CRUD aprendido con Clinic debe utilizarse como:

Patrón de aprendizaje
+
referencia

No como una plantilla que se copie ciegamente a todas las entidades.

Cada nueva entidad debe analizar:

¿CRUD simple?
¿CRUD con reglas?
¿Soft delete?
¿Auditoría?
¿Histórico?
¿Inmutabilidad?
¿Relaciones?
¿Permisos?
111. Repositorio GitHub

Estado actual:

medical-cms-platform
↓
PRIVATE

Rama:

develop

Rama estable:

main

El flujo continúa:

develop
↓
commit
↓
push
↓
GitHub privado

El repositorio es propiedad del usuario y no debe hacerse público sin decisión explícita.

112. Propiedad intelectual y exposición del código

El proyecto se considera software propietario.

Por esta razón:

Repositorio
→ privado


Código
→ no publicar sin autorización


Documentación técnica
→ privada


Secrets
→ nunca subir


Datos reales
→ nunca subir

No convertir el repositorio en público sin evaluar previamente:

propiedad intelectual;
licenciamiento;
código que se desea revelar;
documentación que se desea publicar;
dependencias;
secretos;
copias/forks existentes.
113. Nueva visión comercial

La propuesta de valor futura se basa en:

SaaS
+
Multi-tenant
+
Multi-centro
+
UX moderna
+
Mercado argentino
+
Automatización
+
WhatsApp
+
Receta electrónica
+
Inventario
+
Auditoría
+
HCE
+
IA
+
Facturación

Pero estas funcionalidades deben implementarse progresivamente.

No intentar construirlas todas al mismo tiempo.

114. Prioridad de producto

La prioridad sigue siendo:

1.
Base técnica sólida


2.
Modelo de dominio correcto


3.
Seguridad


4.
CRUDs y funcionalidades fundamentales


5.
Multi-tenant


6.
Integraciones


7.
Automatización


8.
IA


9.
Funcionalidades avanzadas


10.
Escalabilidad comercial

La prioridad exacta puede ajustarse mediante el roadmap.

115. Regla fundamental sobre nuevas tecnologías

No agregar:

React
Vue
Next.js
Redis
RabbitMQ
Kafka
Celery
MongoDB
Kubernetes
AWS
etc.

solamente porque puedan ser útiles en algún momento.

Cada tecnología futura deberá pasar por:

Problema
↓
Necesidad
↓
Alternativas
↓
Ventajas
↓
Desventajas
↓
Impacto
↓
Autorización
↓
Implementación

El stack actual permanece vigente.

116. Regla fundamental sobre funcionalidades futuras

Las funcionalidades futuras identificadas:

Scraping
IA
WhatsApp
Telemedicina
Receta electrónica
Facturación
Portal paciente
Auditoría
Camas
Quirófanos
Nomenclador

son:

ROADMAP

No son funcionalidades autorizadas para implementación inmediata.

Antes de implementarlas:

Analizar
↓
investigar
↓
explicar
↓
estimar impacto
↓
autorizar
↓
implementar
117. Arquitectura conceptual futura

La arquitectura objetivo continúa siendo una evolución de:

Frontend
    ↓
FastAPI
    ↓
Routes / API
    ↓
Services
    ↓
Repositories
    ↓
SQLAlchemy
    ↓
PostgreSQL

Con futuras integraciones:

FastAPI
   ├── WhatsApp
   ├── Receta electrónica
   ├── AFIP / servicios fiscales
   ├── Telemedicina
   ├── Fuentes de medicamentos
   ├── Nomencladores
   └── IA

Y:

PostgreSQL
   ↓
metadatos
   +
datos relacionales

mientras:

Object Storage
   ↓
documentos y archivos pesados

Esta arquitectura es una visión futura y no implica cambios inmediatos.

118. Principio de seguridad futura

Para una plataforma médica se deberá diseñar bajo el principio:

Seguridad desde el diseño

y no:

Seguridad al final

Aspectos futuros:

Password hashing
JWT / autenticación
RBAC
Tenant isolation
Auditoría
Logs
Cifrado
Gestión de secretos
Control de acceso
Backups
Recuperación
Trazabilidad

No implementar todo simultáneamente.

Se deben introducir progresivamente.

119. Regla sobre IA clínica

La IA debe plantearse inicialmente como:

Asistente

No como:

Autoridad clínica

Toda generación automática de contenido médico debe poder:

ser revisada
ser corregida
ser aceptada/rechazada
quedar auditada

El médico debe conservar el control sobre la información clínica final.

120. Regla sobre normativa argentina

Toda integración regulada deberá verificarse con documentación oficial vigente en el momento de implementación.

Especialmente:

Receta electrónica
Firma digital
AFIP / ARCA
SISA
Datos personales
Obras sociales
Facturación
Interoperabilidad sanitaria

No asumir que una investigación realizada hoy será válida indefinidamente.

La normativa debe revisarse nuevamente cuando el módulo vaya a implementarse.

121. Estado final actualizado para continuidad
PROJECT
update_clinic()
delete_clinic()
✅


REGRESSION TESTS
✅


UTF-8
✅


SECURITY STRATEGY
En diseño progresivo


MULTI-TENANT
Visión estratégica
No implementado todavía


PATIENT
Próxima entidad a analizar


NEXT
Cerrar Bloque 6
↓
Commit
↓
Push
↓
Diseñar Patient
122. Punto exacto para retomar en una nueva conversación

Al abrir una nueva conversación:

Leer el HANDOFF original completo.
Leer desde la sección 62 de este documento agregado.
No repetir los bloques 1–5.
Reconocer que Clinic posee CRUD completo.
Reconocer que el repositorio es privado.
Reconocer que el Bloque 6 está técnicamente terminado pero pendiente de cierre documental/Git.
Finalizar el cierre del Bloque 6.
Después comenzar el diseño de Patient.

El siguiente objetivo NO es comenzar inmediatamente a copiar el CRUD de Clinic.

Primero:

Patient
↓
analizar dominio
↓
identificar datos
↓
identificar relaciones
↓
identificar tenant
↓
identificar seguridad
↓
evaluar UUID
↓
crear modelo

Después se construirá progresivamente su CRUD.

123. Recordatorio final de metodología

Mantener siempre:

Pequeño paso
     ↓
Explicación
     ↓
Ejemplo
     ↓
Intento propio
     ↓
Corrección
     ↓
Aplicación
     ↓
Prueba
     ↓
Verificación
     ↓
Documentación
     ↓
Git
     ↓
Siguiente paso

No avanzar más rápido sacrificando comprensión.

No introducir tecnologías sin autorización.

No introducir arquitectura innecesaria.

No copiar patrones sin entenderlos.

No modificar bloques históricos ya documentados salvo que exista un error real que requiera corrección.

Cada bloque debe dejar:

Proyecto mejor
+
Desarrollador con más conocimiento
124. Regla definitiva de continuidad

Este HANDOFF actualizado mantiene como prioridad absoluta:

CONTINUIDAD
+
APRENDIZAJE
+
DESARROLLO PROGRESIVO
+
PROPIEDAD DEL SOFTWARE
+
SEGURIDAD
+
EVOLUCIÓN CONTROLADA

La nueva información estratégica amplía la visión del producto.

NO reemplaza las decisiones técnicas ya tomadas.

Las nuevas ideas deberán integrarse progresivamente cuando exista una necesidad concreta y después de la correspondiente evaluación y autorización.

El proyecto sigue teniendo dos objetivos simultáneos:

avanzar técnicamente el Medical CMS Platform;
desarrollar progresivamente la independencia del desarrollador.

La IA debe continuar funcionando principalmente como:

Profesor
+
Mentor
+
Revisor
+
Guía

y no solamente como:

Generador automático de código

El usuario debe intentar construir las partes nuevas por sí mismo siempre que el concepto ya haya sido explicado.

Cuando un intento propio contenga errores, primero se debe explicar:

qué está intentando hacer;
qué parte está correcta;
qué parte está incorrecta;
por qué está incorrecta;
cómo corregirla.

No entregar automáticamente código completo cuando sea más conveniente permitir un nuevo intento del usuario.

64. Regla nueva — Cambios de arquitectura, stack o tecnología

Se establece explícitamente:

No modificar tecnologías, lenguajes, arquitectura principal ni incorporar nuevas tecnologías sin autorización previa del usuario.

Actualmente NO se autoriza ningún cambio en el stack.

Stack actual confirmado:

Python
FastAPI
SQLAlchemy 2.0
Psycopg 3
PostgreSQL 17
Docker
Docker Compose
HTML5
CSS3
JavaScript

Si durante el desarrollo aparece una propuesta de mejora tecnológica:

explicar qué problema resuelve;
explicar ventajas;
explicar desventajas;
explicar alternativas;
explicar impacto sobre el proyecto existente;
esperar autorización del usuario;
recién después implementar.

La filosofía es:

MEJORAR
≠
REEMPLAZAR TODO

La evolución del sistema debe ser incremental.

65. Nueva visión estratégica del producto

La visión del proyecto evolucionó.

El objetivo ya no se limita a construir un CMS básico para una clínica.

La visión actual es:

Medical CMS Platform
↓
Plataforma SaaS médica
↓
Multi-tenant / Multi-centro
↓
Orientada al mercado argentino
↓
Profesionales médicos
Odontólogos
Ortodoncistas
Especialidades
Subespecialidades
Clínicas
Policonsultorios
Centros de diagnóstico
Hospitales / centros con internación como evolución futura

El sistema debe poder evolucionar hacia una plataforma centralizada capaz de manejar múltiples organizaciones y centros manteniendo aislamiento correcto de datos.

66. Posicionamiento estratégico

No se busca competir contra SAP Healthcare mediante cantidad absoluta de funcionalidades.

La estrategia es competir mediante:

Agilidad
+
Costo
+
Usabilidad
+
Implementación rápida
+
Adaptación al mercado argentino
+
Automatización
+
Interoperabilidad
+
Experiencia moderna

Mercado objetivo inicial recomendado:

Clínicas medianas
10–50 profesionales aproximadamente
Policonsultorios
Centros de diagnóstico
Redes de profesionales
Organizaciones médicas que necesitan crecer

No se debe intentar inicialmente competir directamente por funcionalidad empresarial contra:

SAP
Epic
grandes plataformas hospitalarias enterprise

La ventaja buscada es:

Software moderno
+
SaaS
+
Localización argentina
+
Menor complejidad
+
Menor costo de implementación
+
Automatización
+
UX moderna

La expresión:

"El SAP de las clínicas medianas"

puede utilizarse como referencia estratégica interna.

No se considera todavía un slogan comercial definitivo.

67. Diferenciadores futuros identificados

La investigación de mercado permitió identificar los siguientes posibles diferenciadores.

No todos deben implementarse inmediatamente.

Se mantienen como roadmap estratégico.

Multi-tenant / Multi-centro
        ↓
Inventario inteligente
        ↓
Scraping / integración de medicamentos
        ↓
Receta electrónica
        ↓
Historia clínica asistida por IA
        ↓
WhatsApp / Omnicanalidad
        ↓
Telemedicina
        ↓
Auditoría médica
        ↓
Camas y quirófanos
        ↓
Nomenclador de prestaciones
        ↓
Portal paciente
        ↓
Facturación
        ↓
Auditoría y seguridad avanzada
68. Multi-tenant y Multi-centro

La arquitectura debe evolucionar pensando desde el principio en múltiples organizaciones.

Conceptualmente:

Tenant / Organización
        ↓
Clínicas / Centros
        ↓
Profesionales
        ↓
Pacientes
        ↓
Turnos
        ↓
Historias clínicas
        ↓
Recetas
        ↓
Facturación

Una organización puede tener múltiples centros.

Ejemplo:

Organización Médica Central
    ├── Centro Palermo
    ├── Centro Belgrano
    ├── Centro Caballito
    └── Centro Norte

El objetivo es evitar construir el sistema suponiendo que una instalación equivale a una única clínica.

69. Estrategia de aislamiento de tenants

Se investigó como alternativa utilizar:

Una base de datos PostgreSQL
        ↓
múltiples schemas
        ↓
un schema por tenant / clínica

Ejemplo conceptual:

public
clinica_central
clinica_oeste
clinica_norte

También se investigó el uso de:

SET search_path TO ...

como mecanismo para seleccionar el schema de trabajo.

IMPORTANTE:

Esto NO está aprobado como arquitectura definitiva.

No debe implementarse todavía.

search_path por sí solo no debe considerarse una garantía completa de aislamiento de seguridad.

Antes de adoptar este enfoque será necesario comparar:

Schemas por tenant
vs.
tenant_id en tablas
vs.
Row Level Security
vs.
Arquitectura híbrida

La decisión debe realizarse posteriormente considerando:

seguridad;
complejidad;
migraciones;
rendimiento;
mantenimiento;
backup;
escalabilidad;
recuperación;
aislamiento.
70. Escalabilidad PostgreSQL

Se investigaron buenas prácticas para evitar que una base centralizada se convierta en un problema de rendimiento.

Se consideran especialmente:

Indexación inteligente
+
consultas optimizadas
+
UUIDs para determinadas entidades
+
almacenamiento externo de archivos

No significa que debamos aplicar todas estas decisiones inmediatamente.

Se deben introducir cuando el modelo correspondiente sea diseñado.

71. UUID — decisión futura

Se identificó como posible mejora utilizar UUID para entidades sensibles o que puedan exponerse mediante APIs.

Especialmente:

Patient
MedicalRecord
Prescription
Study
Document

Motivos:

evitar identificadores secuenciales predecibles;
facilitar determinadas integraciones;
facilitar migraciones/fusiones;
desacoplar identificadores internos del orden de creación.

IMPORTANTE:

No cambiar actualmente:

Clinic.id

No realizar una migración a UUID solamente por anticipación.

La decisión deberá evaluarse antes de crear las entidades sensibles correspondientes.

72. Archivos médicos y almacenamiento externo

Las historias clínicas pueden contener archivos grandes:

DICOM
PDF
Imágenes
Estudios
Fotos
Audio
Video

La dirección arquitectónica futura recomendada es:

PostgreSQL
↓
metadatos
+
referencia al archivo


Object Storage
↓
archivo físico

Posibles tecnologías futuras:

AWS S3
Google Cloud Storage
Azure Blob Storage
MinIO
Servidor propio

No se autoriza todavía ninguna tecnología de almacenamiento específica.

La decisión se tomará cuando aparezca la necesidad real del módulo de documentos/estudios.

73. Seguridad y datos médicos

La seguridad pasa a considerarse una característica transversal del sistema.

Las historias clínicas y datos de salud deben manejarse como información especialmente sensible.

Aspectos futuros prioritarios:

Autenticación
        ↓
Autorización
        ↓
Tenant
        ↓
Centro
        ↓
Profesional
        ↓
Paciente
        ↓
Historia clínica

También:

Auditoría
↓
quién
↓
qué hizo
↓
sobre qué dato
↓
cuándo

La Ley 25.326 establece reglas específicas para datos relativos a la salud y exige medidas técnicas y organizativas para preservar seguridad y confidencialidad. Esta normativa deberá considerarse desde el diseño de los módulos clínicos y de seguridad.

74. Auditoría médica

Se identificó como posible diferenciador de alto valor comercial.

Objetivo:

Prestación
    ↓
Código
    ↓
Obra social / Prepaga
    ↓
Reglas
    ↓
¿Requiere autorización?
    ↓
¿Falta documentación?
    ↓
¿Existe riesgo de débito?

La idea es que el sistema pueda detectar problemas antes de que la clínica facture una prestación que luego sea rechazada.

Este módulo se considera futuro.

No implementar todavía.

75. Scraping e inteligencia de inventario

El scraping deja de considerarse únicamente una función para obtener datos.

La visión futura es:

Fuentes externas
      ↓
Medicamentos
      ↓
Código / Troquel
      ↓
Precios
      ↓
Stock
      ↓
Alertas
      ↓
Gestión de inventario

Posibles fuentes y referencias a investigar posteriormente:

Vademécums
Manual Farmacéutico / Kairos
Alfabeta
Proveedores
Fuentes oficiales

IMPORTANTE:

No asumir que una fuente puede scrapearse legal o técnicamente sin restricciones.

Antes de implementar cada integración se deberá comprobar:

disponibilidad;
permisos;
términos de uso;
API oficial si existe;
frecuencia de actualización;
estructura de datos;
estabilidad;
legalidad de la extracción.
76. Obras sociales y prepagas

Se identificó una posible evolución del inventario y facturación:

Paciente
↓
Obra social / Prepaga
↓
Plan
↓
Medicamento / práctica / prestación
↓
Cobertura
↓
Autorización
↓
Facturación

El objetivo sería ayudar a reducir:

errores
+
débitos
+
prestaciones rechazadas

Esta área se considera uno de los posibles diferenciales comerciales del sistema en Argentina.

77. Receta electrónica

La receta electrónica pasa a formar parte de la visión futura del producto.

IMPORTANTE:

No implementar una solución propia suponiendo que basta con generar un PDF firmado.

La normativa argentina vigente establece que las plataformas de prescripción deben cumplir requisitos específicos y estar inscriptas/aprobadas por ReNaPDiS. Además, la Resolución 2214/2025 amplía el alcance de las prescripciones electrónicas a medicamentos, dispositivos, estudios, prácticas y procedimientos, y establece requisitos de interoperabilidad y conservación.

Por lo tanto, cuando llegue este módulo se deberá investigar:

ReNaPDiS
Normativa vigente
Interoperabilidad
CUIR
Repositorios
Prestadores
Farmacias
Plataformas habilitadas

La integración deberá diseñarse a partir de la normativa vigente en el momento de implementación.

78. Firma digital

Se incorporó como conocimiento futuro:

Ley 25.506
Firma electrónica
Firma digital
Certificados
Infraestructura de Firma Digital

La Ley 25.506 reconoce la firma electrónica y digital y establece la eficacia jurídica de la firma digital bajo las condiciones previstas legalmente.

La firma digital también proporciona mecanismos de presunción de autoría e integridad según el marco legal aplicable.

No implementar todavía.

Cuando llegue el módulo de recetas/documentos se deberá investigar:

certificadores licenciados;
certificados;
firma digital remota;
normativa vigente;
interoperabilidad;
requisitos de las plataformas sanitarias.
79. Historias clínicas + IA

Se identificó como posible diferenciador de alto valor.

Concepto:

Médico habla
    ↓
Audio
    ↓
Transcripción
    ↓
Estructuración
    ↓
Resumen
    ↓
Historia clínica

Posibles datos:

Motivo de consulta
Síntomas
Antecedentes
Observaciones
Diagnóstico
Plan
Indicaciones

IMPORTANTE:

La IA debe plantearse inicialmente como:

Asistente del profesional

y no como:

sustituto de decisión clínica

El profesional debe mantener el control sobre la información clínica final.

Se investigarán posteriormente:

LLMs locales
APIs
Speech-to-text
Procesamiento de lenguaje
Privacidad
Anonimización
Auditoría

No implementar todavía.

80. WhatsApp y omnicanalidad

Se identificó como posible diferenciador comercial importante.

Concepto futuro:

Turno
↓
Confirmación
↓
WhatsApp


Turno
↓
Recordatorio
↓
WhatsApp


Cancelación
↓
WhatsApp


Reagendamiento
↓
WhatsApp

También podrían incorporarse:

Email
SMS
Portal paciente

La integración debe evaluarse posteriormente mediante APIs oficiales y requisitos del proveedor correspondiente.

No incorporar ahora.

81. Telemedicina

Se identificó como módulo futuro.

Conceptualmente:

Turno
↓
Videollamada
↓
Historia clínica
↓
Consulta
↓
Registro
↓
Receta / indicaciones

Se mencionaron proveedores como:

Daily.co
Agora

pero ninguno está aprobado todavía como tecnología definitiva.

La selección futura deberá considerar:

seguridad;
privacidad;
estabilidad;
costos;
grabación;
almacenamiento;
integración con HCE;
requisitos legales;
experiencia de usuario.
82. Camas y quirófanos

Como posible evolución hacia clínicas con internación:

Camas
├── Disponible
├── Ocupada
├── Limpieza
└── Mantenimiento

Y:

Quirófanos
├── Disponible
├── Reservado
├── Preparación
└── Ocupado

La interfaz futura podría utilizar un tablero visual similar a Kanban.

No implementar todavía.

83. Nomenclador de prestaciones

Se identificó como posible módulo complementario al scraping de medicamentos.

Conceptualmente:

Práctica médica
↓
Código estándar
↓
Prestación
↓
Facturación

El objetivo sería evitar errores de carga y ayudar a la administración.

Antes de implementarlo habrá que identificar la fuente oficial/actualizada correspondiente y las reglas de uso.

No implementar todavía.

84. Portal del paciente

Módulo futuro:

Portal Paciente
├── Turnos
├── Recetas
├── Estudios
├── Documentos
└── Historial disponible

Objetivo:

reducir la dependencia de la atención administrativa por teléfono o canales manuales.

El portal deberá respetar:

Autenticación
Autorización
Privacidad
Tenant
Auditoría

No implementar todavía.

85. Facturación

Se identificó como módulo futuro:

Consulta
↓
Pago
↓
Facturación
↓
Comprobante

Se investigará posteriormente la integración vigente con los servicios de facturación electrónica de Argentina.

No fijar todavía:

librería
wrapper
API
proveedor

La selección debe realizarse al llegar al módulo y revisar la documentación oficial vigente.

86. Stack tecnológico — conclusión de la investigación

Después de analizar la nueva visión, NO se considera necesario cambiar el stack actual.

Stack confirmado:

Python
FastAPI
SQLAlchemy 2.0
Psycopg 3
PostgreSQL 17
Docker
Docker Compose
HTML
CSS
JavaScript

Ventajas para la evolución futura:

Python
→ IA
→ scraping
→ automatización
→ procesamiento


FastAPI
→ APIs
→ integraciones
→ servicios


SQLAlchemy
→ ORM
→ relaciones
→ consultas
→ PostgreSQL


PostgreSQL
→ datos relacionales
→ integridad
→ indexación
→ auditoría
→ multi-tenant


Docker
→ despliegue
→ aislamiento
→ servicios futuros

No se autoriza ningún cambio de stack actualmente.

87. GitHub — nuevo estado

El repositorio:

medical-cms-platform

ahora se encuentra:

PRIVATE

El único colaborador actualmente es el propietario del proyecto.

Esto se decidió porque el software se considera propietario y todavía se encuentra en desarrollo.

Flujo de trabajo:

Local
↓
develop
↓
commit
↓
push
↓
GitHub privado

No se modificó el flujo de Git.

IMPORTANTE:

Nunca subir al repositorio:

.env
Contraseñas
Tokens
API Keys
JWT secrets
Certificados privados
Claves privadas
Credenciales
Datos reales de pacientes
Historias clínicas reales
Recetas reales
Documentos médicos reales
88. Documentación de bloques completados

Durante las conversaciones posteriores al HANDOFF original se completaron y documentaron los siguientes bloques:

Bloque 2
POST /clinics/

Documento:

docs/technical-journal/2026-08-15-fastapi-first-clinic-endpoint.md
Bloque 3
GET /clinics/
GET /clinics/{clinic_id}

Documento:

docs/technical-journal/2026-08-15-clinic-read-endpoints.md
Bloque 4
PUT /clinics/{clinic_id}

Documento:

docs/technical-journal/2026-08-15-clinic-update-endpoint.md
Bloque 5
DELETE /clinics/{clinic_id}

Documento:

docs/technical-journal/2026-08-15-clinic-delete-endpoint.md

Los documentos se mantienen separados para conservar un historial independiente por bloque.

89. CRUD completo de Clinic

El sistema actualmente posee un CRUD funcional completo para Clinic.

CREATE
POST /clinics/
        ✅


READ
GET /clinics/
        ✅


READ ONE
GET /clinics/{clinic_id}
        ✅


UPDATE
PUT /clinics/{clinic_id}
        ✅


DELETE
DELETE /clinics/{clinic_id}
        ✅
90. Schemas actuales de Clinic

Actualmente deben existir:

ClinicCreate
ClinicUpdate
ClinicResponse

Conceptualmente:

ClinicCreate
↓
entrada para CREATE


ClinicUpdate
↓
entrada para UPDATE


ClinicResponse
↓
salida de API

No crear:

ClinicDelete

porque el DELETE actual no necesita request body.

91. Services actuales de Clinic

El service contiene actualmente:

create_clinic()
get_clinics()
get_clinic()
update_clinic()
delete_clinic()

La responsabilidad conceptual:

create_clinic()
→ crear


get_clinics()
→ obtener todos


get_clinic()
→ obtener uno


update_clinic()
→ actualizar uno


delete_clinic()
→ eliminar uno
92. Refactorización del Bloque 6

Se identificó duplicación en:

get_clinic()
update_clinic()
delete_clinic()

Antes update_clinic() y delete_clinic() repetían:

statement = select(Clinic).where(Clinic.id == clinic_id)
result = db.execute(statement)
clinic = result.scalar_one_or_none()

La refactorización fue:

get_clinic()
      ↑
      ├── GET
      ├── UPDATE
      └── DELETE

Ahora:

clinic = get_clinic(
    db=db,
    clinic_id=clinic_id,
)

se reutiliza desde update_clinic() y delete_clinic().

93. Resultado de la refactorización

La refactorización fue realizada sin introducir nuevas capas.

NO se incorporaron:

GenericRepository
BaseCRUD
BaseService
UnitOfWork
Repository Pattern genérico

La decisión fue mantener la arquitectura sencilla.

Razón:

la eliminación de duplicación conseguida ya aporta valor suficiente y las diferencias entre CREATE, UPDATE y DELETE todavía justifican mantener sus bloques de transacción separados.

94. Pruebas de regresión del Bloque 6

Después de la refactorización se comprobaron:

GET /clinics/3
        ✅


PUT /clinics/10
        ✅


PUT /clinics/10
        ✅


DELETE /clinics/11
        ✅

También se verificó directamente mediante SQLAlchemy que:

get_clinic(10)
→ Clinic encontrada

y:

get_clinics()
→ lista completa

No se detectó que el PUT generara un INSERT.

Durante las pruebas se observó un nuevo registro temporal y posteriormente se comprobó mediante los logs de Uvicorn que dicho registro había sido generado por:

POST /clinics/

y no por:

PUT /clinics/10

Esto confirmó que la refactorización no estaba generando registros adicionales accidentalmente.

95. Codificación UTF-8

Durante el Bloque 6 apareció repetidamente el problema:

No se encontrÃ³ la clÃnica solicitada

El problema correspondía a una representación incorrecta de caracteres.

Se corrigió el archivo:

backend/app/routes/clinic.py

y se verificó mediante Python:

MOJIBAKE: False
UTF8_CORRECTO: True

También se comprobó mediante OpenAPI que GET, PUT y DELETE reciben correctamente:

No se encontró la clínica solicitada

Regla futura:

Archivos del proyecto
↓
UTF-8

No utilizar escapes Unicode como solución normal para textos estáticos en español.

96. Saltos de línea Windows / Git

Durante la comprobación de Git apareció:

LF will be replaced by CRLF

Esto no representa un error funcional.

Es una advertencia relacionada con la normalización de finales de línea en Windows.

No se modificó todavía la configuración de Git ni se agregó .gitattributes.

Si este comportamiento comienza a generar problemas repetitivos en múltiples archivos, se podrá evaluar una política de finales de línea posteriormente.

No realizar cambios solamente por esta advertencia.

97. Estado de base de datos después de las pruebas

Estado conservado observado:

1 → Clínica Central
2 → Clínica del Oeste
3 → Clínica del Norte Premium
5 → Clínica del Sur
7 → Clinica especial del Oeste

Durante las pruebas del Bloque 6 se creó temporalmente:

10 → Clinica para prueba DELETE

Este registro quedó presente al momento de la última verificación.

IMPORTANTE:

Antes de comenzar a trabajar con nuevas entidades, revisar si el registro id = 10 sigue siendo un dato temporal.

No eliminarlo automáticamente sin verificar su estado.

98. Aprendizajes consolidados

Durante los bloques posteriores al HANDOFF original se consolidaron:

FastAPI
├── APIRouter
├── Depends
├── response_model
├── HTTPException
├── path parameters
├── OpenAPI
└── Swagger


Pydantic
├── BaseModel
├── validación de entrada
├── response schemas
└── ClinicCreate / ClinicUpdate / ClinicResponse


SQLAlchemy
├── Session
├── select()
├── where()
├── execute()
├── scalars()
├── all()
├── scalar_one_or_none()
├── add()
├── commit()
├── refresh()
├── delete()
└── rollback()


HTTP
├── POST
├── GET
├── PUT
├── DELETE
├── 200
├── 204
├── 404
└── 422
99. Conceptos HTTP aprendidos

Se consolidó:

POST
↓
crear


GET
↓
consultar


PUT
↓
actualizar


DELETE
↓
eliminar

Respuestas:

200
↓
operación exitosa con contenido


204
↓
operación exitosa sin contenido


404
↓
recurso inexistente


422
↓
datos recibidos inválidos
100. Diferencia entre Service y Endpoint

Se reforzó una separación importante.

El Service se encarga de lógica relacionada con datos:

Service
↓
Clinic / None
True / False

El Endpoint se encarga de traducir ese resultado a HTTP:

Clinic
↓
200


None
↓
404


True
↓
204


False
↓
404

Esto debe mantenerse en futuras entidades.

101. Primera experiencia de refactorización

El Bloque 6 introdujo una nueva etapa del aprendizaje:

Antes:
escribir código que funciona


Ahora:
escribir código que funciona
+
analizar si puede mantenerse mejor

Regla aprendida:

Refactorizar
≠
cambiar mucho código


Refactorizar
=
mejorar el código
manteniendo el comportamiento

No realizar abstracciones únicamente porque "se ven profesionales".

102. Regla para futuras refactorizaciones

Antes de introducir una abstracción:

Identificar una repetición real.
Confirmar que la repetición genera mantenimiento adicional.
Evaluar si la abstracción mantiene claridad.
Evaluar el beneficio.
Evitar sobre-arquitectura.
Probar que el comportamiento anterior sigue funcionando.
103. Estado actual de Clinic
Modelo
✅


Schema Create
✅


Schema Update
✅


Schema Response
✅


Service Create
✅


Service Read
✅


Service Update
✅


Service Delete
✅


Router Create
✅


Router Read
✅


Router Read One
✅


Router Update
✅


Router Delete
✅


Swagger
✅


OpenAPI
✅


PostgreSQL
✅
104. Estado del Bloque 6

Actualmente:

Bloque 6 — Refactorización

Estado:

Análisis
✅


Duplicación identificada
✅


Refactorización de get_clinic()
✅


update_clinic() reutiliza get_clinic()
✅


delete_clinic() reutiliza get_clinic()
✅


Pruebas GET
✅


Pruebas UPDATE
✅


Pruebas DELETE
✅


Verificación PostgreSQL
✅


Codificación UTF-8
✅


Revisión de diff
✅


Documentación
⏳


Commit
⏳


Push
⏳

El bloque se considera técnicamente terminado, pero todavía debe cerrarse formalmente mediante documentación y Git.

105. Próximo paso inmediato

Antes de crear Patient, completar:

Bloque 6
↓
documentación
↓
git add
↓
git diff --cached
↓
commit
↓
push

Después de cerrar Bloque 6:

Clinic CRUD
        ↓
patrón CRUD de referencia
        ↓
diseño de Patient
106. Próxima entidad — Patient

La siguiente entidad principal candidata es:

Patient

Pero NO comenzar directamente escribiendo el modelo.

Primero analizar:

¿Qué es Patient?
¿Qué datos necesita?
¿Qué datos son sensibles?
¿Qué identifica de forma única al paciente?
¿Qué pertenece al tenant?
¿Qué pertenece al centro?
¿Qué relaciones tendrá?
¿Qué identificadores deberá utilizar?

Se debe evaluar especialmente:

UUID
Tenant
Clinic / Center
DNI
Obra Social / Prepaga
Datos de contacto
Auditoría
Privacidad

No agregar campos anticipadamente sin definir primero el dominio.

107. Modelo conceptual futuro de Patient

No es implementación todavía.

Es solamente una referencia conceptual:

Tenant
   ↓
Clinic / Center
   ↓
Patient
   ├── Datos personales
   ├── Identificación
   ├── Contacto
   ├── Cobertura
   ├── Turnos
   ├── Historias clínicas
   ├── Recetas
   ├── Estudios
   └── Documentos

Las relaciones se definirán posteriormente.

108. Nueva regla para entidades médicas

Antes de crear entidades como:

Patient
MedicalRecord
Prescription
Study

se debe evaluar:

Seguridad
+
Privacidad
+
Auditoría
+
Tenant
+
Identificador
+
Relaciones

No empezar por el CRUD simplemente porque ya sabemos hacerlo.

Primero definir correctamente el modelo de negocio.

109. Diferencia entre CRUD de ejemplo y dominio real

Clinic fue utilizado como entidad de aprendizaje.

Su CRUD sirvió para aprender:

CREATE
READ
UPDATE
DELETE

Pero las entidades médicas futuras pueden tener reglas mucho más complejas.

Por ejemplo:

Patient
↓
no debería eliminarse físicamente de cualquier forma

y:

MedicalRecord
↓
requiere trazabilidad
↓
auditoría
↓
historial

Por lo tanto no asumir que todos los recursos del sistema tendrán exactamente el mismo comportamiento que Clinic.

110. Estrategia futura de CRUD

El CRUD aprendido con Clinic debe utilizarse como:

Patrón de aprendizaje
+
referencia

No como una plantilla que se copie ciegamente a todas las entidades.

Cada nueva entidad debe analizar:

¿CRUD simple?
¿CRUD con reglas?
¿Soft delete?
¿Auditoría?
¿Histórico?
¿Inmutabilidad?
¿Relaciones?
¿Permisos?
111. Repositorio GitHub

Estado actual:

medical-cms-platform
↓
PRIVATE

Rama:

develop

Rama estable:

main

El flujo continúa:

develop
↓
commit
↓
push
↓
GitHub privado

El repositorio es propiedad del usuario y no debe hacerse público sin decisión explícita.

112. Propiedad intelectual y exposición del código

El proyecto se considera software propietario.

Por esta razón:

Repositorio
→ privado


Código
→ no publicar sin autorización


Documentación técnica
→ privada


Secrets
→ nunca subir


Datos reales
→ nunca subir

No convertir el repositorio en público sin evaluar previamente:

propiedad intelectual;
licenciamiento;
código que se desea revelar;
documentación que se desea publicar;
dependencias;
secretos;
copias/forks existentes.
113. Nueva visión comercial

La propuesta de valor futura se basa en:

SaaS
+
Multi-tenant
+
Multi-centro
+
UX moderna
+
Mercado argentino
+
Automatización
+
WhatsApp
+
Receta electrónica
+
Inventario
+
Auditoría
+
HCE
+
IA
+
Facturación

Pero estas funcionalidades deben implementarse progresivamente.

No intentar construirlas todas al mismo tiempo.

114. Prioridad de producto

La prioridad sigue siendo:

1.
Base técnica sólida


2.
Modelo de dominio correcto


3.
Seguridad


4.
CRUDs y funcionalidades fundamentales


5.
Multi-tenant


6.
Integraciones


7.
Automatización


8.
IA


9.
Funcionalidades avanzadas


10.
Escalabilidad comercial

La prioridad exacta puede ajustarse mediante el roadmap.

115. Regla fundamental sobre nuevas tecnologías

No agregar:

React
Vue
Next.js
Redis
RabbitMQ
Kafka
Celery
MongoDB
Kubernetes
AWS
etc.

solamente porque puedan ser útiles en algún momento.

Cada tecnología futura deberá pasar por:

Problema
↓
Necesidad
↓
Alternativas
↓
Ventajas
↓
Desventajas
↓
Impacto
↓
Autorización
↓
Implementación

El stack actual permanece vigente.

116. Regla fundamental sobre funcionalidades futuras

Las funcionalidades futuras identificadas:

Scraping
IA
WhatsApp
Telemedicina
Receta electrónica
Facturación
Portal paciente
Auditoría
Camas
Quirófanos
Nomenclador

son:

ROADMAP

No son funcionalidades autorizadas para implementación inmediata.

Antes de implementarlas:

Analizar
↓
investigar
↓
explicar
↓
estimar impacto
↓
autorizar
↓
implementar
117. Arquitectura conceptual futura

La arquitectura objetivo continúa siendo una evolución de:

Frontend
    ↓
FastAPI
    ↓
Routes / API
    ↓
Services
    ↓
Repositories
    ↓
SQLAlchemy
    ↓
PostgreSQL

Con futuras integraciones:

FastAPI
   ├── WhatsApp
   ├── Receta electrónica
   ├── AFIP / servicios fiscales
   ├── Telemedicina
   ├── Fuentes de medicamentos
   ├── Nomencladores
   └── IA

Y:

PostgreSQL
   ↓
metadatos
   +
datos relacionales

mientras:

Object Storage
   ↓
documentos y archivos pesados

Esta arquitectura es una visión futura y no implica cambios inmediatos.

118. Principio de seguridad futura

Para una plataforma médica se deberá diseñar bajo el principio:

Seguridad desde el diseño

y no:

Seguridad al final

Aspectos futuros:

Password hashing
JWT / autenticación
RBAC
Tenant isolation
Auditoría
Logs
Cifrado
Gestión de secretos
Control de acceso
Backups
Recuperación
Trazabilidad

No implementar todo simultáneamente.

Se deben introducir progresivamente.

119. Regla sobre IA clínica

La IA debe plantearse inicialmente como:

Asistente

No como:

Autoridad clínica

Toda generación automática de contenido médico debe poder:

ser revisada
ser corregida
ser aceptada/rechazada
quedar auditada

El médico debe conservar el control sobre la información clínica final.

120. Regla sobre normativa argentina

Toda integración regulada deberá verificarse con documentación oficial vigente en el momento de implementación.

Especialmente:

Receta electrónica
Firma digital
AFIP / ARCA
SISA
Datos personales
Obras sociales
Facturación
Interoperabilidad sanitaria

No asumir que una investigación realizada hoy será válida indefinidamente.

La normativa debe revisarse nuevamente cuando el módulo vaya a implementarse.

121. Estado final actualizado para continuidad
PROJECT
update_clinic()
delete_clinic()
✅


REGRESSION TESTS
✅


UTF-8
✅


SECURITY STRATEGY
En diseño progresivo


MULTI-TENANT
Visión estratégica
No implementado todavía


PATIENT
Próxima entidad a analizar


NEXT
Cerrar Bloque 6
↓
Commit
↓
Push
↓
Diseñar Patient
122. Punto exacto para retomar en una nueva conversación

Al abrir una nueva conversación:

Leer el HANDOFF original completo.
Leer desde la sección 62 de este documento agregado.
No repetir los bloques 1–5.
Reconocer que Clinic posee CRUD completo.
Reconocer que el repositorio es privado.
Reconocer que el Bloque 6 está técnicamente terminado pero pendiente de cierre documental/Git.
Finalizar el cierre del Bloque 6.
Después comenzar el diseño de Patient.

El siguiente objetivo NO es comenzar inmediatamente a copiar el CRUD de Clinic.

Primero:

Patient
↓
analizar dominio
↓
identificar datos
↓
identificar relaciones
↓
identificar tenant
↓
identificar seguridad
↓
evaluar UUID
↓
crear modelo

Después se construirá progresivamente su CRUD.

123. Recordatorio final de metodología

Mantener siempre:

Pequeño paso
     ↓
Explicación
     ↓
Ejemplo
     ↓
Intento propio
     ↓
Corrección
     ↓
Aplicación
     ↓
Prueba
     ↓
Verificación
     ↓
Documentación
     ↓
Git
     ↓
Siguiente paso

No avanzar más rápido sacrificando comprensión.

No introducir tecnologías sin autorización.

No introducir arquitectura innecesaria.

No copiar patrones sin entenderlos.

No modificar bloques históricos ya documentados salvo que exista un error real que requiera corrección.

Cada bloque debe dejar:

Proyecto mejor
+
Desarrollador con más conocimiento
124. Regla definitiva de continuidad

Este HANDOFF actualizado mantiene como prioridad absoluta:

CONTINUIDAD
+
APRENDIZAJE
+
DESARROLLO PROGRESIVO
+
PROPIEDAD DEL SOFTWARE
+
SEGURIDAD
+
EVOLUCIÓN CONTROLADA

La nueva información estratégica amplía la visión del producto.

NO reemplaza las decisiones técnicas ya tomadas.

Las nuevas ideas deberán integrarse progresivamente cuando exista una necesidad concreta y después de la correspondiente evaluación y autorización.

1. Estado del aprendizaje y metodología incorporada

Durante esta etapa se profundizó el aprendizaje práctico de la arquitectura del backend mediante la implementación completa de CRUD para Patient y Professional, utilizando Clinic como referencia.

Se mantuvo la metodología:

Explicación
    ↓
Implementación
    ↓
Prueba
    ↓
Revisión
    ↓
Corrección
    ↓
Reflexión arquitectónica
    ↓
Siguiente bloque

El objetivo no es solamente conseguir que el código funcione, sino comprender por qué está estructurado de esa manera y cuándo conviene modificarlo.

Se comenzó a incorporar explícitamente el estudio de:

Refactorización.
DRY.
YAGNI.
SRP.
Patrones de diseño.
Arquitectura de software.
Decisiones sobre abstracción.
Trade-offs entre reutilización y claridad.
Introducción futura del patrón Repository cuando realmente sea necesario.

Se acordó utilizar Refactoring.Guru como material paralelo para estudiar estos conceptos mientras se continúa desarrollando Medical CMS Platform.

2. CRUD de Patient completado

Se implementó el CRUD completo de Patient.

Model

Patient quedó definido con:

id
name
last_name
age
dni
email
phone
address
insurance

El modelo utiliza SQLAlchemy 2.0 con:

Mapped
mapped_column

y hereda de:

Base
Schemas

Se crearon:

PatientCreate
PatientUpdate
PatientResponse
PatientCreate

Contiene todos los campos necesarios para crear un paciente.

PatientUpdate

Utiliza campos opcionales:

Optional[...]

para permitir actualizaciones parciales.

Se utiliza:

patient_data.model_dump(exclude_unset=True)

para obtener únicamente los campos que realmente fueron enviados.

Posteriormente:

for field, value in data.items():
    setattr(patient, field, value)

permite aplicar dinámicamente los cambios al objeto SQLAlchemy.

PatientResponse

Contiene los datos devueltos por la API y utiliza:

model_config = {
    "from_attributes": True
}

para permitir que Pydantic construya la respuesta a partir del objeto SQLAlchemy.

3. Service de Patient

Se implementaron:

create_patient()
get_patients()
get_patient()
update_patient()
delete_patient()
Create

Flujo:

PatientCreate
    ↓
create_patient()
    ↓
Patient(...)
    ↓
db.add()
    ↓
db.commit()
    ↓
db.refresh()
    ↓
return patient

Se mantuvo manejo de errores mediante:

try:
    ...
except Exception:
    db.rollback()
    raise
Get all

Se utiliza:

statement = select(Patient)
result = db.execute(statement)
patients = result.scalars().all()

scalars().all() devuelve todos los objetos Patient.

Get one

Se utiliza:

statement = select(Patient).where(Patient.id == patient_id)
result = db.execute(statement)
patient = result.scalar_one_or_none()

scalar_one_or_none() devuelve:

el objeto si existe;
None si no existe.
Update

Se utiliza:

data = patient_data.model_dump(exclude_unset=True)

y posteriormente:

for field, value in data.items():
    setattr(patient, field, value)

Esto permitió implementar actualización parcial sin escribir manualmente:

if name:
    ...
if email:
    ...
if phone:
    ...

para cada campo.

Delete

Se implementó:

db.delete(patient)
db.commit()

y la función devuelve:

True

si el registro fue eliminado y:

False

si no existe.

4. Router de Patient completado

Se implementaron:

POST   /patients/
GET    /patients/
GET    /patients/{patient_id}
PUT    /patients/{patient_id}
DELETE /patients/{patient_id}

Los endpoints delegan la lógica al Service.

El Router se ocupa principalmente de:

recibir la petición HTTP;
validar mediante Pydantic;
obtener la sesión mediante Depends(get_db);
llamar al Service;
devolver respuestas;
manejar 404.

Se corrigieron durante el proceso errores iniciales como:

nombres incorrectos de funciones;
delete_patients vs delete_patient;
clinic_id utilizado accidentalmente en el delete de Patient;
nombres de endpoints que todavía decían clinic.
5. Conceptos revisados con Patient

Se profundizó en la diferencia entre:

Model

Representa la estructura persistente de la entidad en la base de datos.

Schema

Define qué datos entran y salen de la API según la operación.

Service

Contiene la lógica de trabajo con los datos y utiliza la sesión SQLAlchemy.

Router

Expone las operaciones mediante HTTP y delega el trabajo al Service.

Se reforzó especialmente la separación de responsabilidades:

Router
   ↓
Service
   ↓
SQLAlchemy
   ↓
PostgreSQL

No se quiere colocar toda la lógica directamente dentro del Router porque dificultaría:

mantenimiento;
pruebas;
reutilización;
refactorización;
separación de responsabilidades.
6. CRUD de Professional iniciado y completado

Después de terminar Patient se implementó Professional siguiendo el patrón aprendido.

Model Professional

Se creó:

class Professional(Base):
    __tablename__ = "professionals"

con:

id
name
last_name
gender
birth_date
phone
email
credential
credential_expiration
dni
specialty
address
medical_facility
working_insurance

Las fechas se corrigieron para utilizar:

from datetime import date
from sqlalchemy import Date

y:

birth_date: Mapped[date] = mapped_column(Date, nullable=False)
credential_expiration: Mapped[date] = mapped_column(Date, nullable=False)

Esto permite trabajar con fechas reales en PostgreSQL en lugar de tratarlas como strings.

7. Professional — decisiones sobre Update

Se discutió que determinados datos de un profesional no deberían modificarse libremente.

En particular:

birth_date

se consideró un dato que no debería formar parte de una actualización normal.

Respecto de:

dni

se estableció como criterio de negocio que su modificación solamente debería producirse bajo una condición específica: cuando el profesional cambia su situación de nacionalidad y se naturaliza como ciudadano del país donde ejerce.

Esto deberá reflejarse posteriormente en la lógica de negocio correspondiente, en lugar de tratar el DNI como un campo comúnmente editable.

Importante: esta regla todavía no está implementada como una lógica específica de negocio; fue definida como criterio funcional.

8. Professional Schemas

Se crearon:

ProfessionalCreate
ProfessionalUpdate
ProfessionalResponse

ProfessionalResponse utiliza:

model_config = {
    "from_attributes": True
}

Los campos de fecha utilizan:

date

tanto en entrada como en salida.

9. Professional Service

Se implementaron:

create_professional()
get_professionals()
get_professional()
update_professional()
delete_professional()

Se siguió el mismo patrón aprendido con Patient.

Para Update:

data = professional_data.model_dump(exclude_unset=True)


for field, value in data.items():
    setattr(professional, field, value)

Para Get individual se identificó y corrigió un error:

Se había escrito:

result.scalar().all()

cuando lo correcto era:

result.scalar_one_or_none()

porque se está buscando un único profesional por ID.

10. Professional Router

Se implementaron:

POST   /professionals/
GET    /professionals/
GET    /professionals/{professional_id}
PUT    /professionals/{professional_id}
DELETE /professionals/{professional_id}

Se probaron correctamente:

creación;
listado;
búsqueda por ID;
actualización;
eliminación.
11. Verificación directa de PostgreSQL

Durante la implementación apareció inicialmente:

psycopg.errors.UndefinedTable:
relation "professionals" does not exist

Se determinó que la tabla professionals todavía no había sido creada.

Después de registrar correctamente el modelo y ejecutar la inicialización de metadata, la tabla fue creada.

Se verificó directamente PostgreSQL mediante:

python -c "from sqlalchemy import text; from app.database import engine; print(engine.connect().execute(text('SELECT * FROM professionals')).fetchall())"

El resultado confirmó que el registro estaba realmente persistido:

[(1, ...)]

También se comprobó mediante FastAPI:

GET /professionals/
GET /professionals/1

y se obtuvo correctamente el profesional.

Esto confirmó el flujo completo:

POST
 ↓
Service
 ↓
SQLAlchemy
 ↓
PostgreSQL
 ↓
GET
 ↓
Response Schema
12. Renombrado de archivos para mejorar claridad

Se decidió comenzar a diferenciar los nombres de archivos porque tener:

professional.py
professional.py
professional.py

en distintas carpetas podía dificultar la identificación del módulo.

La intención es utilizar nombres más explícitos, por ejemplo:

professional_model.py
professional_schema.py
professional_service.py
professional_routes.py

La motivación es mejorar la legibilidad y facilitar la navegación del proyecto.

13. Problema generado por el renombrado

Al renombrar archivos aparecieron errores de imports.

Primer error:

ModuleNotFoundError:
No module named 'app.models.professional'

Se encontró que:

app/models/__init__.py

todavía tenía:

from app.models.professional import Professional

aunque el archivo había sido renombrado.

Se actualizó el import al nuevo nombre.

Posteriormente apareció:

ModuleNotFoundError:
No module named 'backend'

porque main.py había quedado con imports del tipo:

from backend.app.routes...

cuando Uvicorn se ejecuta desde:

medical-cms-platform/backend>

utilizando:

uvicorn app.main:app --reload

Por lo tanto los imports internos deben utilizar:

from app.routes...

y no:

from backend.app.routes...

Este incidente sirvió como aprendizaje práctico sobre:

imports de Python;
paquetes;
directorio de trabajo;
dependencias entre módulos;
consecuencias de renombrar archivos.
14. Refactorización — nuevo enfoque arquitectónico

Después de completar los CRUD de:

Clinic
Patient
Professional

se comenzó una revisión de duplicación de código.

Se observó que muchas funciones tienen prácticamente la misma estructura.

Ejemplo:

get_clinic()
get_patient()
get_professional()

Todas realizan conceptualmente:

select(ENTITY)
    ↓
where(ENTITY.id == ID)
    ↓
db.execute()
    ↓
scalar_one_or_none()

Se planteó la posibilidad de crear una función genérica como:

get_by_id(db, model, object_id)

pero no se decidió implementarla todavía.

15. Decisión arquitectónica sobre reutilización

Se estableció una regla importante para el proyecto:

No se debe refactorizar simplemente porque existe código repetido.

Antes de abstraer se debe analizar:

¿La lógica realmente es la misma?
¿Existe una verdadera abstracción?
¿La reutilización mejora el diseño?
¿Se mantiene la claridad?
¿La abstracción introduce complejidad innecesaria?
¿Existe suficiente evidencia de que necesitamos esa abstracción?

Se prioriza:

Claridad
+
Mantenibilidad
+
Responsabilidades claras

antes que reducir artificialmente la cantidad de líneas de código.

16. DRY

Se introdujo el principio:

DRY — Don't Repeat Yourself

Pero se estableció que DRY no significa simplemente eliminar cualquier código repetido.

La idea relevante es evitar duplicar el mismo conocimiento o regla de negocio cuando debería existir una única fuente de verdad.

Por lo tanto:

Código parecido

no implica automáticamente:

→ Crear abstracción
17. YAGNI

Se introdujo:

YAGNI — You Aren't Gonna Need It

Aplicación al proyecto:

No crear abstracciones, capas o patrones solamente porque:

"quizás los necesitemos en el futuro."

Esto se relaciona directamente con la decisión anterior de no introducir Repository todavía.

18. Repository Pattern — decisión actual

Se discutió si sacar las consultas SQLAlchemy de los Services y colocarlas en una capa:

Service
   ↓
Repository
   ↓
SQLAlchemy

La decisión actual es:

No introducir Repository todavía.

Motivo:

Con el tamaño actual del proyecto, agregar una capa adicional podría aumentar la complejidad sin aportar suficiente beneficio.

La intención es reconsiderar Repository cuando:

aumente considerablemente el número de modelos;
las consultas se vuelvan más complejas;
exista una necesidad real de reutilización;
el Service empiece a acumular demasiada lógica de persistencia;
la separación aporte una mejora arquitectónica real.
19. SRP — siguiente concepto

Se identificó como siguiente principio a estudiar:

SRP — Single Responsibility Principle

Se aplicará directamente a:

Model
Schema
Service
Router

La intención es comprender que la arquitectura actual ya representa una forma práctica de separación de responsabilidades:

Model
→ persistencia / estructura de datos


Schema
→ entrada y salida de datos de API


Service
→ lógica de aplicación y operaciones


Router
→ HTTP / endpoints
20. Refactoring.Guru como material paralelo

El usuario solicitó incorporar contenidos de:

Refactoring.Guru en español

como material de estudio paralelo al desarrollo.

La intención no es estudiar patrones de manera teórica y aislada, sino:

Problema real del proyecto
        ↓
Identificar repetición / smell / diseño
        ↓
Estudiar concepto
        ↓
Evaluar alternativas
        ↓
Refactorizar solamente si tiene sentido
        ↓
Probar que el comportamiento se mantiene

Se busca aprender arquitectura de software a medida que se construye el sistema.

21. Estado actual del proyecto al finalizar esta conversación
CRUD
Clinic
    ✅ CRUD


Patient
    ✅ CRUD


Professional
    ✅ CRUD
Professional
Model             ✅
Schemas           ✅
Service           ✅
Routes            ✅
Tabla PostgreSQL  ✅
POST              ✅
GET ALL           ✅
GET BY ID         ✅
PUT               ✅
DELETE            ✅
Arquitectura
Frontend
   ↓
FastAPI Router
   ↓
Service
   ↓
SQLAlchemy
   ↓
PostgreSQL

Actualmente Repository no está incorporado.

22. Próximo bloque recomendado

El siguiente bloque de aprendizaje debe continuar con:

Principios de diseño
DRY
↓
YAGNI
↓
SRP

y después realizar una evaluación de:

Clinic
Patient
Professional

para identificar:

duplicación real;
responsabilidades;
posibles code smells;
abstracciones candidatas;
abstracciones que todavía NO conviene crear.

Luego se podrá realizar el primer refactor controlado del proyecto, verificando que el comportamiento no cambie.

Punto de continuidad para el nuevo chat

El nuevo chat debe asumir que no estamos comenzando el CRUD desde cero.

El estado conceptual es:

Clinic CRUD       → terminado
Patient CRUD      → terminado
Professional CRUD → terminado


             ↓


Ahora estamos entrando en:


Arquitectura
Refactorización
DRY
YAGNI
SRP
Patrones de diseño

La prioridad continúa siendo aprender mientras construimos Medical CMS Platform, evitando sobrearquitectura y sin incorporar nuevas tecnologías o patrones sin justificar previamente su necesidad.

## Actualización de continuidad — Patient CRUD + separación Service/Repository

**Fecha:** 2026-08-27

### Patient Model

Se completó la evolución del modelo `Patient`:

* Se eliminó el campo `age`, ya que representa un dato estático y puede quedar desactualizado.
* Se mantiene `birth_date` como fuente de información para determinar dinámicamente la edad del paciente.
* `birth_date` pasó de `String` a `date` en Python/SQLAlchemy.
* La columna `birth_date` fue convertida de `VARCHAR` a `DATE` en PostgreSQL.
* Se mantiene `birth_date` como campo opcional (`nullable=True`).
* Se mantiene la relación `Patient → Clinic` mediante `clinic_id` y `Patient.clinic`.

### Pydantic Schemas

Se actualizaron los schemas de Patient:

* `PatientCreate` utiliza `birth_date: Optional[date]`.
* `PatientUpdate` utiliza `birth_date: Optional[date]`.
* `PatientResponse` utiliza `birth_date: Optional[date]`.
* Se eliminó `age` de los schemas.
* `PatientResponse` incorpora `clinic: ClinicResponse`.
* `ClinicResponse` contiene `id` y `name`.
* Se mantiene `model_config = {"from_attributes": True}` para permitir la conversión desde objetos SQLAlchemy.

La respuesta de Patient ahora incluye la información estructurada de la clínica:

```json
"clinic": {
    "id": 2,
    "name": "Clínica del Oeste"
}
```

### Alembic

Se creó y aplicó la migración:

* Revision: `69a19fdf25d3`
* Previous revision: `4806aec454fe`
* Descripción: `remove age and convert birth date to date`

Cambios ejecutados:

* Eliminación de la columna `age` de `patients`.
* Conversión de `birth_date` de `String` a `DATE`.
* Conversión realizada mediante `postgresql_using="birth_date::date"`.

La migración quedó aplicada correctamente y la estructura de PostgreSQL fue verificada:

```text
birth_date | date | YES
```

### Patient Repository

Se completó `PatientRepository` con las operaciones de persistencia y consulta:

* `get_by_id()`
* `get_patients()`
* `create()`
* `update()`
* `delete()`

Las consultas de pacientes utilizan:

```python
joinedload(Patient.clinic)
```

para cargar la clínica asociada junto con el paciente.

`get_by_id()` continúa utilizando:

```python
scalar_one_or_none()
```

para obtener un único paciente o `None`.

### Separación Service / Repository

Se realizó una separación explícita de responsabilidades.

El `PatientService` mantiene la lógica de aplicación y delega las operaciones de persistencia al `PatientRepository`.

El Repository concentra las operaciones de interacción con SQLAlchemy/Session:

* `db.add()`
* `db.delete()`
* `db.commit()`
* `db.refresh()`
* `db.rollback()`

El Service ya no ejecuta directamente estas operaciones de persistencia.

#### CREATE

El Service construye el objeto `Patient` y delega la persistencia:

```python
patient = patient_repository.create(
    db=db,
    patient=patient
)
```

#### UPDATE

El Service obtiene el paciente, aplica los campos recibidos mediante `model_dump(exclude_unset=True)` y `setattr()`, y luego delega la persistencia:

```python
patient = patient_repository.update(
    db=db,
    patient=patient
)
```

El Repository realiza `commit()`, `refresh()` y `rollback()` cuando corresponde.

No se utiliza `db.add()` durante UPDATE porque el objeto `Patient` ya está asociado a la Session y SQLAlchemy realiza el seguimiento de sus modificaciones.

#### DELETE

El Service obtiene el paciente y verifica su existencia. Si existe, delega la eliminación:

```python
return patient_repository.delete(
    db=db,
    patient=patient
)
```

El Repository ejecuta:

```python
db.delete(patient)
db.commit()
```

con manejo de `rollback()` ante excepciones.

### Validaciones realizadas

Se realizaron pruebas funcionales contra PostgreSQL:

* Creación de un paciente mediante `POST /patients`.
* Consulta individual mediante `GET /patients/{id}`.
* Consulta de múltiples pacientes mediante `GET /patients`.
* Verificación de la relación `Patient → Clinic`.
* Verificación de `joinedload(Patient.clinic)`.
* Actualización de pacientes.
* Eliminación de pacientes mediante `DELETE /patients/{id}`.
* Confirmación posterior de eliminación mediante `GET /patients/{id}`, obteniendo `404`.

Paciente de prueba utilizado para validar DELETE:

```text
id: 8
name: Paciente
last_name: Repository
```

La eliminación devolvió `204` y la consulta posterior devolvió:

```json
{
    "detail": "No se encontró ningún paciente"
}
```

confirmando que el registro fue eliminado correctamente.

### Estado actual

El módulo `Patient` tiene actualmente:

* CRUD funcional.
* Service y Repository separados.
* Persistencia centralizada en Repository.
* Relación con Clinic funcional.
* Carga de Clinic mediante `joinedload`.
* Respuesta anidada con `ClinicResponse`.
* `birth_date` almacenado como `DATE`.
* Campo `age` eliminado.
* Migración Alembic aplicada.
* CRUD probado contra PostgreSQL.

### Principio arquitectónico consolidado

Se establece como criterio para el desarrollo posterior:

> **El Service procesa la lógica de la operación y el Repository se encarga de la interacción con la base de datos y la persistencia.**

9. Modelo Clinic

El modelo Clinic está implementado.

Representa:

clinics

con:

id
name

El CRUD de Clinic está implementado.

Actualmente existen:

creación;
listado;
búsqueda individual;
actualización;
eliminación.

También se implementaron schemas:

ClinicCreate
ClinicResponse
ClinicUpdate

El primer endpoint real fue:

POST /clinics/

y se verificó mediante Swagger con persistencia real en PostgreSQL. El flujo HTTP → FastAPI → Service → SQLAlchemy → PostgreSQL → Response fue probado satisfactoriamente.

10. Modelo Patient

El modelo Patient fue creado y posteriormente ampliado para soportar las relaciones con clínicas.

Actualmente incluye conceptualmente:

Patient
├── id
├── name
├── last_name
├── birth_date
├── dni
├── email
├── phone
├── address
├── insurance
└── relaciones con Clinic

La relación inicial mediante clinic_id fue posteriormente complementada con una relación muchos-a-muchos utilizando tabla intermedia.

11. CRUD de Patient

Se implementó el CRUD de pacientes.

Existen:

POST /patients/
GET /patients/
GET /patients/{patient_id}
PUT /patients/{patient_id}
DELETE /patients/{patient_id}

El listado permite filtrar por clínica:

GET /patients/?clinic_id=...

Se utilizó:

select()

y carga anticipada de relaciones mediante:

selectinload()

También se estudió previamente la diferencia entre:

lazy loading
selectinload()
joinedload()

y el problema N+1.

12. Schemas de Patient

Actualmente tenemos:

PatientCreate
PatientUpdate
PatientResponse
ClinicResponse
PatientClinicResponse

PatientResponse utiliza:

model_config = {
    "from_attributes": True
}

y expone las clínicas relacionadas:

clinics: list["ClinicResponse"]

Se corrigió anteriormente un problema donde la respuesta esperaba campos que no coincidían con el objeto ORM.

La respuesta actual de pacientes incluye las clínicas asociadas.

Ejemplo conceptual:

{
  "id": 3,
  "name": "Lisseth Coromoto",
  "last_name": "Pulido Blanco",
  "clinics": [
    {
      "id": 2,
      "name": "Clínica del Oeste"
    }
  ]
}
13. Migración de Patient

Se creó una migración que agregó:

patients.clinic_id

con:

ForeignKey → clinics.id

Para los pacientes existentes se realizó la estrategia necesaria para completar los datos antes de convertir la columna en NOT NULL.

Esto permitió sincronizar correctamente:

Modelo SQLAlchemy
        ↕
Alembic
        ↕
PostgreSQL
14. Relaciones Clinic ↔ Patient

Se implementaron relaciones ORM.

Conceptualmente:

Clinic
   │
   └── patients
          ↓
       Patient
          │
          └── clinic

También se trabajó con:

back_populates

para establecer navegación bidireccional.

Se solucionó un problema de importación circular utilizando TYPE_CHECKING.

15. Nueva necesidad: paciente asociado a múltiples clínicas

Durante el desarrollo se detectó que el modelo debía soportar una relación más flexible:

Patient ↔ Clinic

de tipo:

muchos a muchos

Por eso se creó una tabla intermedia:

patient_clinics
16. Modelo PatientClinic

Se creó:

app/models/patient_clinics_model.py

con la clase:

PatientClinic

La clase representa la tabla:

patient_clinics

y contiene:

patient_id
clinic_id

La idea mental que se consolidó durante el aprendizaje fue:

PatientClinic
      ↓
representación ORM
      ↓
patient_clinics
      ↓
tabla real en PostgreSQL

Y cada registro representa una asociación:

patient_id | clinic_id
-----------+----------
    3      |     1
17. Concepto importante comprendido

Se trabajó específicamente la comprensión de:

PatientClinic.patient_id
PatientClinic.clinic_id

Estos atributos no consultan un Repository.

Son atributos del modelo SQLAlchemy.

Cuando construimos:

PatientClinic.patient_id == patient_id

estamos construyendo una condición para SQLAlchemy.

SQLAlchemy posteriormente la traduce a SQL para PostgreSQL.

Conceptualmente:

Python
PatientClinic.patient_id == 3
        ↓
SQLAlchemy
        ↓
SQL
        ↓
PostgreSQL
18. PatientClinicRepository

Se creó:

app/repositories/patient_clinics_repository.py

con:

class PatientClinicRepository:

Métodos implementados:

create()
get_by_patient_and_clinic()

La consulta fundamental es:

statement = select(PatientClinic).where(
    and_(
        PatientClinic.patient_id == patient_id,
        PatientClinic.clinic_id == clinic_id
    )
)

Después:

result = db.execute(statement)
patient = result.scalar_one_or_none()

Y:

registro encontrado
    ↓
PatientClinic

sin registro
    ↓
None

Este concepto fue explicado y comprobado paso a paso.

19. PatientClinicService

Se creó:

app/services/patient_clinic_service.py

El Service actualmente realiza las validaciones de negocio principales.

Flujo:

patient_id
    ↓
¿Existe paciente?
    ↓
NO → PatientNotFoundError
    ↓
SÍ
    ↓
¿Existe asociación?
    ↓
SÍ → PatientAlreadyAssociatedError
    ↓
NO
    ↓
¿Existe clínica?
    ↓
NO → ClinicNotFoundError
    ↓
SÍ
    ↓
Crear PatientClinic

La creación finalmente delega en:

patient_clinics_repository.create()
20. Excepciones

En:

app/core/exceptions.py

se agregaron:

class ClinicNotFoundError(Exception):
    pass


class ProfessionalNotFoundError(Exception):
    pass


class ProfessionalAlreadyAssociatedError(Exception):
    pass


class PatientAlreadyAssociatedError(Exception):
    pass

Y también se incorporó:

PatientNotFoundError

para distinguir correctamente el caso de paciente inexistente.

21. Endpoint de asociación

Se creó:

POST /patients/{patient_id}/clinics/{clinic_id}

En:

patient_routes.py

La Route utiliza:

from app.services.patient_clinic_service import create as create_patient_clinic

y:

@router.post(
    "/{patient_id}/clinics/{clinic_id}",
    response_model=PatientClinicResponse
)

La Route captura:

PatientNotFoundError
ClinicNotFoundError
PatientAlreadyAssociatedError

y los transforma en:

404
404
409

respectivamente.

22. PatientClinicResponse

Se creó:

class PatientClinicResponse(BaseModel):
    patient_id: int
    clinic_id: int

    model_config = {
        "from_attributes": True
    }

Se decidió correctamente no introducirlo dentro de PatientResponse.

La separación conceptual es:

PatientResponse
    ↓
respuesta de un paciente
    ↓
incluye sus clinics


PatientClinicResponse
    ↓
respuesta de una asociación
    ↓
patient_id + clinic_id
23. Pruebas realizadas en Swagger

Se probaron las tres situaciones fundamentales.

Paciente inexistente

Ejemplo:

POST /patients/20/clinics/50

Resultado:

404

con:

{
  "detail": "El paciente que busca no se encuentra registrado"
}
Asociación existente

Ejemplo:

POST /patients/2/clinics/1

Resultado:

409

con:

{
  "detail": "El paciente ya se encuentra asociado a la clínica solicitada"
}
Asociación nueva

Ejemplo:

POST /patients/3/clinics/1

Resultado:

200

con:

{
  "patient_id": 3,
  "clinic_id": 1
}

Posteriormente se verificó directamente PostgreSQL.

24. Verificación real en PostgreSQL

Antes de la última prueba teníamos:

(2, 1)
(2, 2)
(3, 2)
(4, 2)
(7, 2)
(9, 3)

Después de crear:

POST /patients/3/clinics/1

PostgreSQL devolvió:

(2, 1)
(2, 2)
(3, 1)
(3, 2)
(4, 2)
(7, 2)
(9, 3)

Después también se creó:

POST /patients/4/clinics/1

y el registro quedó:

(4, 1)

Por lo tanto actualmente la tabla contiene:

patient_id | clinic_id
-----------+----------
2          | 1
2          | 2
3          | 1
3          | 2
4          | 1
4          | 2
7          | 2
9          | 3

Esto confirma que la persistencia funciona realmente en PostgreSQL.

25. Problemas encontrados y solucionados
Error patient_clinics no definido

SQLAlchemy mostró:

NameError: name 'patient_clinics' is not defined

La causa fue una referencia incorrecta a una tabla/modelo de asociación.

Se solucionó registrando/importando correctamente el modelo.

Error de nombre de archivo

Se detectó:

patient_clinic_model

cuando el archivo real era:

patient_clinics_model.py

Se corrigió el nombre.

Error conceptual con selectinload

Se intentaron expresiones incorrectas como:

selectinload(Patient.clinics.any(...))

Se comprendió que:

selectinload(Patient.clinics)

sirve para cargar la relación, mientras que:

Patient.clinics.any(...)

se utiliza como condición de filtrado.

La consulta final de pacientes quedó conceptualmente separada:

select(Patient).options(
    selectinload(Patient.clinics)
)

y cuando corresponde:

.where(
    Patient.clinics.any(Clinic.id == clinic_id)
)
26. Estado actual del bloque Patient ↔ Clinic
Modelo PatientClinic              ✅
Tabla patient_clinics             ✅
Repository                        ✅
Service                           ✅
Patient validation                ✅
Clinic validation                 ✅
Duplicate validation              ✅
Exceptions                        ✅
Endpoint                          ✅
Response schema                   ✅
Swagger                            ✅
404                               ✅
409                               ✅
200                               ✅
Persistencia PostgreSQL           ✅
Estado:

COMPLETADO

No quedan tareas funcionales pendientes dentro de este bloque.

27. Estado general de desarrollo
Medical CMS Platform

Infraestructura
├── Docker                         ✅
├── Docker Compose                 ✅
└── PostgreSQL 17                  ✅

Base
├── Engine                         ✅
├── Base                            ✅
├── SessionLocal                    ✅
└── get_db()                        ✅

ORM
├── SQLAlchemy 2.0                 ✅
├── Clinic                          ✅
├── Patient                         ✅
├── Professional                    ✅
└── PatientClinic                   ✅

Migraciones
└── Alembic                         ✅

Clinic
├── Model                           ✅
├── CRUD                            ✅
├── Schemas                         ✅
├── Repository                      ✅
├── Service                         ✅
└── Routes                          ✅

Patient
├── Model                           ✅
├── CRUD                            ✅
├── Schemas                         ✅
├── Repository                      ✅
├── Service                         ✅
└── Routes                          ✅

Patient ↔ Clinic
├── Tabla intermedia                ✅
├── Repository                      ✅
├── Service                         ✅
├── Endpoint                        ✅
├── Validaciones                    ✅
└── Pruebas                         ✅

Professional
├── Model                           ✅
├── CRUD                            ✅
├── Asociación con Clinic           ✅
└── Manejo de errores               ✅

Authentication
└── Pendiente                       ⏳

Users
└── Pendiente                       ⏳

JWT
└── Pendiente                       ⏳

Permissions
└── Pendiente                       ⏳

Automated tests
└── Pendiente                       ⏳

Frontend funcional
└── Pendiente                       ⏳
28. Próximo punto de continuación

No debemos continuar modificando PatientClinic por ahora.

El bloque quedó funcionalmente cerrado.

El próximo trabajo debe partir del estado actual del proyecto y decidir el siguiente bloque según el roadmap existente, sin asumir que debemos volver a hacer CRUD de Patient o Clinic que ya están implementados.

29. Metodología de aprendizaje

Se mantiene como regla:

Necesidad del sistema
        ↓
¿Qué concepto necesitamos?
        ↓
Explicación sencilla
        ↓
Sintaxis mínima
        ↓
Aplicación inmediata
        ↓
Prueba
        ↓
Corrección de errores
        ↓
Verificación real
        ↓
Cierre del bloque
        ↓
HANDOFF
        ↓
Siguiente bloque

No buscamos memorizar toda la sintaxis.

La meta es reconocer:

¿Qué quiero hacer?
        ↓
¿En qué capa corresponde?
        ↓
¿Qué herramienta necesito?
        ↓
¿Por qué funciona así?
30. Principio de trabajo para las próximas conversaciones

Cuando se abra una nueva conversación dentro del proyecto:

tomar este HANDOFF como estado de continuidad;
no repetir bloques ya terminados;
no asumir que estamos en el estado de un HANDOFF anterior;
verificar el estado real del código cuando sea necesario;
continuar desde Patient ↔ Clinic ya completado;
mantener Python + FastAPI + SQLAlchemy 2.0 + Psycopg 3 + PostgreSQL 17 + Docker;
explicar solamente lo necesario para el siguiente avance;
probar cada bloque antes de cerrarlo;
actualizar nuevamente el HANDOFF al terminar bloques importantes.
Estado de cierre actual
┌──────────────────────────────────────────┐
│       MEDICAL CMS PLATFORM               │
├──────────────────────────────────────────┤
│ Stack                 ✅                 │
│ PostgreSQL            ✅                 │
│ SQLAlchemy            ✅                 │
│ Alembic               ✅                 │
│ Clinic CRUD           ✅                 │
│ Patient CRUD          ✅                 │
│ Professional CRUD     ✅                 │
│ Patient ↔ Clinic      ✅ COMPLETADO      │
│ Authentication        ⏳                 │
│ Users                 ⏳                 │
│ JWT                   ⏳                 │
│ Permissions           ⏳                 │
│ Tests                 ⏳                 │
│ Frontend              ⏳                 │
└──────────────────────────────────────────┘

Punto exacto para continuar:
después del cierre del bloque Patient ↔ Clinic, sin tareas funcionales pendientes dentro de ese bloque.

## Appointment

**Estado: COMPLETADO**

Se completó el módulo de Appointment con modelo, schemas, repository, service, routes y excepciones de negocio.

### Modelo

Se implementó `Appointment` con:

* `reservation_code` único.
* Fecha y hora del turno.
* Duración de la consulta.
* Modalidad y estado.
* Motivo de consulta.
* Motivo de cancelación nullable.
* Importe abonado.
* Estado de pago.
* FK a `Clinic`.
* FK a `Patient`.
* FK a `Professional`.
* FK a `Specialty`.
* FK a `ScheduleAvailability`.

Relaciones ORM implementadas con `back_populates`.

### ScheduleAvailability

La creación y reprogramación del turno determinan automáticamente la disponibilidad correspondiente.

El cliente no envía `schedule_availability_id`.

La disponibilidad se determina mediante:

* profesional;
* clínica;
* especialidad;
* día de la semana;
* rango de vigencia;
* horario;
* estado activo.

La duración del turno se obtiene de `ScheduleAvailability`.

### Reglas de negocio implementadas

* Verificación de existencia de paciente.
* Verificación de existencia de profesional.
* Verificación de existencia de clínica.
* Verificación de existencia de especialidad.
* Validación de relación profesional-clínica.
* Validación de relación profesional-especialidad.
* Validación de relación clínica-especialidad.
* Validación de disponibilidad.
* Validación de duración dentro del horario disponible.
* Detección de solapamiento de turnos.
* Los turnos cancelados no bloquean horarios.
* Un turno no genera conflicto consigo mismo durante una actualización.
* Al cambiar fecha u hora se obtiene nuevamente la disponibilidad.
* Al cambiar fecha u hora se actualizan `schedule_availability_id` y `consulting_duration`.
* Un turno cancelado no puede ser modificado.

### API

Se implementaron:

```text
POST   /appointments/
GET    /appointments/
GET    /appointments/{appointment_id}
PUT    /appointments/{appointment_id}
PATCH  /appointments/{appointment_id}
DELETE /appointments/{appointment_id}
```

Se implementó manejo de errores HTTP para:

```text
404 → recurso inexistente
400 → disponibilidad inválida
409 → conflicto de horario / turno cancelado
```

### Repository

El repository contiene:

* búsqueda por ID;
* listado;
* creación;
* actualización;
* eliminación;
* búsqueda de turnos de un profesional por fecha.

Se utiliza `selectinload()` para cargar las relaciones necesarias.

La consulta utilizada para detectar conflictos excluye turnos cancelados.

### Pruebas realizadas

Se verificaron:

* creación de turnos;
* búsqueda automática de disponibilidad;
* asignación automática de `schedule_availability_id`;
* asignación de duración desde la disponibilidad;
* actualización de campos individuales;
* reprogramación a otra disponibilidad;
* actualización del `schedule_availability_id`;
* validación de horario fuera de disponibilidad;
* detección de conflictos;
* exclusión de turnos cancelados en la detección de conflictos;
* protección contra modificación de turnos cancelados;
* respuesta 404 para turnos inexistentes;
* eliminación mediante DELETE;
* verificación de eliminación directamente en PostgreSQL.

### Estado actual

Appointment queda **funcionalmente completado para esta etapa del proyecto**.

La implementación de historial/auditoría de cambios queda como una evolución futura. Modificar el registro actual no constituye por sí mismo un historial de versiones.

También queda pendiente para una etapa posterior definir reglas más avanzadas relacionadas con estados, cancelaciones, eliminación física y auditoría.

### Próximo paso

Realizar commit y push del bloque Appointment a `develop` y continuar con el siguiente módulo del proyecto.


---

# ANEXO DE CONTINUIDAD — ACTUALIZACIÓN INTEGRAL AL 2026-11-29

> **Importante: este anexo complementa el HANDOFF histórico; no lo reemplaza.**
>
> Todo el contenido anterior a este encabezado se conserva íntegro como registro histórico del proyecto. Las secciones siguientes agregan avances y decisiones posteriores, y señalan expresamente cuándo un dato procede de una conversación, de un documento estratégico, de una ejecución reportada o de una auditoría estática. Si una sección histórica y este anexo parecen diferir, no se debe borrar ninguna de las dos: hay que revisar la fecha y el contexto de cada decisión antes de modificar código o documentación.

## A. Cómo leer y mantener este HANDOFF

Este documento tiene dos capas:

1. **Historial original:** las 7.332 líneas anteriores a este anexo. Se preservan para mantener el recorrido completo, decisiones técnicas, errores resueltos, explicaciones y aprendizaje.
2. **Actualización acumulativa:** este anexo. Resume el estado más reciente conocido y agrega decisiones posteriores sin eliminar el detalle histórico.

A partir de esta versión, las actualizaciones futuras deben agregarse como nuevos anexos fechados o como cambios puntuales acordados, sin eliminar el historial. Cuando un dato antiguo quede superado, se debe indicar qué decisión posterior lo reemplaza y desde cuándo, no borrar silenciosamente el registro anterior.

### Fuentes consideradas para esta actualización

- HANDOFF histórico aportado nuevamente por el usuario (versión con actualización indicada como 2026-08-13 y 7.332 líneas).
- Conversación histórica del proyecto exportada a PDF.
- Historial de desarrollo exportado a PDF.
- Plan Estratégico de Producto: Medical CMS Platform.
- Información de las conversaciones recientes sobre `UserCredential`, Argon2id, migraciones, pruebas, Git y decisiones de seguridad.

Los documentos exportados contienen contexto de distintas fechas. Las ideas de producto y propuestas estratégicas no deben interpretarse automáticamente como funcionalidades implementadas.

---

## B. Estado general más reciente conocido

**Fecha de corte documental:** 2026-11-29  
**Proyecto:** Medical CMS Platform  
**Rama de trabajo reportada:** `develop`  
**Último commit reportado:** `916b5`  
**Mensaje:** `feat(auth): Agregadas las credenciales de usuario con Argon2id`

El usuario confirmó que el commit `916b5` fue subido a GitHub. Al retomar, verificar el estado real del repositorio con `git status` y `git log`; no asumir que el árbol de trabajo está limpio ni que no existen cambios locales posteriores.

### Resumen de situación

- Se mantiene el backend con FastAPI, SQLAlchemy 2.0, Psycopg 3, Alembic y PostgreSQL 17.
- El historial documenta el desarrollo de Clinic, Patient, la asociación Patient–Clinic, Professional, especialidades/disponibilidad y Appointment.
- Se agregó `UserCredential` como entidad separada de `User`.
- El hash de contraseñas utiliza Argon2id.
- La migración `c23e62bd046b` se aplicó a la base estable `medical_cms` y se verificó en Alembic head, según la ejecución reportada.
- Se informó una ejecución de 3 pruebas específicas de credenciales aprobadas y una suite completa de 37 pruebas aprobadas.
- La autenticación completa aún no está terminada: Authentication Service, login, JWT, dependencia de usuario autenticado, autorización efectiva y aislamiento multi-clínica siguen pendientes.
- La arquitectura de roles y competencias está definida parcialmente a nivel de decisiones de producto, pero requiere traducirse a un modelo técnico validado antes de implementarse.
- La auditoría técnica del ZIP del 2026-10-29 es una línea base histórica; sus hallazgos deben revalidarse contra el repositorio actual.

---

## C. Visión de producto y modelo comercial SaaS modular

### C.1. Modelo de negocio acordado como dirección estratégica

El producto se plantea como un **SaaS médico modular**:

- Un Core base con las funciones esenciales para que un consultorio o clínica pequeña pueda operar.
- Módulos adicionales contratables individualmente, según las necesidades de cada organización.
- Una vitrina comercial web que presente los módulos disponibles o planificados.
- Desarrollo de módulos avanzados priorizado por demanda comercial validada, evitando construir anticipadamente funcionalidades costosas sin evidencia de interés.
- Posibilidad futura de incorporar al Core las funcionalidades que demuestren alta adopción y valor generalizado.

La idea de comercialización modular es una estrategia de producto y negocio. No implica que ya exista un marketplace, un instalador de módulos, un sistema de licencias o un mecanismo técnico de activación/desactivación.

### C.2. Core base propuesto

El Core debe concentrarse en:

1. Gestión de usuarios, roles y acceso multi-clínica.
2. Gestión de clínicas y centros.
3. Gestión básica de profesionales y especialidades.
4. Ficha demográfica del paciente.
5. Relación de pacientes con clínicas.
6. Agenda profesional y disponibilidad.
7. Creación, consulta, reprogramación y cancelación de turnos.
8. Registro clínico mínimo asociado a la consulta/turno, de acuerdo con el alcance legal y funcional que se defina.
9. Historial cronológico de turnos y consultas, sujeto a la implementación efectiva del registro clínico.
10. Seguridad, autorización, aislamiento de datos y auditoría como capacidades transversales, no como extras opcionales.

El documento estratégico describe `appointments.consulting_reason` como un registro clínico mínimo de texto libre asociado a la cita. Antes de tratarlo como historia clínica suficiente o cumplimiento normativo, debe revisarse el modelo real, la semántica del campo y los requisitos legales aplicables.

### C.3. Catálogo estratégico de 17 módulos de pago

El catálogo fue desarrollado como propuesta comercial. Los módulos son ideas de producto; no se consideran implementados por aparecer en este listado.

| N.º | Módulo | Alcance funcional propuesto |
|---:|---|---|
| 1 | Historia Clínica Electrónica Estructurada / HC Avanzada | Evoluciones configurables por especialidad, plantillas clínicas y estructura SOAP; incluye necesidades específicas como odontograma o curvas pediátricas, según alcance. |
| 2 | Portal del Paciente / Autogestión de Turnos | Portal con marca de la clínica, registro/autogestión, búsqueda de profesionales, consulta de disponibilidad y reserva de turnos. |
| 3 | Automatización de Notificaciones (WhatsApp y Email) | Confirmaciones, recordatorios previos, avisos de cambios y acciones de confirmación/cancelación para reducir ausentismo. |
| 4 | Caja, Facturación e Integración con Obras Sociales | Ingresos y egresos, cierres de caja, facturación y gestión de prestaciones/liquidaciones vinculadas a financiadores. |
| 5 | Telemedicina Integrada | Atención remota mediante videollamada segura y herramientas de consulta a distancia. |
| 6 | Plantillas de Consentimiento Informado y Firma Digital | Generación de documentos por práctica/tratamiento y firma desde dispositivos o mecanismos de firma aprobados. |
| 7 | Gestión de Internación y Camas | Ocupación de camas/salas, ingresos, altas y flujos de internación/enfermería. |
| 8 | Integración con Equipos de Diagnóstico por Imagen (DICOM/PACS) | Acceso y visualización de estudios de imágenes médicas desde el entorno clínico. |
| 9 | Inventario Avanzado de Insumos y Farmacia Clínica | Stock, alertas, compras y descuento de insumos utilizados en procedimientos. |
| 10 | Trazabilidad de Recetas e Integración con Farmacias | Receta electrónica, códigos verificables y trazabilidad de dispensación mediante integraciones habilitadas. |
| 11 | Business Intelligence (BI) y Tableros de Analítica Médica | Indicadores de operación, ausentismo, rentabilidad, espera y rendimiento de la clínica. |
| 12 | Campañas de Salud y Fidelización (CRM Médico) | Segmentación de pacientes y campañas preventivas o de seguimiento por canales autorizados. |
| 13 | Gestión de Proveedores y Cuentas por Pagar | Proveedores, facturas, órdenes de compra, vencimientos y compromisos de pago. |
| 14 | Liquidación Avanzada de Honorarios Médicos | Reglas de porcentajes y liquidación por profesional, prestación, financiador y costos administrativos. |
| 15 | Odontograma e Historial Dental Interactivo | Representación gráfica de piezas dentales y registro de hallazgos/tratamientos. |
| 16 | Estética, Ficha Corporal y Marcación de Fotos | Fotografías clínicas, comparativas y anotaciones sobre imágenes para centros de estética o cirugía plástica. |
| 17 | Integración con Motores de Pago y Débito Automático | Cobros recurrentes y pagos de planes o tratamientos mediante pasarelas habilitadas. |

**Nota sobre numeración y clasificación:** el PDF del plan estratégico organiza los módulos en una matriz de complejidad y no muestra en el texto extraído todos los módulos con la misma presentación. La conversación histórica desarrolla explícitamente los 17 nombres anteriores. Se conserva esa lista como catálogo de ideas, sin asumir que el orden implica prioridad de desarrollo.

### C.4. Estrategia de salida al mercado y roadmap comercial

La estrategia se organiza en cuatro fases:

**Fase 1 — Consolidación del Core y lanzamiento del MVP**
- Completar el backend base.
- Resolver autenticación JWT y autorización contextual.
- Validar el acceso multi-clínica.
- Consolidar agenda y turnos.
- Mantener un registro clínico mínimo dentro del alcance definido.
- Resultado buscado: producto base estable para consultorios y clínicas pequeñas.

**Fase 2 — Vitrina comercial / Marketplace web**
- Publicar la presentación de los 17 módulos en la web.
- Incorporar llamadas a la acción como “Solicitar demostración” o “Consultar activación”.
- Medir interés, solicitudes y oportunidades comerciales.
- Esta fase sirve para validar demanda antes de desarrollar todos los módulos.

**Fase 3 — Desarrollo bajo demanda financiada**
- Priorizar módulos solicitados formalmente por clientes.
- Evaluar alcance, costos, soporte, seguridad e integración.
- Considerar contratación/financiación previa del desarrollo para reducir el riesgo de construir funciones sin demanda.

**Fase 4 — Optimización del Core y modularización**
- Analizar adopción y demanda real.
- Evaluar qué funciones pasan a formar parte del Core.
- Mantener como módulos premium las funciones especializadas o de alta complejidad.

No se ha definido todavía pricing, paquetes comerciales definitivos, condiciones contractuales, SLA ni mecanismo técnico de instalación de add-ons.

---

## D. Decisiones de seguridad, identidad y roles agregadas al historial

### D.1. Separación de entidades

Se mantiene la separación conceptual:

- `User`: identidad de acceso a la plataforma.
- `UserCredential`: credenciales de autenticación.
- `Professional`: perfil/relación profesional y datos de ejercicio.
- `Patient`: perfil de paciente y datos clínicos/demográficos.

Una persona puede desempeñar más de un papel en el sistema, pero eso no justifica mezclar las entidades ni otorgar permisos implícitos.

### D.2. UserCredential y Argon2id: implementación reportada

**Modelo:**
`backend/app/models/user_credential_model.py`

La entidad `UserCredential` tiene relación uno-a-uno con `User`, con `user_id` como clave foránea única. Se documentaron los campos:

- `id`
- `password_hash`
- `password_changed_at`
- `created_at`
- `updated_at`
- `user_id`

**Hasher:**
`backend/app/security/password_hasher.py`

Operaciones reportadas:

- `hash_password(password)`
- `verify_password(password, hashed_password)`
- `password_needs_rehash(hashed_password)`

**Algoritmo:** Argon2id mediante `argon2-cffi==25.1.0`.

Las contraseñas no deben almacenarse en texto plano. No crear criptografía propia ni cambiar el algoritmo sin evaluación y autorización.

### D.3. Migración de credenciales

Archivo:

`backend/alembic/versions/c23e62bd046b_create_user_credentials.py`

- Revision: `c23e62bd046b`
- Down revision: `093b7c709426`
- Crea la tabla `user_credentials`.
- Su downgrade elimina la tabla nueva.

Se reportó que la migración se aplicó a `medical_cms` y que Alembic quedó en `c23e62bd046b (head)`. Al retomar, comprobar con `alembic current --verbose`; no volver a aplicar la migración como si siguiera pendiente.

### D.4. Pruebas y commit

Pruebas reportadas:

```text
python -m pytest tests/test_user_credentials.py -v
3 passed

python -m pytest -q
37 passed
```

Commit reportado:

```text
916b5
feat(auth): Agregadas las credenciales de usuario con Argon2id
```

Archivos reportados en el commit:

```text
backend/app/models/__init__.py
backend/app/models/user_model.py
backend/app/models/user_credential_model.py
backend/app/security/password_hasher.py
backend/alembic/versions/c23e62bd046b_create_user_credentials.py
backend/tests/conftest.py
backend/tests/test_user_credentials.py
backend/requirements.txt
```

El usuario confirmó posteriormente que el commit fue subido a GitHub.

Archivo local que se mantuvo fuera del commit:

```text
audit_medical_cms_corregido.ps1
```

No agregarlo ni eliminarlo automáticamente.

### D.5. Pendiente: autenticación completa

La existencia de `UserCredential` y del hasher no significa que la autenticación esté terminada.

Pendiente de diseñar e implementar:

- Authentication Service.
- Identificador de acceso y búsqueda de usuario.
- Validación de estado de cuenta.
- Verificación de contraseña.
- Endpoint de login.
- Emisión, validación y ciclo de vida de JWT.
- Dependencia de usuario autenticado para las rutas.
- Errores consistentes sin facilitar enumeración de usuarios.
- Autorización por rol y permiso.
- Contexto de organización/clínica.
- Renovación/revocación de sesiones o tokens, según diseño.
- Cambio y recuperación de contraseña.
- Auditoría de eventos de autenticación.

---

## E. Decisiones funcionales y de autorización multi-clínica

Estas decisiones provienen de conversaciones de diseño y deben conservarse como restricciones para el futuro modelo de autorización.

### E.1. Usuario y múltiples clínicas

- Un usuario puede tener relación con más de una clínica.
- La autorización debe evaluar la clínica/organización de contexto.
- La mera existencia de una asociación usuario-clínica no demuestra que una operación esté autorizada.
- Las operaciones de lectura y escritura deben aplicar el mismo rigor de aislamiento.
- Se debe evitar que un usuario acceda a información de otra clínica por manipulación de IDs o por consultas sin filtro contextual.

### E.2. UserRoleClinic y múltiples roles

- Se aprobó el concepto `UserRoleClinic` como asociación de roles de usuario dentro de una clínica.
- Se aceptó que un usuario pueda tener múltiples roles dentro de una misma clínica, siempre con compatibilidad controlada.
- Deben prevenirse combinaciones de roles incompatibles o conflictos de interés.
- Los roles globales deben permanecer diferenciados de los roles asignados dentro de una clínica.
- La estructura definitiva debe contrastarse con los modelos y migraciones actuales antes de implementarse.

### E.3. Profesional que también es paciente

- Una persona que ejerce como profesional puede también estar registrada como paciente.
- El hecho de ser profesional no habilita a modificar su propio registro clínico.
- Los contextos de portal de paciente y de trabajo profesional deben mantenerse separados.
- Deben existir controles para impedir autoedición o manipulación de la propia historia clínica.

### E.4. Auditoría y conflictos de interés

- Un auditor puede auditar operaciones de otros usuarios en ambas clínicas.
- No debe auditar operaciones en las que él mismo participó.
- La regla aplica también cuando el conflicto se produce entre clínicas.
- La auditoría debe ser trazable y no permitir que un usuario revise sus propias acciones como si fuera un tercero independiente.

### E.5. Competencias profesionales y farmacéuticas

- La competencia de profesional médico y la competencia de farmacéutico son distintas.
- Un médico puede disponer de acceso de solo lectura al catálogo de medicamentos, según el alcance aprobado.
- Las operaciones propias de farmacia deben corresponder al rol/competencia farmacéutica.
- La combinación `medical_professional` + `pharmacist` solo debe permitirse si ambas especialidades/credenciales fueron verificadas.
- Se debe bloquear el autodispensado: un profesional no debe dispensarse medicamentos a sí mismo.
- Estas reglas requieren modelado explícito de credenciales, habilitaciones y permisos; no deben resolverse únicamente con nombres de rol.

### E.6. Principios que deben guiar RBAC

La autorización deberá considerar, como mínimo:

```text
Identidad autenticada
    ↓
Roles globales y roles dentro de la clínica
    ↓
Permisos efectivos y compatibilidad de roles
    ↓
Clínica / organización de contexto
    ↓
Relación del usuario con el recurso
    ↓
Conflictos de interés y reglas especiales
    ↓
Acción solicitada
    ↓
Permitir o denegar
```

La política por defecto debe ser denegar cuando no exista autorización explícita. No asumir que la arquitectura final de aislamiento multi-tenant ya está decidida.

---

## F. Reglas de datos, privacidad y seguridad clínica

El documento estratégico establece como directrices obligatorias de diseño:

### F.1. Cifrado de datos médicos en reposo

- Evaluar cifrado simétrico de campos clínicos sensibles en la capa de servicios o mediante capacidades criptográficas de PostgreSQL.
- El documento estratégico menciona `cryptography` o `pgcrypto` como alternativas posibles; no se ha aprobado todavía una implementación concreta.
- No incorporar una dependencia ni cambiar el modelo de almacenamiento sin revisar gestión de claves, rotación, backups, recuperación, rendimiento y permisos.
- No afirmar que los datos clínicos actuales están cifrados en reposo sin una verificación técnica.

### F.2. Auditoría de accesos y modificaciones

- En software médico no alcanza con registrar quién modificó un dato.
- Se debe poder auditar quién visualizó datos clínicos.
- Como mínimo, el diseño debe contemplar usuario, paciente/recurso, acción y marca temporal.
- La auditoría debe protegerse contra modificación o eliminación no autorizada.
- El mecanismo de auditoría inmutable y su implementación siguen pendientes de diseño y validación.

### F.3. Manejo temporal

El plan estratégico propone que los campos DateTime tengan soporte de zona horaria (`timezone=True`) y que el sistema normalice internamente a UTC. Esto debe verificarse modelo por modelo; no asumir que ya se aplica en todas las tablas.

### F.4. Datos reales y normativa

No utilizar datos médicos reales hasta haber revisado y validado controles de autenticación, autorización, aislamiento, auditoría, cifrado y protección de datos aplicables. Las obligaciones legales y regulatorias deben verificarse con fuentes oficiales vigentes cuando se implemente cada función.

---

## G. Ambientes, base de datos y protección de datos de desarrollo

Se documentaron dos bases con propósitos separados:

| Base | Propósito | Regla |
|---|---|---|
| `medical_cms_test` | Pruebas automatizadas y validaciones | Base autorizada para pruebas con DB. |
| `medical_cms` | Base estable de desarrollo / MVP | No utilizar para pruebas experimentales. |

Reglas obligatorias:

1. Confirmar explícitamente la base objetivo antes de cualquier operación.
2. Ejecutar pruebas con DB contra `medical_cms_test`.
3. Validar cambios antes de evaluar su aplicación a `medical_cms`.
4. Crear y verificar un backup antes de migraciones sobre la base estable.
5. No ejecutar operaciones destructivas ni borrar/recrear bases sin autorización.
6. No ejecutar `docker compose down -v`.
7. No utilizar `Base.metadata.create_all()` como sustituto de Alembic en la base estable.
8. No mostrar ni copiar secretos de `.env`.

Backup reportado antes de la migración de credenciales:

```text
%USERPROFILE%\Desktop\medical_cms_pre_user_credentials.dump
```

Se reportó verificación mediante `pg_restore --list` con 316 entradas. Es un backup del estado previo a `user_credentials`; no sustituye backups nuevos.

Particularidad del entorno de test reportada:
- `tests/conftest.py` utiliza explícitamente `medical_cms_test`.
- La fixture valida el nombre de la base conectada.
- La base de test tenía tablas preexistentes y no tenía `alembic_version` al documentarse.
- No ejecutar la cadena completa de Alembic, hacer `stamp` o cambiar su esquema de forma improvisada.

---

## H. Auditoría técnica del proyecto: línea base del 2026-10-29

Se recibió un informe de diagnóstico estático elaborado sobre un ZIP del proyecto con fecha 2026-10-29. No fue una ejecución dinámica de la aplicación ni una prueba de penetración. Sus resultados deben revalidarse contra el repositorio actual.

### H.1. Seguridad de rutas

En el ZIP revisado se reportaron:
- 108 handlers HTTP.
- Ausencia de dependencias locales visibles de autenticación/usuario actual/rol/permiso en las firmas inspeccionadas.
- Ausencia observada de middleware global de autenticación en el `main.py` analizado.

Esto no demuestra el estado actual después de los cambios posteriores. Debe repetirse la auditoría con el branch actual.

### H.2. Contratos Route → Service

El análisis identificó 11 incompatibilidades de argumentos nombrados entre llamadas desde Routes y firmas de Services. Revalidar cada una en el código actual. No corregir con reemplazos masivos ni asumir que continúan presentes sin inspección.

### H.3. Modelos y migraciones

El análisis reportó:
- 34 tablas declaradas en modelos frente a 31 operaciones `create_table` detectadas en migraciones.
- Ausencia de creación explícita en la cadena analizada para `clinics`, `patients` y `professionals`.
- Migración raíz que asumía tablas existentes y ejecutaba una actualización con `clinic_id = 1`.
- Dos revisiones vacías (`upgrade()` sin operaciones).

La prioridad es verificar si el esquema puede construirse de forma reproducible desde una base vacía y documentar una estrategia de migraciones consistente. No modificar el historial Alembic sin una estrategia aprobada.

### H.4. Configuración y despliegue

El ZIP inspeccionado también señaló:
- `debug=True` como valor por defecto.
- Parámetros de desarrollo en configuración.
- Puerto PostgreSQL publicado y credenciales de desarrollo en el Compose revisado.
- Frontend aún incompleto.
- Directorio `api/v1` vacío mientras las rutas se encontraban en `routes/`.
- Necesidad de mejorar instalación y pruebas reproducibles.

No asumir que estos puntos continúan iguales: inspeccionar el estado actual antes de corregir.

### H.5. Secuencia de revalidación

1. Confirmar commit y branch actuales.
2. Repetir inventario de rutas y dependencias de seguridad.
3. Revisar contratos Route → Service.
4. Comparar modelos ORM con la cadena Alembic.
5. Verificar construcción de esquema desde cero en un entorno aislado autorizado.
6. Añadir pruebas de rutas, autorización, aislamiento y migraciones.
7. Revisar configuración de despliegue y secretos.
8. Registrar hallazgos nuevos sin borrar este diagnóstico histórico.

---

## I. Estado funcional de módulos ya documentados

Esta sección no reemplaza los detalles de implementación, ejemplos, explicaciones ni pruebas que se encuentran en el historial original. Solo consolida el estado más reciente conocido.

| Área | Estado conocido |
|---|---|
| Clinic | CRUD documentado en el historial. Revalidar contra el repositorio actual antes de extenderlo. |
| Patient | CRUD documentado. El campo `birth_date` se utiliza como fecha de nacimiento; se retiró el almacenamiento de edad calculada. |
| Patient ↔ Clinic | Relación muchos-a-muchos documentada con validaciones de asociación. |
| Professional | CRUD y reglas de relación documentados. |
| Especialidades | Modelos y relaciones utilizados por la lógica de disponibilidad. |
| ScheduleAvailability | Utilizada para determinar disponibilidad profesional según clínica, especialidad, día, vigencia, horario y estado. |
| Appointment | Flujo funcional de creación, consulta, actualización, reprogramación, cancelación/eliminación y detección de conflictos documentado. |
| User | Modelo existente en el proyecto; revisar código actual y relaciones antes de continuar. |
| UserCredential | Incorporado y migrado según el bloque reciente. |
| Argon2id | Hasher implementado y probado. |
| Authentication Service | Pendiente. |
| Login y JWT | Pendientes. |
| Dependencia de usuario autenticado | Pendiente. |
| RBAC contextual | Diseño parcialmente definido; implementación pendiente. |
| Aislamiento multi-tenant verificable | Pendiente de decisión e implementación. |
| Auditoría clínica inmutable | Pendiente de diseño e implementación. |
| Frontend integrado | No considerar terminado sin verificación. |
| Marketplace modular | Propuesta estratégica; no asumir implementación. |

### I.1. Patient: precisión sobre edad

La edad no debe almacenarse como dato fijo si puede derivarse de `birth_date`; cambia con el tiempo. El historial indica que el campo `birth_date` se incorporó y que se retiró la edad almacenada. Mantener esa decisión salvo que exista una necesidad de negocio justificada y aprobada.

### I.2. PatientContact

No está autorizado iniciar un CRUD de contactos de pacientes como próximo trabajo. Si reaparece esa necesidad, revisar primero el historial y pedir definición de alcance; no crear endpoints/modelos adicionales por inferencia.

### I.3. Appointment: lógica funcional reportada

La disponibilidad se determina en backend, no la selecciona el cliente enviando `schedule_availability_id`.

Se utilizan:
- profesional;
- clínica;
- especialidad;
- día de la semana;
- rango de vigencia;
- horario;
- estado activo.

Reglas reportadas:
- validar existencia de paciente, profesional, clínica y especialidad;
- validar asociaciones profesional-clínica, profesional-especialidad y clínica-especialidad;
- validar disponibilidad y duración;
- detectar solapamientos;
- los turnos cancelados no bloquean horarios;
- un turno no entra en conflicto consigo mismo durante una actualización;
- al cambiar fecha/hora se recalculan disponibilidad y duración;
- un turno cancelado no puede modificarse.

Se reportaron endpoints:
```text
POST   /appointments/
GET    /appointments/
GET    /appointments/{appointment_id}
PUT    /appointments/{appointment_id}
PATCH  /appointments/{appointment_id}
DELETE /appointments/{appointment_id}
```

La auditoría histórica de cambios y las reglas avanzadas de estados/cancelaciones siguen como evolución futura. No confundir una actualización del registro con un historial de versiones.

---

## J. Metodología de trabajo y preferencias permanentes

El proyecto también es un proceso de aprendizaje. La forma de trabajo debe respetar estas reglas:

- Actuar como guía/mentor de backend, con explicaciones claras y progresivas.
- No entregar bloques grandes de código sin explicar su propósito y ubicación.
- Avanzar paso a paso, validando comprensión y resultados.
- Explicar conceptos, responsabilidades de cada capa y motivos de diseño.
- Revisar primero el código real y el contexto antes de proponer cambios.
- No inventar archivos, funciones, campos, relaciones ni resultados de pruebas.
- No cambiar el stack ni agregar tecnologías sin consultar y explicar ventajas, desventajas e impacto.
- No hacer refactorizaciones masivas si el usuario no las pidió.
- No modificar archivos, bases de datos ni Git sin autorización explícita cuando la acción implique cambios.
- Antes de un commit/push, revisar exactamente qué archivos y cambios se van a incluir.
- Mantener el frontend separado del backend por funcionalidad.
- Preservar las decisiones históricas y explicar cualquier cambio de criterio.

---

## K. Prioridades actualizadas y orden de ejecución

### P0 — Seguridad e identidad

1. Verificar estado real del repositorio, rama y commit.
2. Revisar `User`, `UserCredential` y `password_hasher.py`.
3. Diseñar Authentication Service antes de escribirlo.
4. Definir identificador de acceso, estados de cuenta y errores.
5. Implementar login y validación de credenciales.
6. Diseñar JWT y dependencia de usuario autenticado.
7. Diseñar roles globales y roles por clínica, incluyendo `UserRoleClinic`.
8. Incorporar reglas de compatibilidad, conflictos de interés y competencias verificadas.
9. Definir estrategia de aislamiento multi-tenant.
10. Crear pruebas de autorización positiva y negativa, incluida separación entre clínicas y protección de datos propios.

### P1 — Integridad y auditoría del backend

1. Revalidar hallazgos del diagnóstico estático.
2. Auditar los contratos Route → Service.
3. Revisar la cadena Alembic y la creación reproducible del esquema.
4. Ampliar pruebas de rutas, integridad y migraciones.
5. Diseñar auditoría de lectura y modificación de información clínica.
6. Revisar cifrado de datos clínicos y gestión de claves.
7. Revisar UTC/timezone en los modelos DateTime.
8. Revisar configuración de producción, Docker y gestión de secretos.

### P2 — Producto Core y salida comercial

1. Precisar el alcance del registro clínico mínimo del Core.
2. Consolidar la experiencia de agenda y turnos.
3. Definir frontend por funcionalidades con contratos API estables.
4. Diseñar la vitrina web del catálogo modular.
5. Validar interés comercial y pricing antes de desarrollar módulos avanzados.

### P3 — Módulos de expansión

Priorizar por demanda validada, seguridad, regulación, complejidad y retorno. El catálogo de 17 módulos es un backlog estratégico, no un compromiso de construirlos todos en secuencia.

---

## L. Próximo bloque técnico recomendado: diseño de Authentication Service

El siguiente paso técnico debe comenzar con inspección del repositorio y diseño, no con una implementación precipitada.

Secuencia:

```text
Consultar git status y último commit
             ↓
Revisar User y UserCredential reales
             ↓
Revisar repository y convenciones actuales
             ↓
Definir contrato del Authentication Service
             ↓
Definir estados de usuario y respuestas de error
             ↓
Diseñar login y JWT
             ↓
Diseñar dependencia de usuario autenticado
             ↓
Probar en medical_cms_test
             ↓
Revisar regresiones
             ↓
Documentar el bloque
             ↓
Solicitar autorización para Git
```

No asumir nombres de campos de login ni de estado de usuario hasta revisar los modelos reales. No duplicar `UserCredential` ni volver a implementar Argon2id.

---

## M. Lista de verificación para retomar

- [ ] Leer el HANDOFF histórico y este anexo.
- [ ] Confirmar rama con `git branch --show-current`.
- [ ] Consultar `git status`.
- [ ] Consultar `git log -1 --oneline`.
- [ ] Verificar Docker con `docker compose ps`.
- [ ] No exponer secretos ni imprimir `.env`.
- [ ] Confirmar explícitamente la base de datos antes de ejecutar cualquier comando.
- [ ] Consultar `alembic current --verbose` desde `backend`.
- [ ] Revisar los archivos actuales de `User`, `UserCredential` y `password_hasher.py`.
- [ ] Diseñar Authentication Service con base en el código existente.
- [ ] Mantener `medical_cms_test` como entorno de pruebas.
- [ ] No ejecutar migraciones ni operaciones destructivas sin aprobación.
- [ ] No realizar operaciones Git sin autorización explícita.

---

## N. Registro de hechos recientes y su nivel de certeza

| Fecha / período | Hecho | Naturaleza de la evidencia |
|---|---|---|
| 2026-10-29 | Diagnóstico estático del ZIP: rutas, contratos, modelos/migraciones y configuración | Auditoría estática histórica; requiere revalidación. |
| 2026-11 | Decisiones sobre roles por clínica, múltiples roles, profesional-paciente, auditoría y competencias farmacéuticas | Decisiones de diseño confirmadas en conversaciones; falta implementación técnica. |
| 2026-11-29 | `UserCredential` y Argon2id incorporados | Implementación reportada y commit asociado. |
| 2026-11-29 | Migración `c23e62bd046b` aplicada a `medical_cms` | Ejecución reportada; verificar estado real al retomar. |
| 2026-11-29 | 3 pruebas específicas y 37 pruebas totales aprobadas | Resultados de ejecución reportados; volver a ejecutar tras nuevos cambios. |
| 2026-11-29 | Backup `medical_cms_pre_user_credentials.dump`, listado de 316 entradas | Backup reportado como verificado; corresponde al estado anterior a la migración. |
| 2026-11-29 | Commit `916b5` y push a GitHub | Commit y push confirmados por el usuario. |

---

## O. Regla de mantenimiento documental

En futuras conversaciones, cuando se actualice este HANDOFF:

1. No eliminar el contenido histórico por resumirlo.
2. No reemplazar el documento por una versión corta.
3. Incorporar avances nuevos en un anexo fechado o en la sección vigente, preservando el registro previo.
4. Diferenciar explícitamente decisiones, propuestas, implementación reportada y verificación ejecutada.
5. Mantener las rutas de archivos, nombres de modelos, revisiones Alembic, comandos y resultados tal como fueron comprobados.
6. Si se detecta una contradicción, dejar constancia y resolverla mediante inspección del código o confirmación del usuario.
7. No marcar como completada una funcionalidad solo porque fue planificada o discutida.

Fecha de actualización: 30 de noviembre de 2026
Rama de trabajo: develop
Estado: Implementación de autenticación JWT completada; revisión previa al commit en curso.

1. Estado de las bases de datos

El proyecto utiliza dos bases de datos PostgreSQL independientes. Esta separación es una decisión establecida de la arquitectura y debe respetarse durante todo el desarrollo.

Base de datos

Propósito

medical_cms

Desarrollo

medical_cms_test

Pruebas automatizadas

Se verificó que el backend ejecutado en Docker está conectado actualmente a medical_cms.

Comando utilizado para comprobarlo:

docker exec -it medical-cms-platform-backend-1 python -c "from app.config.settings import settings; print('Base configurada:', settings.db_name)"

Resultado:

Base configurada: medical_cms

Por lo tanto, las solicitudes realizadas desde Swagger (http://127.0.0.1:8000/docs) utilizan la base de desarrollo mientras se mantenga esta configuración.

Regla importante: no confundir ambas bases ni ejecutar operaciones de prueba sobre una base distinta de la prevista. Las pruebas automatizadas deben mantener su configuración de conexión independiente.

2. Implementación de autenticación y seguridad

Se incorporó un sistema de autenticación basado en JWT para permitir identificar a los usuarios y proteger los endpoints del backend.

2.1. Hash de contraseñas

Se implementó el módulo:

app/security/password_hasher.py

Se utiliza Argon2id mediante argon2-cffi.

Funciones implementadas:

hash_password(): genera el hash de una contraseña.

verify_password(): verifica una contraseña frente a su hash.

password_needs_rehash(): comprueba si el hash necesita actualizarse.

Las contraseñas no se almacenan en texto plano.

2.2. Gestión de credenciales

Se incorporó el modelo UserCredential, separado del modelo global User.

Archivo:

app/models/user_credential_model.py

Características:

Almacena el hash de la contraseña.

Mantiene una relación uno a uno con User.

Utiliza user_id como clave foránea.

La columna user_id tiene una restricción unique=True.

Registra fechas de creación, actualización y cambio de contraseña.

También se incorporó:

app/repositories/user_credential_repository.py

Este repositorio centraliza las operaciones de persistencia de las credenciales.

2.3. Servicio de autenticación

Archivo:

app/services/authentication_service.py

Se implementó authenticate_user(), responsable de:

Buscar al usuario mediante su correo electrónico.

Comprobar que tenga credenciales asociadas.

Verificar la contraseña.

Comprobar que el usuario esté activo.

Actualizar el hash cuando sea necesario mediante el mecanismo de rehash.

Se incorporó la excepción AuthenticationError para gestionar los errores de autenticación.

Los errores de credenciales se presentan con un mensaje genérico para no revelar si un correo existe o si una contraseña es incorrecta.

2.4. Gestión de JWT

Archivo:

app/security/jwt_handler.py

Se implementaron las funciones:

create_access_token(user_id): genera un token de acceso.

decode_access_token(token): valida y decodifica el token.

El token contiene:

sub: identificador del usuario.

iat: fecha de emisión.

exp: fecha de expiración.

Se utiliza la biblioteca PyJWT.

Configuración actual:

Parámetro

Valor

Algoritmo

HS256

Duración del Access Token

30 minutos

Clave secreta

Configurada mediante variable de entorno

La clave secreta no debe incluirse en el repositorio ni en la documentación.

Pendiente para una etapa posterior: implementar un mecanismo de Refresh Tokens. Se había considerado reducir la duración del Access Token a 15 minutos una vez implementada la renovación segura.

2.5. Dependencia de autenticación

Archivo:

app/security/dependencies.py

Se implementó get_current_user(), que permite proteger endpoints mediante una dependencia de FastAPI.

La dependencia:

Comprueba que se haya proporcionado un token Bearer.

Valida y decodifica el JWT.

Extrae el identificador del usuario.

Busca al usuario en PostgreSQL.

Comprueba que exista y esté activo.

Devuelve el usuario autenticado.

Si el token es inválido, está expirado, falta o pertenece a un usuario inactivo, se devuelve HTTP 401.

2.6. Rutas de autenticación

Archivo:

app/routes/auth_routes.py

Se incorporaron los siguientes endpoints:

Método

Endpoint

Función

POST

/auth/login

Autenticar al usuario y generar un Access Token

GET

/auth/me

Obtener los datos del usuario autenticado

El router se registró en app/main.py.

2.7. Esquemas de autenticación

Archivo:

app/schemas/auth_schema.py

Se incorporaron:

LoginRequest: valida correo electrónico y contraseña.

LoginResponse: estructura la respuesta con el Access Token y el tipo Bearer.

CurrentUserResponse: define los datos públicos del usuario autenticado.

3. Pruebas realizadas

3.1. Pruebas automatizadas de autenticación

Archivo:

tests/test_authentication_service.py

Se implementaron seis pruebas:

Usuario inexistente.

Usuario sin credenciales.

Contraseña incorrecta.

Usuario inactivo.

Autenticación correcta.

Actualización del hash cuando necesita rehash.

Resultado: las seis pruebas fueron aprobadas.

3.2. Pruebas automatizadas de JWT

Archivo:

tests/test_jwt_handler.py

Se implementaron tres pruebas:

Creación y decodificación de un Access Token.

Validación de un token inválido.

Rechazo de un token expirado.

Resultado: las tres pruebas fueron aprobadas.

3.3. Pruebas manuales con Swagger

Se verificaron los siguientes escenarios:

Escenario

Resultado

Login con credenciales válidas

Aprobado

Obtención de token JWT

Aprobado

/auth/me con token válido

HTTP 200

/auth/me sin token

HTTP 401

/auth/me con token inválido

HTTP 401

/auth/me con token expirado

HTTP 401

/auth/me con usuario desactivado

Pendiente de completar

Se creó un usuario de prueba:

ID: 2
Correo: test@medicalcms.com

Este usuario se creó mediante SessionLocal. Como la configuración del backend apuntaba a medical_cms, se considera que fue creado en la base de desarrollo, salvo que la configuración hubiera cambiado durante el proceso.

La prueba pendiente consiste en desactivar temporalmente ese usuario y comprobar que /auth/me devuelva:

{
  "detail": "Usuario no autorizado"
}

La prueba anterior devolvió HTTP 200 porque el usuario todavía figuraba como activo.

No se debe considerar esta comprobación aprobada hasta obtener el resultado esperado. Si se modifica el usuario de prueba, debe restaurarse su estado al finalizar.

4. Resultado de la suite completa de pruebas

El 30 de noviembre de 2026 se ejecutó:

python -m pytest -v

Resultado observado:

collected 46 items

Las 46 pruebas aparecen como PASSED en la salida compartida.

Las pruebas abarcan:

Auditoría.

Clínicas.

Asociaciones entre pacientes y clínicas.

Pacientes.

Registros del sistema.

Tenants.

Presentaciones de medicamentos.

Ítems de prescripción.

Autenticación.

JWT.

Credenciales de usuario.

Manejo global de excepciones.

Resultado: 46 pruebas aprobadas, sin fallos visibles en la ejecución compartida.

5. Dependencias y configuración

Se incorporó PyJWT para la gestión de tokens.

También se configuraron los siguientes parámetros en app/config/settings.py:

jwt_secret_key: str
jwt_algorithm: str = "HS256"
access_token_expire_minutes: int = 30

La clave secreta debe obtenerse del entorno y mantenerse fuera del control de versiones.

La dependencia de validación de correo electrónico de Pydantic debe mantenerse declarada correctamente en requirements.txt.

6. Estado actual de Git

Repositorio:

medical-cms-platform

Rama:

develop

Remoto:

origin
https://github.com/tomasg1985/medical-cms-platform.git

La rama develop estaba sincronizada con origin/develop al momento de la última comprobación.

Archivos modificados

backend/app/config/settings.py

backend/app/main.py

backend/app/repositories/user_repository.py

backend/requirements.txt

Archivos nuevos

backend/app/repositories/user_credential_repository.py

backend/app/routes/auth_routes.py

backend/app/schemas/auth_schema.py

backend/app/security/dependencies.py

backend/app/security/jwt_handler.py

backend/app/services/authentication_service.py

backend/create_test_user.py

backend/tests/test_authentication_service.py

backend/tests/test_jwt_handler.py

También aparecen dos archivos auxiliares:

audit_medical_cms_corregido.ps1

docs/history/HANDOFF_completo_actualizado.md

Documentación HANDOFF

Se decidió conservar docs/history/HANDOFF_completo_actualizado.md como documento de referencia actualizado del proyecto.

El contenido existente debe preservarse. Las nuevas decisiones, implementaciones, pruebas y próximos pasos se incorporarán como actualizaciones, sin reemplazar el historial anterior.

En el estado de Git informado, docs/history/HANDOFF.md aparece como eliminado y docs/history/HANDOFF_completo_actualizado.md como archivo nuevo. Se debe revisar esta situación antes del commit para confirmar que el documento actualizado quede versionado correctamente y que no se pierda información histórica.

Revisión de whitespace

La última ejecución de:

git diff --check

detectó espacios sobrantes en:

backend/app/config/settings.py, líneas 29 y 35.

backend/app/repositories/user_repository.py, líneas 16 y 24.

Estos detalles deben corregirse antes de preparar el commit.

7. Próximas tareas antes del commit

El orden de trabajo acordado es:

Completar la prueba manual de usuario desactivado en /auth/me.

Corregir los espacios sobrantes y comprobar el salto de línea final de los archivos afectados.

Volver a ejecutar git diff --check.

Revisar los cambios de código y los archivos nuevos.

Revisar los dos documentos HANDOFF y conservar el documento actualizado sin perder su contenido.

Comprobar que no se incluyan .env, claves secretas, contraseñas, tokens ni archivos locales innecesarios.

Ejecutar nuevamente la suite completa si se realizan cambios en el código.

Preparar el staging con los archivos que correspondan.

Revisar git diff --cached y git diff --cached --check.

Realizar el commit.

Subir los cambios a origin/develop.

El commit debe realizarse únicamente después de completar estas verificaciones.

8. Próxima etapa de desarrollo: RBAC

Una vez cerrado y versionado el bloque de autenticación, el siguiente objetivo será implementar el control de acceso basado en roles (RBAC) multi-clínica.

La arquitectura estratégica del proyecto establece:

Usuarios globales desacoplados de los perfiles profesionales y de pacientes.

Asociaciones entre usuarios y clínicas mediante user_clinics.

Asociaciones entre usuarios y roles mediante user_roles.

Control de acceso según la clínica en la que opera el usuario.

Permisos granulares y aislamiento de información entre clínicas.

El sistema de autenticación JWT constituye la base para identificar al usuario. RBAC será la siguiente capa de autorización: determinará qué puede hacer cada usuario y en qué clínica puede hacerlo.

9. Prioridad general del proyecto

Se mantiene la decisión estratégica de priorizar la finalización del MVP antes de desarrollar los módulos comerciales adicionales.

El Core debe incluir:

Autenticación y autorización multi-clínica.

Gestión de clínicas y usuarios.

Gestión de profesionales.

Ficha básica de pacientes.

Disponibilidad profesional.

Agenda y turnos.

Evolución clínica básica asociada a la consulta.

Los módulos individuales de pago pertenecen a una etapa posterior y se desarrollarán según demanda validada.

Estado de continuidad: autenticación JWT implementada y suite completa de 46 pruebas aprobada. La prueba manual de usuario inactivo en /auth/me y la revisión final de Git siguen pendientes. El próximo hito es cerrar el commit de autenticación en develop y comenzar RBAC.

**Fin del anexo de actualización del 2026-11-30.**
