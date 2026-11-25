# Emergencias

Gema desarrollada en Ruby para gestionar los recursos de un servicio de atención de emergencias sanitarias mediante un lenguaje de dominio específico (DSL) interno.

## Objetivo

El proyecto permite modelar y organizar los recursos de un servicio de emergencias, teniendo en cuenta los niveles de prioridad de los pacientes, la disponibilidad de recursos y las necesidades de atención.

Se utiliza programación orientada a objetos y herencia para representar los distintos elementos del dominio, así como un DSL interno para facilitar la configuración del servicio.

## Sistema Español de Triaje (SET)

El sistema contempla cinco niveles de prioridad:

| Nivel | Categoría | Color | Tiempo máximo orientativo |
|---|---|---|---|
| I | Resucitación | Rojo | Inmediata |
| II | Emergencia | Naranja | 15 minutos |
| III | Urgencia | Amarillo | 60 minutos |
| IV | Menos urgente | Verde | 120 minutos |
| V | No urgente | Azul | 240 minutos |

Estos niveles se representan mediante constantes definidas en el módulo `Emergencias`.

## Modelo de objetos

### Recursos

La clase base `Emergencias::Recursos::Recurso` representa los elementos comunes del servicio. Sus atributos son:

- Nombre.
- Identificador.
- Estado: libre, ocupado o no disponible.

También proporciona representación textual y comportamiento para comparar objetos.

De esta clase heredan tres grupos de recursos.

### Áreas de atención

La clase base `AreaAtencion` representa las áreas del servicio. Incluye el número de camas y los niveles de triaje compatibles.

Las áreas disponibles son:

- `Triaje`: primera evaluación del paciente.
- `Reanimacion`: atención de pacientes críticos.
- `BoxAtencionAguda`: atención de pacientes urgentes.
- `ConsultaRapida`: atención de patologías leves.
- `Observacion`: vigilancia de pacientes.

La asignación de pacientes comprueba que el nivel de triaje sea compatible con el área.

### Personal

La clase base `Personal` representa a los profesionales del servicio. Incluye el turno de trabajo (mañana, tarde o noche) y la especialidad.

Se contemplan los siguientes roles:

- `MedicoUrgencias`.
- `Enfermero`.
- `TCAE`.
- `TES`.
- `MedicoCoordinador`.
- `Celador`.
- `Administrativo`.
- `Residente`.
- `Estudiante`.
- `Piloto`.

### Vehículos de emergencia

La clase base `VehiculoEmergencia` representa los vehículos del servicio. Incluye la base de operaciones y la tripulación.

Se contemplan los siguientes tipos:

- `AmbulanciaSVB`: requiere al menos un TES.
- `AmbulanciaSVA`: requiere médico, enfermero y TES.
- `VehiculoIntervencionRapida`: requiere médico y enfermero.
- `HelicopteroMedicalizado`: requiere médico, enfermero y piloto.

Las dotaciones mínimas se validan al crear y modificar las tripulaciones.

### Pacientes

La clase `Emergencias::Paciente` representa a los pacientes atendidos por el servicio.

Sus atributos son:

- Nombre.
- Identificador.
- Estado: estable, leve, grave, crítico o terminal.
- Nivel de triaje.

El servicio comprueba que un paciente esté registrado y que el área a la que se asigna también esté registrada y sea compatible con su nivel de triaje.

## Servicio de emergencias

La clase `ServicioEmergencias` permite gestionar los elementos del servicio.

Mantiene colecciones independientes de:

- Áreas de atención.
- Personal.
- Vehículos.
- Pacientes.

Proporciona métodos para registrar recursos y pacientes, asignar pacientes a áreas compatibles y consultar el número de elementos registrados de cada categoría.

## Uso del DSL

La gema permite declarar recursos mediante bloques de Ruby:

```ruby
require 'emergencias'

recursos = Emergencias.configurar do
  areas_atencion do
    triaje
    reanimacion
    box_atencion_aguda
    consulta_rapida
    observacion
  end

  personal do
    medico_urgencias
    enfermero
    tcae
    tes
    medico_coordinador
    celador
    administrativo
    residente
    estudiante
    piloto
  end

  vehiculos_emergencia do
    ambulancia_svb
    ambulancia_sva
    vehiculo_intervencion_rapida
    helicoptero_medicalizado
  end
end
```

El método `configurar` devuelve un `Hash` con tres grupos:

- `areas_atencion`.
- `personal`.
- `vehiculos_emergencia`.

Cada grupo contiene los objetos creados mediante el DSL.

## Instalación y dependencias

Para instalar las dependencias del proyecto:

```bash
bundle install
```

Se utiliza Ruby 3.3.

## Pruebas

El proyecto utiliza MiniTest para comprobar el funcionamiento de las clases y del DSL.

Para ejecutar todas las pruebas:

```bash
bundle exec rake test
```

Las pruebas comprueban, entre otros aspectos:

- El funcionamiento de las clases y sus atributos.
- Las relaciones de herencia.
- La visibilidad pública, protegida y privada de los métodos.
- La igualdad entre objetos.
- La compatibilidad entre pacientes y áreas.
- Las dotaciones mínimas de los vehículos.
- El registro y recuento de recursos.
- El funcionamiento del DSL.

## Cobertura de código

Se utiliza SimpleCov para medir la cobertura de las pruebas.

El proyecto establece un mínimo de cobertura del 90 %.

Al ejecutar las pruebas, se genera un informe en:

```text
coverage/index.html
```

## Documentación

La documentación del código se genera mediante RDoc.

Para generarla:

```bash
bundle exec rake doc
```

La documentación generada se encuentra en el directorio `doc/`.

## Tecnologías utilizadas

- Ruby.
- Bundler.
- MiniTest.
- SimpleCov.
- Rake.
- RDoc.
- Git y GitHub.

## Autor

- Dylan Gonzalo Campo Bedoya
- alu0101657189

Universidad de La Laguna  
Asignatura: Lenguajes y Paradigmas de Programación (LPP)
