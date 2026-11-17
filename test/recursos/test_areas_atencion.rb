# frozen_string_literal: true

# Carga la configuración común de los tests.
require_relative "../test_helper"

# Define los tests de las áreas de atención.
class TestAreasAtencion < Minitest::Test
  def test_triaje_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::Triaje
  end

  def test_triaje_puede_crearse
    assert_instance_of Emergencias::Recursos::Triaje,
                       Emergencias::Recursos::Triaje.new
  end

  def test_triaje_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::Triaje',
                 Emergencias::Recursos::Triaje.name
  end

  def test_reanimacion_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::Reanimacion
  end

  def test_reanimacion_puede_crearse
    assert_instance_of Emergencias::Recursos::Reanimacion,
                       Emergencias::Recursos::Reanimacion.new
  end

  def test_reanimacion_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::Reanimacion',
                 Emergencias::Recursos::Reanimacion.name
  end

  def test_box_atencion_aguda_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::BoxAtencionAguda
  end

  def test_box_atencion_aguda_puede_crearse
    assert_instance_of Emergencias::Recursos::BoxAtencionAguda,
                       Emergencias::Recursos::BoxAtencionAguda.new
  end

  def test_box_atencion_aguda_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::BoxAtencionAguda',
                 Emergencias::Recursos::BoxAtencionAguda.name
  end

  def test_consulta_rapida_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::ConsultaRapida
  end

  def test_consulta_rapida_puede_crearse
    assert_instance_of Emergencias::Recursos::ConsultaRapida,
                       Emergencias::Recursos::ConsultaRapida.new
  end

  def test_consulta_rapida_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::ConsultaRapida',
                 Emergencias::Recursos::ConsultaRapida.name
  end

  def test_observacion_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::Observacion
  end

  def test_observacion_puede_crearse
    assert_instance_of Emergencias::Recursos::Observacion,
                       Emergencias::Recursos::Observacion.new
  end

  def test_observacion_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::Observacion',
                 Emergencias::Recursos::Observacion.name
  end
end

