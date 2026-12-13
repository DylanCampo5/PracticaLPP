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
- `indicador_presion_asistencial`: ocupación, pacientes con área asignada
  entre camas disponibles (de 0.0 a 1.0).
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

## DSL declarativo de servicios de urgencias

`Emergencias.servicio_urgencias` (o `servicio_urgencias` tras
`include Emergencias::Sintaxis`) construye un `ServicioUrgencias` a partir de
bloques que se evalúan con `instance_eval`, sin pasar el objeto como
parámetro:

```ruby
include Emergencias::Sintaxis

servicio = servicio_urgencias nombre: 'Hospital Universitario', identificador: 1 do
  area nombre: 'Sala de Triaje A' do
    identificador 101
    estado :libre
    tipo :triaje            # :triaje, :reanimacion, :atencion_aguda,
    camas 4                 # :atencion_rapida, :observacion
    niveles_triaje 1, 2, 3
  end

  persona nombre: 'Dra. Nombre Apellido' do
    identificador 201
    estado :libre
    rol :medico             # :medico, :enfermero, :tcae, :tes, :coordinador, :otro
    turno :manana           # :manana, :tarde, :noche
  end

  vehiculo nombre: 'Ambulancia Alfa 1' do
    identificador 301
    estado :libre
    tipo :soporte_vital_basico
    base_de_operaciones 'Base Central Norte'
    tripulacion 201         # identificadores de personal ya declarado
  end

  paciente nombre: 'Nombre Apellido' do
    identificador 401
    estado :estable         # :estable, :leve, :grave, :critico, :terminal
    nivel :set_3            # :set_1 ... :set_5
    hora '2026-12-02 12:00:00'
  end
end
```

Los pacientes se admiten en un área libre y compatible con su nivel. Un dato
que falta, un valor desconocido, un identificador repetido o una tripulación
que usa un identificador no declarado lanzan `ArgumentError`. `niveles_triaje`
y `tripulacion` también aceptan un bloque que devuelve la lista.

Los constructores de recursos admiten un bloque de configuración opcional, con
o sin parámetro:

```ruby
Recursos::Triaje.new(identificador: 101) { |area| area.numero_camas = 6 }
Recursos::Enfermero.new { self.turno = :noche }
```

### Estado del servicio en texto

```ruby
puts servicio.informe_texto
servicio.mostrar_estado($stdout) { |elemento| elemento.estado == :libre }
```

El bloque es un predicado opcional que limita los elementos mostrados.
`recursos_que(tipo) { ... }` selecciona recursos con otro predicado y
`buscar_area_disponible(nivel) { ... }` admite una condición adicional.

La presión asistencial es la ocupación de las áreas, de 0.0 a 1.0.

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
