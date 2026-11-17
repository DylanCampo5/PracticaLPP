# frozen_string_literal: true

# Cargamos la versión de la gema.
require_relative 'emergencias/version'

# Cargamos los recursos de las áreas de atención.
require_relative 'emergencias/recursos/areas_atencion'

# Cargamos los recursos del personal.
require_relative 'emergencias/recursos/personal'

# Cargamos los vehículos de emergencia.
require_relative 'emergencias/recursos/vehiculos_emergencia'

# Cargamos el DSL de la gema.
require_relative 'emergencias/dsl'

# Módulo principal de la gema.
module Emergencias
  # Error general de la gema.
  class Error < StandardError; end
end
