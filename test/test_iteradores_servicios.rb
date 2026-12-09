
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
end
