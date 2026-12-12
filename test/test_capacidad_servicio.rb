# frozen_string_literal: true

require_relative 'test_helper'

# Pruebas del uso de los indicadores en ServicioUrgencias.
#
# Comprueba la admisión de pacientes en áreas, el informe de capacidad,
# las alertas y la dotación mínima de los vehículos que usa la cobertura.
class TestCapacidadServicio < Minitest::Test
  include Emergencias

  # Prepara un servicio con un triaje de dos camas, personal y un SVB.
  #
  # @return [void]
  def setup
    @servicio = ServicioUrgencias.new
    @area = Recursos::Triaje.new(identificador: 'TRI-1', numero_camas: 2)
    @servicio.registrar_recurso(@area)
    @servicio.registrar_recurso(Recursos::MedicoUrgencias.new(identificador: 'MED-1'))
    @servicio.registrar_recurso(Recursos::Enfermero.new(identificador: 'ENF-1'))
    @servicio.registrar_recurso(Recursos::TES.new(identificador: 'TES-1'))
    @servicio.registrar_recurso(Recursos::AmbulanciaSVB.new(identificador: 'SVB-1'))
  end

  # Crea un paciente de nivel SET IV.
  #
  # @param identificador [String] identificador del paciente.
  # @param nivel [Integer] nivel de triaje.
  # @return [Paciente] paciente creado.
  def paciente(identificador, nivel = NIVEL_IV)
    Paciente.new(identificador: identificador, nivel_triaje: nivel)
  end

  # Dotación mínima de los vehículos.

  # Comprueba los roles mínimos de cada tipo de vehículo.
  #
  # @return [void]
  def test_roles_minimos_de_cada_vehiculo
    assert_equal [], Recursos::VehiculoEmergencia.roles_minimos
    assert_equal [Recursos::TES], Recursos::AmbulanciaSVB.roles_minimos
    assert_equal [Recursos::MedicoUrgencias, Recursos::Enfermero, Recursos::TES],
                 Recursos::AmbulanciaSVA.roles_minimos
    assert_equal [Recursos::MedicoUrgencias, Recursos::Enfermero],
                 Recursos::VehiculoIntervencionRapida.roles_minimos
    assert_equal [Recursos::MedicoUrgencias, Recursos::Enfermero, Recursos::Piloto],
                 Recursos::HelicopteroMedicalizado.roles_minimos
  end

  # Comprueba que la validación de tripulación usa los roles mínimos.
  #
  # @return [void]
  def test_la_validacion_de_tripulacion_usa_roles_minimos
    Recursos::AmbulanciaSVA.roles_minimos.each do |rol|
      incompleta = [Recursos::MedicoUrgencias.new, Recursos::Enfermero.new,
                    Recursos::TES.new].reject { |miembro| miembro.is_a?(rol) }

      assert_raises(ArgumentError) do
        Recursos::AmbulanciaSVA.new(tripulacion: incompleta)
      end
    end
  end

  # Admisión de pacientes.

  # Comprueba que admitir asigna el paciente al área y sube la presión.
  #
  # @return [void]
  def test_admitir_paciente_lo_asigna_a_un_area
    area = @servicio.admitir_paciente(paciente('P-1'))

    assert_same @area, area
    assert_equal 1, @area.pacientes_asignados.length
    assert_equal 1, @servicio.each_paciente.count
    assert_in_delta 1.0, @servicio.indicador_presion_asistencial
  end

  # Comprueba que sin área compatible el paciente queda en espera.
  #
  # @return [void]
  def test_admitir_paciente_sin_area_compatible_lo_deja_en_espera
    area = @servicio.admitir_paciente(paciente('P-1', NIVEL_I))

    assert_nil area
    assert_equal 1, @servicio.each_paciente.count
    assert_equal 0.0, @servicio.indicador_presion_asistencial
  end

  # Comprueba que admitir rechaza un paciente repetido.
  #
  # @return [void]
  def test_admitir_paciente_rechaza_duplicados
    @servicio.admitir_paciente(paciente('P-1'))

    assert_raises(ArgumentError) { @servicio.admitir_paciente(paciente('P-1')) }
  end

  # Informe y alertas de capacidad.

  # Comprueba que el informe reúne los tres indicadores.
  #
  # @return [void]
  def test_informe_capacidad_reune_los_indicadores
    informe = @servicio.informe_capacidad

    assert_equal %i[personal_por_cama cobertura_vehiculos presion_asistencial],
                 informe.keys
    assert_in_delta 1.0, informe[:personal_por_cama]
    assert_in_delta 1.0, informe[:cobertura_vehiculos]
    assert_in_delta 0.0, informe[:presion_asistencial]
  end

  # Comprueba que el informe aplica la ponderación recibida.
  #
  # @return [void]
  def test_informe_capacidad_aplica_ponderacion
    informe = @servicio.informe_capacidad(ponderacion: ->(_area) { 4.0 })

    assert_in_delta 0.25, informe[:personal_por_cama]
  end

  # Comprueba que un servicio holgado no tiene alertas.
  #
  # @return [void]
  def test_sin_alertas_cuando_la_capacidad_es_adecuada
    assert_empty @servicio.alertas_capacidad
    assert @servicio.capacidad_adecuada?
  end

  # Comprueba la alerta de saturación al llenarse las camas.
  #
  # @return [void]
  def test_alerta_de_saturacion_asistencial
    @servicio.admitir_paciente(paciente('P-1'))
    @servicio.admitir_paciente(paciente('P-2'))

    assert_equal [:saturacion_asistencial], @servicio.alertas_capacidad
    refute @servicio.capacidad_adecuada?
  end

  # Comprueba la alerta por personal insuficiente en otro turno.
  #
  # @return [void]
  def test_alerta_de_personal_insuficiente_en_otro_turno
    alertas = @servicio.alertas_capacidad(turno: :noche)

    assert_includes alertas, :personal_insuficiente
    assert_includes alertas, :vehiculos_sin_cobertura
  end

  # Comprueba que los umbrales recibidos se capturan en la evaluación.
  #
  # @return [void]
  def test_alertas_con_umbrales_propios
    exigentes = Emergencias::ServicioUrgencias::UMBRALES_CAPACIDAD
                .merge(personal_por_cama: 2.0)

    assert_equal [:personal_insuficiente],
                 @servicio.alertas_capacidad(umbrales: exigentes)
  end

  # Comprueba que se propagan los errores de turno no válido.
  #
  # @return [void]
  def test_alertas_rechazan_turno_invalido
    assert_raises(ArgumentError) { @servicio.alertas_capacidad(turno: :madrugada) }
  end
end
