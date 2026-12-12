# frozen_string_literal: true

require_relative 'test_helper'

# Pruebas del polimorfismo de to_s en los recursos.
#
# La misma operación, to_s, ofrece información distinta según el tipo
# de recurso: áreas, personal y vehículos añaden sus propios atributos.
class TestRepresentacionRecursos < Minitest::Test
  include Emergencias

  # Comprueba que el área muestra camas, niveles y pacientes.
  #
  # @return [void]
  def test_to_s_del_area
    area = Recursos::Reanimacion.new(identificador: 'REA-1', numero_camas: 3)
    area.asignar_paciente(Paciente.new(identificador: 'P-1', nivel_triaje: NIVEL_I))

    assert_includes area.to_s, 'Camas: 3'
    assert_includes area.to_s, 'Niveles SET: 1'
    assert_includes area.to_s, 'Pacientes asignados: 1'
  end

  # Comprueba que el personal muestra turno y especialidad.
  #
  # @return [void]
  def test_to_s_del_personal
    medico = Recursos::MedicoUrgencias.new(identificador: 'MED-1', turno: :tarde)
    sin_especialidad = Recursos::Personal.new(identificador: 'PE-1')

    assert_includes medico.to_s, 'Turno: tarde'
    assert_includes medico.to_s, 'Especialidad: Medicina de urgencias'
    assert_includes sin_especialidad.to_s, 'sin especificar'
  end

  # Comprueba que el vehículo muestra base y tripulación.
  #
  # @return [void]
  def test_to_s_del_vehiculo
    vehiculo = Recursos::AmbulanciaSVB.new(
      identificador: 'SVB-1', base_operaciones: 'Base Norte',
      tripulacion: [Recursos::TES.new(nombre: 'Ana TES')]
    )

    assert_includes vehiculo.to_s, 'Base: Base Norte'
    assert_includes vehiculo.to_s, 'Tripulación: Ana TES'
  end

  # Comprueba que cada tipo responde distinto a la misma llamada.
  #
  # @return [void]
  def test_mismo_mensaje_distinta_respuesta
    area, personal, vehiculo = [Recursos::Triaje.new, Recursos::Enfermero.new,
                                Recursos::AmbulanciaSVB.new].map(&:to_s)

    assert_includes area, 'Camas:'
    assert_includes personal, 'Turno:'
    assert_includes vehiculo, 'Base:'
    refute_includes personal, 'Camas:'
    refute_includes vehiculo, 'Turno:'
  end
end
