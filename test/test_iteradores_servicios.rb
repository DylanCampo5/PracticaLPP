
# frozen_string_literal: true

require_relative 'test_helper'

# Pruebas de los iteradores de ServicioUrgencias.
#
# Comprueba que los iteradores permiten recorrer las colecciones
# de recursos y pacientes, tanto mediante bloques como mediante
# enumeradores. También valida la integración con Enumerable.
class TestIteradoresServicio < Minitest::Test
  # Prepara un servicio con un área, un profesional, un vehículo
  # y un paciente para utilizar en las pruebas.
  #
  # @return [void]
  def setup
    @servicio = Emergencias::ServicioUrgencias.new

    @area = Emergencias::Recursos::Triaje.new(
      identificador: 'TRI-1',
      numero_camas: 4
    )

    @medico = Emergencias::Recursos::MedicoUrgencias.new(
      identificador: 'MED-1',
      turno: :manana
    )

    @vehiculo = Emergencias::Recursos::AmbulanciaSVB.new(
      identificador: 'SVB-1'
    )

    @paciente = Emergencias::Paciente.new(
      identificador: 'PAC-1'
    )

    @servicio.registrar_recurso(@area)
    @servicio.registrar_recurso(@medico)
    @servicio.registrar_recurso(@vehiculo)
    @servicio.registrar_paciente(@paciente)
  end

  # Comprueba que each devuelve un Enumerator cuando no recibe bloque.
  #
  # @return [void]
  def test_each_devuelve_enumerador_sin_bloque
    resultado = @servicio.each

    assert_instance_of Enumerator, resultado
    assert_equal [@area, @medico, @vehiculo], resultado.to_a
  end

  # Comprueba que each devuelve el propio servicio cuando recibe bloque.
  #
  # @return [void]
  def test_each_devuelve_el_servicio_con_bloque
    resultado = @servicio.each { |_recurso| nil }

    assert_same @servicio, resultado
  end

  # Comprueba que each_area recorre las áreas registradas.
  #
  # @return [void]
  def test_each_area
    assert_equal [@area], @servicio.each_area.to_a
  end

  # Comprueba que each_area devuelve el servicio cuando recibe bloque.
  #
  # @return [void]
  def test_each_area_devuelve_el_servicio_con_bloque
    resultado = @servicio.each_area { |_area| nil }

    assert_same @servicio, resultado
  end

  # Comprueba que each_personal recorre el personal registrado.
  #
  # @return [void]
  def test_each_personal
    assert_equal [@medico], @servicio.each_personal.to_a
  end

  # Comprueba que each_personal devuelve el servicio cuando recibe bloque.
  #
  # @return [void]
  def test_each_personal_devuelve_el_servicio_con_bloque
    resultado = @servicio.each_personal { |_miembro| nil }

    assert_same @servicio, resultado
  end

  # Comprueba que each_vehiculo recorre los vehículos registrados.
  #
  # @return [void]
  def test_each_vehiculo
    assert_equal [@vehiculo], @servicio.each_vehiculo.to_a
  end

  # Comprueba que each_vehiculo devuelve el servicio cuando recibe bloque.
  #
  # @return [void]
  def test_each_vehiculo_devuelve_el_servicio_con_bloque
    resultado = @servicio.each_vehiculo { |_vehiculo| nil }

    assert_same @servicio, resultado
  end

  # Comprueba que each_paciente recorre los pacientes registrados.
  #
  # @return [void]
  def test_each_paciente
    assert_equal [@paciente], @servicio.each_paciente.to_a
  end

  # Comprueba que each_paciente devuelve el servicio cuando recibe bloque.
  #
  # @return [void]
  def test_each_paciente_devuelve_el_servicio_con_bloque
    resultado = @servicio.each_paciente { |_paciente| nil }

    assert_same @servicio, resultado
  end

  # Comprueba que each permite utilizar métodos de Enumerable.
  #
  # @return [void]
  def test_each_permite_utilizar_metodos_de_enumerable
    assert_equal 3, @servicio.count
    assert_equal [@area, @medico], @servicio.take(2)
    assert_equal @medico, @servicio.find { |recurso| recurso == @medico }
  end

  # Comprueba que each permite transformar los recursos registrados.
  #
  # @return [void]
  def test_each_puede_transformar_recursos
    identificadores = @servicio.map(&:identificador)

    assert_equal %w[TRI-1 MED-1 SVB-1], identificadores
  end

  # Comprueba que los iteradores funcionan con colecciones vacías.
  #
  # @return [void]
  def test_iteradores_de_colecciones_vacias
    servicio_vacio = Emergencias::ServicioUrgencias.new

    assert_empty servicio_vacio.each.to_a
    assert_empty servicio_vacio.each_area.to_a
    assert_empty servicio_vacio.each_personal.to_a
    assert_empty servicio_vacio.each_vehiculo.to_a
    assert_empty servicio_vacio.each_paciente.to_a
  end

  # Comprueba any? sobre los recursos, con y sin bloque.
  def test_any_sobre_los_recursos
    assert @servicio.any?
    assert(@servicio.any? { |recurso| recurso.is_a?(Emergencias::Recursos::AreaAtencion) })
    refute(@servicio.any? { |recurso| recurso.estado == :ocupado })
  end

  # Comprueba any? en un servicio vacío y none? como su contrario.
  def test_any_en_un_servicio_vacio
    vacio = Emergencias::ServicioUrgencias.new

    refute vacio.any?
    assert vacio.none?
    refute vacio.each_paciente.any?
  end

  # Comprueba any? sobre los pacientes registrados.
  def test_any_sobre_los_pacientes
    assert @servicio.each_paciente.any?
    assert(@servicio.each_paciente.any? { |paciente| paciente.identificador == 'PAC-1' })
    refute(@servicio.each_paciente.any? { |paciente| paciente.identificador == 'PAC-9' })
  end

  # Comprueba min y max de los recursos, que se ordenan por identificador.
  def test_min_y_max_de_los_recursos
    assert_same @medico, @servicio.min
    assert_same @area, @servicio.max
    assert_equal [@medico, @area], @servicio.minmax
  end

  # Comprueba min, max y sort con identificadores de distinto tipo.
  def test_min_y_max_con_identificadores_de_distinto_tipo
    numerica = Emergencias::Recursos::Observacion.new(identificador: 5000)
    @servicio.registrar_recurso(numerica)

    assert_same numerica, @servicio.min
    assert_same @area, @servicio.max
    assert_equal [numerica, @medico, @vehiculo, @area], @servicio.sort
  end

  # Comprueba min_by y max_by sobre un atributo de los recursos.
  def test_min_by_y_max_by_de_los_recursos
    assert_same @area, @servicio.each_area.max_by(&:numero_camas)
    assert_same @medico, @servicio.min_by(&:identificador)
  end

  # Comprueba el área con más camas: devuelve el área, no el número.
  def test_area_con_el_maximo_de_camas
    grande = Emergencias::Recursos::Observacion.new(identificador: 'OBS-1', numero_camas: 9)
    @servicio.registrar_recurso(grande)

    assert_same grande, @servicio.each_area.max_by(&:numero_camas)
    assert_same @area, @servicio.each_area.min_by(&:numero_camas)
  end

  # Comprueba el máximo número de camas: devuelve un número.
  def test_maximo_numero_de_camas
    @servicio.registrar_recurso(
      Emergencias::Recursos::Observacion.new(identificador: 'OBS-1', numero_camas: 9)
    )

    assert_equal 9, @servicio.each_area.map(&:numero_camas).max
    assert_equal 4, @servicio.each_area.map(&:numero_camas).min
    assert_equal 13, @servicio.each_area.sum(&:numero_camas)
  end

  # Comprueba min y max de los pacientes, que se ordenan por prioridad.
  def test_min_y_max_de_los_pacientes
    urgente = Emergencias::Paciente.new(identificador: 'PAC-2', nivel_triaje: Emergencias::NIVEL_I)
    medio = Emergencias::Paciente.new(identificador: 'PAC-3', nivel_triaje: Emergencias::NIVEL_III)
    @servicio.registrar_paciente(urgente)
    @servicio.registrar_paciente(medio)

    assert_same urgente, @servicio.each_paciente.min
    assert_same @paciente, @servicio.each_paciente.max
    assert_equal [urgente, medio, @paciente], @servicio.each_paciente.sort
  end
end
