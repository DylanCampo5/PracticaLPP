# Emergencias

Gema desarrollada en Ruby que permite gestionar recursos de un servicio de emergencias sanitarias mediante un lenguaje de dominio específico (DSL).

## Objetivo

El objetivo del proyecto es organizar y gestionar los diferentes recursos que pueden formar parte de un servicio de urgencias, utilizando un DSL interno que facilite su configuración.

## Recursos disponibles

La gema agrupa los recursos en tres categorías:

### Áreas de atención

- Triaje.
- Reanimación.
- Box de atención aguda.
- Consulta rápida.
- Observación.

### Personal

- Médico de urgencias.
- Enfermero.
- Técnico en Cuidados Auxiliares de Enfermería (TCAE).
- Técnico en Emergencias Sanitarias (TES).
- Médico coordinador.
- Celador.

### Vehículos de emergencia

- Ambulancia de Soporte Vital Básico (SVB).
- Ambulancia de Soporte Vital Avanzado (SVA).
- Vehículo de Intervención Rápida (VIR).
- Helicóptero medicalizado.

## Uso del DSL

La gema permite declarar los recursos mediante bloques de Ruby.

Ejemplo:

```ruby
require 'emergencias'

recursos = Emergencias.configurar do
  areas_atencion do
    triaje
    reanimacion
    observacion
  end

  personal do
    medico_urgencias
    enfermero
    celador
  end

  vehiculos_emergencia do
    ambulancia_svb
    ambulancia_sva
    helicoptero_medicalizado
  end
end
```

El método `configurar` devuelve un Hash con tres grupos: `areas_atencion`, `personal` y `vehiculos_emergencia`. Cada grupo contiene los objetos de los recursos declarados.

## Servicio de urgencias e indicadores de capacidad

`ServicioUrgencias` agrupa áreas, personal, vehículos y pacientes. Es
`Enumerable` e incluye los iteradores `each_area`, `each_personal`,
`each_vehiculo` y `each_paciente`.

Además de los iteradores, ofrece `numero_areas`, `numero_personal`,
`numero_vehiculos` y `numero_pacientes`, y `asignar_paciente(paciente, area)`,
que solo asigna pacientes registrados a áreas registradas y compatibles con su
nivel de triaje, sin repetirlos en varias áreas.

Los indicadores funcionales permiten ajustar la planificación y el control
de la capacidad:

- `indicador_personal_por_cama(turno:, ponderacion:)`: personal asistencial
  (médicos, enfermeros y TCAE) del turno entre las camas, que se pueden
  ponderar con una función (por ejemplo, una cama de reanimación pesa más).
- `cobertura_vehiculos(turno:)`: cociente más bajo entre roles de la
  tripulación mínima (`VehiculoEmergencia.roles_minimos`) y el personal del
  turno, limitado a 1,0.
- `indicador_presion_asistencial`: pacientes con área asignada entre camas
  libres.
- `componer(*funciones)`: composición de funciones.

Se usan desde el propio servicio:

```ruby
servicio.admitir_paciente(paciente)        # registra y asigna un área
servicio.informe_capacidad(turno: :tarde)  # Hash con los tres indicadores
servicio.alertas_capacidad(turno: :tarde)  # p. ej. [:saturacion_asistencial]
servicio.capacidad_adecuada?(turno: :tarde)
```

Los umbrales por defecto están en `ServicioUrgencias::UMBRALES_CAPACIDAD` y
se pueden sustituir con `umbrales:`.

## Instalación y dependencias

Para instalar las dependencias del proyecto, ejecutar:

```bash
bundle install
```

Se utiliza Ruby 3.3 o superior.

## Pruebas

El proyecto utiliza MiniTest para comprobar el funcionamiento de sus clases y del DSL.

Para ejecutar todas las pruebas:

```bash
bundle exec rake test
```

## Cobertura de código

Se utiliza SimpleCov para medir la cobertura de las pruebas.

El proyecto establece un mínimo de cobertura del 90 %.

Al ejecutar las pruebas, se genera un informe en:

```text
coverage/index.html
```

## Documentación

La documentación del código se genera mediante RDoc.

Para generarla, ejecutar:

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
