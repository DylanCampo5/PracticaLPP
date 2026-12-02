# frozen_string_literal: true

# Cargamos SimpleCov para medir la cobertura de las pruebas.
require 'simplecov'

# Configuramos la medición de cobertura.
SimpleCov.start do
  # Indicamos que queremos medir el código de la biblioteca.
  cover 'lib/**/*.rb'

  # Excluimos el archivo de versión, cargado previamente por Bundler.
  skip 'lib/emergencias/version.rb'

  # Establecemos el porcentaje mínimo exigido por la práctica.
  minimum_coverage 90 unless ENV['SKIP_COVERAGE_CHECK'] == 'true'
end

# Cargamos MiniTest para disponer de las herramientas de pruebas.
require 'minitest/autorun'

# Cargamos la biblioteca de emergencias que vamos a probar.
require 'emergencias'

