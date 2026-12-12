# frozen_string_literal: true

require_relative 'test_helper'

# Pruebas de los contadores y de la asignación de pacientes a áreas.
#
# Comprueba el número de recursos y pacientes del servicio y que un
# paciente solo se asigna a un área registrada, compatible y sin repetir.
class TestAsignacionServicio < Minitest::Test
  include Emergencias

  # Prepara un servicio con una reanimación y una consulta rápida.
  #
  # @return [void]
  def setup
    @servicio = ServicioUrgencias.new
    @reanimacion = Recursos::Reanimacion.new(identificador: 'REA-1', numero_camas: 1)
    @consulta = Recursos::ConsultaRapida.new(identificador: 'CR-1', numero_camas: 2)
    @servicio.registrar_recurso(@reanimacion)
    @servicio.registrar_recurso(@consulta)
    @grave = Paciente.new(identificador: 'P-1', nivel_triaje: NIVEL_I)
    @leve = Paciente.new(identificador: 'P-2', nivel_triaje: NIVEL_V)
  end

  # Contadores.

  # Comprueba que un servicio nuevo no tiene recursos ni pacientes.
  #
  # @return [void]
  def test_contadores_de_un_servicio_vacio
    vacio = ServicioUrgencias.new

    assert_equal [0, 0, 0, 0], [vacio.numero_areas, vacio.numero_personal,
                                vacio.numero_vehiculos, vacio.numero_pacientes]
  end

  # Comprueba que los contadores reflejan lo registrado.
  #
  # @return [void]
  def test_contadores_reflejan_lo_registrado
    @servicio.registrar_recurso(Recursos::Enfermero.new(identificador: 'ENF-1'))
    @servicio.registrar_recurso(Recursos::AmbulanciaSVB.new(identificador: 'SVB-1'))
    @servicio.registrar_paciente(@grave)

    assert_equal 2, @servicio.numero_areas
    assert_equal 1, @servicio.numero_personal
    assert_equal 1, @servicio.numero_vehiculos
    assert_equal 1, @servicio.numero_pacientes
  end

  # Asignación.

  # Comprueba la asignación correcta de un paciente registrado.
  #
  # @return [void]
  def test_asignar_paciente_a_area_compatible
    @servicio.registrar_paciente(@grave)

    assert_same @grave, @servicio.asignar_paciente(@grave, @reanimacion)
    assert_includes @reanimacion.pacientes_asignados, @grave
  end

  # Comprueba que el paciente debe estar registrado.
  #
  # @return [void]
  def test_asignar_paciente_no_registrado
    assert_raises(ArgumentError) { @servicio.asignar_paciente(@grave, @reanimacion) }
  end

  # Comprueba que el área debe estar registrada en el servicio.
  #
  # @return [void]
  def test_asignar_a_area_no_registrada
    @servicio.registrar_paciente(@grave)
    ajena = Recursos::Reanimacion.new(identificador: 'REA-9')

    assert_raises(ArgumentError) { @servicio.asignar_paciente(@grave, ajena) }
  end

  # Comprueba que el área debe ser compatible con el nivel de triaje.
  #
  # @return [void]
  def test_asignar_a_area_incompatible
    @servicio.registrar_paciente(@leve)

    assert_raises(ArgumentError) { @servicio.asignar_paciente(@leve, @reanimacion) }
  end

  # Comprueba que un paciente no puede estar en dos áreas.
  #
  # @return [void]
  def test_asignar_paciente_ya_asignado_a_otra_area
    otra = Recursos::Reanimacion.new(identificador: 'REA-2')
    @servicio.registrar_recurso(otra)
    @servicio.registrar_paciente(@grave)
    @servicio.asignar_paciente(@grave, @reanimacion)

    assert_raises(ArgumentError) { @servicio.asignar_paciente(@grave, otra) }
  end

  # Comprueba que el área rechaza al mismo paciente dos veces.
  #
  # @return [void]
  def test_area_rechaza_paciente_repetido
    @consulta.asignar_paciente(@leve)

    error = assert_raises(ArgumentError) { @consulta.asignar_paciente(@leve) }
    assert_match(/ya está asignado/, error.message)
    assert_equal 1, @consulta.pacientes_asignados.length
  end
end
