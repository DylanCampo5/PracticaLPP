# frozen_string_literal: true

# Punto de entrada de la gema Emergencias.
#
# Carga la versión, las constantes SET, las clases de recursos,
# los pacientes, los indicadores, los servicios de emergencia
# y el DSL de configuración.

# Cargamos la versión de la gema.
require_relative 'emergencias/version'

# Cargamos las constantes del Sistema Español de Triaje.
require_relative 'emergencias/constantes'

# Cargamos la clase base de los recursos.
require_relative 'emergencias/recursos/recurso'

# Cargamos la clase de los pacientes.
require_relative 'emergencias/paciente'

# Cargamos las áreas de atención.
require_relative 'emergencias/recursos/areas_atencion'

# Cargamos el personal.
require_relative 'emergencias/recursos/personal'

# Cargamos los vehículos de emergencia.
require_relative 'emergencias/recursos/vehiculos_emergencia'

# Cargamos los indicadores funcionales.
require_relative 'emergencias/indicadores'

# Cargamos el servicio de urgencias de la práctica competencial.
require_relative 'emergencias/servicio_urgencias'

# Cargamos el formato de texto del estado del servicio.
require_relative 'emergencias/informe'

# Cargamos el DSL de la gema.
require_relative 'emergencias/dsl'

# Cargamos el DSL declarativo de servicios de urgencias.
require_relative 'emergencias/dsl_servicio'

# Módulo principal de la gema.
module Emergencias
  # Error general de la gema.
  #
  # Excepción base para los errores específicos de la biblioteca.
  class Error < StandardError; end
end
