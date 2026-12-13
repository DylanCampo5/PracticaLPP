
# frozen_string_literal: true

# Carga la configuración común de los tests.
require_relative '../test_helper'

# Define los tests de las áreas de atención.
class TestAreasAtencion < Minitest::Test
  # Clases concretas de áreas de atención.
  def clases_de_areas
    [
      Emergencias::Recursos::Triaje,
      Emergencias::Recursos::Reanimacion,
      Emergencias::Recursos::BoxAtencionAguda,
      Emergencias::Recursos::ConsultaRapida,
      Emergencias::Recursos::Observacion
    ]
  end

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

  # Comprueba la herencia directa de las áreas concretas.
  def test_areas_heredan_de_area_atencion
    clases_de_areas.each do |clase|
      assert_operator clase, :<, Emergencias::Recursos::AreaAtencion
    end
  end

  # Comprueba la herencia indirecta desde Recurso.
  def test_areas_heredan_indirectamente_de_recurso
    clases_de_areas.each do |clase|
      assert_operator clase, :<, Emergencias::Recursos::Recurso
    end
  end

  # Comprueba que las instancias también pertenecen a sus clases base.
  def test_instancias_de_areas_son_recursos
    clases_de_areas.each do |clase|
      area = clase.new

      assert_kind_of Emergencias::Recursos::AreaAtencion, area
      assert_kind_of Emergencias::Recursos::Recurso, area
    end
  end

  # Comprueba que las áreas heredan los atributos de Recurso.
  def test_areas_heredan_atributos_de_recurso
    area = Emergencias::Recursos::Triaje.new(
      nombre: 'Triaje principal',
      identificador: 'AREA-1'
    )

    assert_equal 'Triaje principal', area.nombre
    assert_equal 'AREA-1', area.identificador
    assert_equal :libre, area.estado
  end

  # Comprueba que las áreas heredan la representación textual.
  def test_areas_heredan_representacion_textual
    area = Emergencias::Recursos::Triaje.new(
      nombre: 'Triaje principal',
      identificador: 'AREA-2'
    )

    assert_kind_of String, area.to_s
    assert_includes area.to_s, 'Triaje principal'
  end

  # Comprueba la igualdad heredada de Recurso.
  def test_areas_con_mismo_identificador_son_iguales
    primera = Emergencias::Recursos::Triaje.new(
      identificador: 'AREA-3'
    )
    segunda = Emergencias::Recursos::Triaje.new(
      identificador: 'AREA-3'
    )

    assert_equal primera, segunda
    refute_same primera, segunda
    assert_equal primera.hash, segunda.hash
  end

  # Las áreas de clases diferentes no son iguales.
  def test_areas_de_clases_diferentes_no_son_iguales
    triaje = Emergencias::Recursos::Triaje.new(
      identificador: 'AREA-4'
    )
    reanimacion = Emergencias::Recursos::Reanimacion.new(
      identificador: 'AREA-4'
    )

    refute_equal triaje, reanimacion
  end

  # Comprueba que las áreas se pueden comparar mediante Comparable.
  def test_areas_se_comparan_por_identificador
    primera = Emergencias::Recursos::Triaje.new(
      identificador: 'AREA-1'
    )
    segunda = Emergencias::Recursos::Triaje.new(
      identificador: 'AREA-2'
    )

    assert_operator primera, :<, segunda
    assert_operator segunda, :>, primera
  end

  # Comprueba los atributos específicos de las áreas.
  def test_area_tiene_numero_de_camas
    area = Emergencias::Recursos::Reanimacion.new(numero_camas: 3)

    assert_equal 3, area.numero_camas
  end

  def test_rechaza_numero_de_camas_no_positivo
    assert_raises(ArgumentError) do
      Emergencias::Recursos::Reanimacion.new(numero_camas: 0)
    end
  end

  # Comprueba la compatibilidad de los niveles SET.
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

  # Comprueba la asignación de pacientes.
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

  # Comprueba que el bloque del constructor configura camas y niveles.
  def test_constructor_con_bloque_configura_camas_y_niveles
    area = Emergencias::Recursos::Triaje.new(identificador: 'TRI-9') do |a|
      a.numero_camas = 6
      a.niveles_compatibles = [Emergencias::NIVEL_IV, Emergencias::NIVEL_V]
    end

    assert_equal 6, area.numero_camas
    assert_equal [Emergencias::NIVEL_IV, Emergencias::NIVEL_V], area.niveles_compatibles
    assert area.compatible_con?(Emergencias::NIVEL_V)
    refute area.compatible_con?(Emergencias::NIVEL_I)
  end

  # Comprueba que numero_camas= rechaza valores no válidos.
  def test_numero_camas_se_valida
    area = Emergencias::Recursos::Triaje.new(numero_camas: 2)

    assert_raises(ArgumentError) { area.numero_camas = 0 }
    assert_raises(ArgumentError) { area.numero_camas = -1 }
    assert_raises(ArgumentError) { area.numero_camas = 'tres' }
    assert_equal 2, area.numero_camas
  end

  # Comprueba que no se pueden reducir las camas por debajo de los pacientes.
  def test_numero_camas_no_baja_de_los_pacientes_asignados
    area = Emergencias::Recursos::Triaje.new(numero_camas: 2)
    2.times do |i|
      area.asignar_paciente(
        Emergencias::Paciente.new(identificador: "P-#{i}", nivel_triaje: Emergencias::NIVEL_III)
      )
    end

    assert_raises(ArgumentError) { area.numero_camas = 1 }
    area.numero_camas = 3
    assert_equal 3, area.numero_camas
  end

  # Comprueba que niveles_compatibles= valida los niveles y los protege.
  def test_niveles_compatibles_se_valida
    area = Emergencias::Recursos::Observacion.new

    assert_raises(ArgumentError) { area.niveles_compatibles = [9] }
    assert_raises(ArgumentError) { area.niveles_compatibles = Emergencias::NIVEL_III }

    area.niveles_compatibles = [Emergencias::NIVEL_III]
    assert_predicate area.niveles_compatibles, :frozen?
  end
end
