# frozen_string_literal: true

# Carga la configuración común de los tests.
require_relative "../test_helper"

# Define las pruebas de los recursos correspondientes a los vehículos.
class TestVehiculosEmergencia < Minitest::Test
  # Pruebas de la ambulancia de soporte vital básico.
  def test_ambulancia_svb_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::AmbulanciaSVB
  end

  def test_ambulancia_svb_puede_crearse
    assert_instance_of Emergencias::Recursos::AmbulanciaSVB,
                       Emergencias::Recursos::AmbulanciaSVB.new
  end

  def test_ambulancia_svb_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::AmbulanciaSVB',
                 Emergencias::Recursos::AmbulanciaSVB.name
  end

  # Pruebas de la ambulancia de soporte vital avanzado.
  def test_ambulancia_sva_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::AmbulanciaSVA
  end

  def test_ambulancia_sva_puede_crearse
    assert_instance_of Emergencias::Recursos::AmbulanciaSVA,
                       Emergencias::Recursos::AmbulanciaSVA.new
  end

  def test_ambulancia_sva_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::AmbulanciaSVA',
                 Emergencias::Recursos::AmbulanciaSVA.name
  end

  # Pruebas del vehículo de intervención rápida.
  def test_vehiculo_intervencion_rapida_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::VehiculoIntervencionRapida
  end

  def test_vehiculo_intervencion_rapida_puede_crearse
    assert_instance_of Emergencias::Recursos::VehiculoIntervencionRapida,
                       Emergencias::Recursos::VehiculoIntervencionRapida.new
  end

  def test_vehiculo_intervencion_rapida_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::VehiculoIntervencionRapida',
                 Emergencias::Recursos::VehiculoIntervencionRapida.name
  end

  # Pruebas del helicóptero medicalizado.
  def test_helicoptero_medicalizado_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::HelicopteroMedicalizado
  end

  def test_helicoptero_medicalizado_puede_crearse
    assert_instance_of Emergencias::Recursos::HelicopteroMedicalizado,
                       Emergencias::Recursos::HelicopteroMedicalizado.new
  end

  def test_helicoptero_medicalizado_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::HelicopteroMedicalizado',
                 Emergencias::Recursos::HelicopteroMedicalizado.name
  end
end

