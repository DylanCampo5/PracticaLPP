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

  def test_areas_heredan_de_area_atencion
    clases = [
      Emergencias::Recursos::Triaje,
      Emergencias::Recursos::Reanimacion,
      Emergencias::Recursos::BoxAtencionAguda,
      Emergencias::Recursos::ConsultaRapida,
      Emergencias::Recursos::Observacion
    ]

    clases.each do |clase|
      assert_operator clase, :<, Emergencias::Recursos::AreaAtencion
    end
  end

  def test_area_tiene_numero_de_camas
    area = Emergencias::Recursos::Reanimacion.new(numero_camas: 3)

    assert_equal 3, area.numero_camas
  end

  def test_rechaza_numero_de_camas_no_positivo
    assert_raises(ArgumentError) do
      Emergencias::Recursos::Reanimacion.new(numero_camas: 0)
    end
  end

  def test_reanimacion_solo_admite_nivel_uno
    area = Emergencias::Recursos::Reanimacion.new

    assert area.compatible_con?(Emergencias::NIVEL_I)
    refute area.compatible_con?(Emergencias::NIVEL_II)
  end

  def test_triaje_admite_niveles_del_dos_al_cinco
    area = Emergencias::Recursos::Triaje.new

    niveles_compatibles = [
      Emergencias::NIVEL_II,
      Emergencias::NIVEL_III,
      Emergencias::NIVEL_IV,
      Emergencias::NIVEL_V
    ]

    niveles_compatibles.each do |nivel|
      assert area.compatible_con?(nivel)
    end

    refute area.compatible_con?(Emergencias::NIVEL_I)
  end

  def test_box_atencion_aguda_admite_niveles_dos_y_tres
    area = Emergencias::Recursos::BoxAtencionAguda.new

    assert area.compatible_con?(Emergencias::NIVEL_II)
    assert area.compatible_con?(Emergencias::NIVEL_III)
    refute area.compatible_con?(Emergencias::NIVEL_IV)
  end

  def test_consulta_rapida_admite_niveles_cuatro_y_cinco
    area = Emergencias::Recursos::ConsultaRapida.new

    assert area.compatible_con?(Emergencias::NIVEL_IV)
    assert area.compatible_con?(Emergencias::NIVEL_V)
    refute area.compatible_con?(Emergencias::NIVEL_I)
  end

  def test_observacion_admite_niveles_del_dos_al_cinco
    area = Emergencias::Recursos::Observacion.new

    assert area.compatible_con?(Emergencias::NIVEL_II)
    assert area.compatible_con?(Emergencias::NIVEL_III)
    assert area.compatible_con?(Emergencias::NIVEL_IV)
    assert area.compatible_con?(Emergencias::NIVEL_V)
    refute area.compatible_con?(Emergencias::NIVEL_I)
  end

  def test_asignar_paciente_compatible
    area = Emergencias::Recursos::Reanimacion.new
    paciente = Emergencias::Paciente.new(
      identificador: 'P-101',
      nivel_triaje: Emergencias::NIVEL_I
    )

    assert_same paciente, area.asignar_paciente(paciente)
    assert_includes area.pacientes_asignados, paciente
  end

  def test_rechazar_paciente_incompatible
    area = Emergencias::Recursos::ConsultaRapida.new
    paciente = Emergencias::Paciente.new(
      identificador: 'P-102',
      nivel_triaje: Emergencias::NIVEL_I
    )

    assert_raises(ArgumentError) do
      area.asignar_paciente(paciente)
    end
  end

  def test_rechazar_paciente_si_no_hay_camas
    area = Emergencias::Recursos::Reanimacion.new(numero_camas: 1)

    paciente_uno = Emergencias::Paciente.new(
      identificador: 'P-103',
      nivel_triaje: Emergencias::NIVEL_I
    )

    paciente_dos = Emergencias::Paciente.new(
      identificador: 'P-104',
      nivel_triaje: Emergencias::NIVEL_I
    )

    area.asignar_paciente(paciente_uno)

    assert_raises(ArgumentError) do
      area.asignar_paciente(paciente_dos)
    end
  end

end
