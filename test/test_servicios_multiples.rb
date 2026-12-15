# frozen_string_literal: true

require_relative 'test_helper'

# Pruebas con más de un ServicioUrgencias.
#
# El setup crea dos servicios para poder compararlos, comprobar que son
# independientes y combinarlos con total_recursos y fusionar.
class TestServiciosMultiples < Minitest::Test
  # Prepara dos servicios con recursos distintos y un área compartida.
  #
  # El servicio A tiene dos áreas (2 y 4 camas), un médico y un paciente.
  # El servicio B tiene el área compartida (4 camas), otra de 3 camas y un
  # enfermero, sin pacientes.
  #
  # @return [void]
  def setup
    @compartida = Emergencias::Recursos::Observacion.new(identificador: 'OBS-1', numero_camas: 4)
    @pequena = Emergencias::Recursos::Triaje.new(identificador: 'TRI-1', numero_camas: 2)
    @mediana = Emergencias::Recursos::Triaje.new(identificador: 'TRI-2', numero_camas: 3)
    @medico = Emergencias::Recursos::MedicoUrgencias.new(identificador: 'MED-1', turno: :manana)
    @enfermero = Emergencias::Recursos::Enfermero.new(identificador: 'ENF-1', turno: :manana)
    @paciente = Emergencias::Paciente.new(identificador: 'PAC-1')

    @servicio_a = Emergencias::ServicioUrgencias.new(nombre: 'Servicio A', identificador: 1)
    [@pequena, @compartida, @medico].each { |recurso| @servicio_a.registrar_recurso(recurso) }
    @servicio_a.registrar_paciente(@paciente)

    @servicio_b = Emergencias::ServicioUrgencias.new(nombre: 'Servicio B', identificador: 2)
    [@compartida, @mediana, @enfermero].each { |recurso| @servicio_b.registrar_recurso(recurso) }
  end

  # Comprueba que los dos servicios son objetos distintos.
  def test_los_servicios_son_objetos_distintos
    refute_same @servicio_a, @servicio_b
    refute_equal @servicio_a, @servicio_b
    assert_equal @servicio_a.class, @servicio_b.class
  end

  # Comprueba que dos servicios con los mismos datos tampoco son iguales.
  def test_dos_servicios_con_los_mismos_datos_no_son_iguales
    copia = Emergencias::ServicioUrgencias.new(nombre: 'Servicio A', identificador: 1)

    refute_equal @servicio_a, copia
    assert_equal @servicio_a.nombre, copia.nombre
  end

  # Comprueba que registrar en un servicio no modifica el otro.
  def test_los_servicios_son_independientes
    antes = @servicio_b.numero_pacientes

    @servicio_a.registrar_paciente(Emergencias::Paciente.new(identificador: 'PAC-2'))

    assert_equal 2, @servicio_a.numero_pacientes
    assert_equal antes, @servicio_b.numero_pacientes
    assert_equal 0, @servicio_b.numero_pacientes
  end

  # Comprueba que el recurso compartido es el mismo objeto en ambos.
  def test_un_recurso_compartido_es_el_mismo_en_ambos_servicios
    en_a = @servicio_a.areas.find { |area| area.identificador == 'OBS-1' }
    en_b = @servicio_b.areas.find { |area| area.identificador == 'OBS-1' }

    assert_same en_a, en_b
    assert_equal en_a, en_b
  end

  # Comprueba que se pueden comparar los servicios por su tamaño.
  def test_comparar_servicios_por_numero_de_recursos
    servicios = [@servicio_a, @servicio_b]

    assert_equal 3, @servicio_a.count
    assert_equal 3, @servicio_b.count
    assert_same @servicio_a, servicios.max_by(&:numero_pacientes)
    assert_same @servicio_b, servicios.min_by(&:numero_pacientes)
    assert_equal [@servicio_b, @servicio_a], servicios.sort_by(&:numero_pacientes)
  end

  # Comprueba el área con más camas entre los dos servicios.
  def test_area_con_mas_camas_entre_los_dos_servicios
    areas = [@servicio_a, @servicio_b].flat_map { |servicio| servicio.each_area.to_a }

    assert_same @compartida, areas.max_by(&:numero_camas)
    assert_equal 4, areas.map(&:numero_camas).max
    assert_equal [2, 4, 4, 3], areas.map(&:numero_camas)
  end

  # Comprueba el indicador de personal por cama de cada servicio.
  def test_personal_por_cama_de_cada_servicio
    assert_in_delta 1.0 / 6.0, @servicio_a.indicador_personal_por_cama(turno: :manana), 0.0001
    assert_in_delta 1.0 / 7.0, @servicio_b.indicador_personal_por_cama(turno: :manana), 0.0001
    assert_operator @servicio_a.indicador_personal_por_cama,
                    :>, @servicio_b.indicador_personal_por_cama
  end

  # Comprueba el total de recursos de un tipo en varios servicios.
  def test_total_recursos_de_los_dos_servicios
    servicios = [@servicio_a, @servicio_b]

    assert_equal 4, Emergencias::ServicioUrgencias.total_recursos(
      servicios, Emergencias::Recursos::AreaAtencion
    )
    assert_equal 2, Emergencias::ServicioUrgencias.total_recursos(
      servicios, Emergencias::Recursos::Personal
    )
  end

  # Comprueba que la fusión no duplica el recurso compartido.
  def test_fusionar_dos_servicios_sin_duplicar_el_recurso_compartido
    fusion = Emergencias::ServicioUrgencias.fusionar(@servicio_a, @servicio_b)

    assert_equal 3, fusion.numero_areas
    assert_equal 2, fusion.numero_personal
    assert_equal 1, fusion.numero_pacientes
    assert_equal 1, fusion.count { |recurso| recurso.identificador == 'OBS-1' }
  end

  # Comprueba que any?, min y max funcionan sobre la fusión.
  def test_any_min_y_max_sobre_la_fusion
    fusion = Emergencias::ServicioUrgencias.fusionar(@servicio_a, @servicio_b)

    assert fusion.any?
    assert_same @enfermero, fusion.min
    assert_equal 'TRI-2', fusion.max.identificador
    assert_equal 4, fusion.each_area.map(&:numero_camas).max
  end

  # Comprueba que la fusión no modifica los servicios originales.
  def test_fusionar_no_modifica_los_servicios_originales
    Emergencias::ServicioUrgencias.fusionar(@servicio_a, @servicio_b)

    assert_equal 2, @servicio_a.numero_areas
    assert_equal 2, @servicio_b.numero_areas
    assert_equal 1, @servicio_a.numero_personal
    assert_equal 1, @servicio_b.numero_personal
  end
end
