# frozen_string_literal: true

# Carga la configuración común de los tests.
require_relative "../test_helper"

# Define las pruebas de los recursos correspondientes al personal.
class TestPersonal < Minitest::Test
  # Pruebas del médico de urgencias.
  def test_medico_urgencias_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::MedicoUrgencias
  end

  def test_medico_urgencias_puede_crearse
    assert_instance_of Emergencias::Recursos::MedicoUrgencias,
                       Emergencias::Recursos::MedicoUrgencias.new
  end

  def test_medico_urgencias_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::MedicoUrgencias',
                 Emergencias::Recursos::MedicoUrgencias.name
  end

  # Pruebas del enfermero.
  def test_enfermero_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::Enfermero
  end

  def test_enfermero_puede_crearse
    assert_instance_of Emergencias::Recursos::Enfermero,
                       Emergencias::Recursos::Enfermero.new
  end

  def test_enfermero_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::Enfermero',
                 Emergencias::Recursos::Enfermero.name
  end

  # Pruebas del técnico en cuidados auxiliares de enfermería.
  def test_tcae_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::TCAE
  end

  def test_tcae_puede_crearse
    assert_instance_of Emergencias::Recursos::TCAE,
                       Emergencias::Recursos::TCAE.new
  end

  def test_tcae_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::TCAE',
                 Emergencias::Recursos::TCAE.name
  end

  # Pruebas del técnico en emergencias sanitarias.
  def test_tes_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::TES
  end

  def test_tes_puede_crearse
    assert_instance_of Emergencias::Recursos::TES,
                       Emergencias::Recursos::TES.new
  end

  def test_tes_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::TES',
                 Emergencias::Recursos::TES.name
  end

  # Pruebas del médico coordinador.
  def test_medico_coordinador_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::MedicoCoordinador
  end

  def test_medico_coordinador_puede_crearse
    assert_instance_of Emergencias::Recursos::MedicoCoordinador,
                       Emergencias::Recursos::MedicoCoordinador.new
  end

  def test_medico_coordinador_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::MedicoCoordinador',
                 Emergencias::Recursos::MedicoCoordinador.name
  end

  # Pruebas del celador.
  def test_celador_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::Celador
  end

  def test_celador_puede_crearse
    assert_instance_of Emergencias::Recursos::Celador,
                       Emergencias::Recursos::Celador.new
  end

  def test_celador_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::Celador',
                 Emergencias::Recursos::Celador.name
  end
end
