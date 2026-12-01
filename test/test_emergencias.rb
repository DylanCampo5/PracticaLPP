# frozen_string_literal: true

# Carga la configuración común de los tests.
require_relative 'test_helper'

# Define las pruebas generales de la gema.
class TestEmergencias < Minitest::Test
  def test_la_version_esta_definida
    assert_equal '0.2.0', Emergencias::VERSION
  end
end

