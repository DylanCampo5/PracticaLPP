# frozen_string_literal: true

require_relative 'test_helper'

class TestServicioEmergencias < Minitest::Test
  def setup
    @servicio = Emergencias::ServicioEmergencias.new

    @area = Emergencias::Recursos::Reanimacion.new
    @personal = Emergencias::Recursos::MedicoUrgencias.new
    @vehiculo = Emergencias::Recursos::AmbulanciaSVA.new

    @paciente = Emergencias::Paciente.new(
      nombre: 'Ana López',
      identificador: 'P-001',
      nivel_triaje: Emergencias::NIVEL_I
    )
  end

  def test_inicializacion
    assert_empty @servicio.areas_atencion
    assert_empty @servicio.personal
    assert_empty @servicio.vehiculos
    assert_empty @servicio.pacientes
  end

  def test_registrar_area
    assert_same @area, @servicio.registrar_area(@area)
    assert_includes @servicio.areas_atencion, @area
  end

  def test_registrar_personal
    assert_same @personal, @servicio.registrar_personal(@personal)
    assert_includes @servicio.personal, @personal
  end

  def test_registrar_vehiculo
    assert_same @vehiculo, @servicio.registrar_vehiculo(@vehiculo)
    assert_includes @servicio.vehiculos, @vehiculo
  end

  def test_registrar_paciente
    assert_same @paciente, @servicio.registrar_paciente(@paciente)
    assert_includes @servicio.pacientes, @paciente
  end

  def test_no_registra_areas_duplicadas
    @servicio.registrar_area(@area)
    @servicio.registrar_area(@area)

    assert_equal 1, @servicio.numero_areas
  end

  def test_no_registra_personal_duplicado
    @servicio.registrar_personal(@personal)
    @servicio.registrar_personal(@personal)

    assert_equal 1, @servicio.numero_personal
  end

  def test_no_registra_vehiculos_duplicados
    @servicio.registrar_vehiculo(@vehiculo)
    @servicio.registrar_vehiculo(@vehiculo)

    assert_equal 1, @servicio.numero_vehiculos
  end

  def test_no_registra_pacientes_duplicados
    @servicio.registrar_paciente(@paciente)
    @servicio.registrar_paciente(@paciente)

    assert_equal 1, @servicio.numero_pacientes
  end

  def test_rechaza_area_de_tipo_incorrecto
    assert_raises(ArgumentError) do
      @servicio.registrar_area(@personal)
    end
  end

  def test_rechaza_personal_de_tipo_incorrecto
    assert_raises(ArgumentError) do
      @servicio.registrar_personal(@area)
    end
  end

  def test_rechaza_vehiculo_de_tipo_incorrecto
    assert_raises(ArgumentError) do
      @servicio.registrar_vehiculo(@personal)
    end
  end

  def test_rechaza_paciente_de_tipo_incorrecto
    assert_raises(ArgumentError) do
      @servicio.registrar_paciente(@area)
    end
  end

  def test_contadores
    @servicio.registrar_area(@area)
    @servicio.registrar_personal(@personal)
    @servicio.registrar_vehiculo(@vehiculo)
    @servicio.registrar_paciente(@paciente)

    assert_equal 1, @servicio.numero_areas
    assert_equal 1, @servicio.numero_personal
    assert_equal 1, @servicio.numero_vehiculos
    assert_equal 1, @servicio.numero_pacientes
  end

  def test_asignar_paciente_a_area_registrada_y_compatible
    @servicio.registrar_area(@area)
    @servicio.registrar_paciente(@paciente)

    assert_same @paciente, @servicio.asignar_paciente(@paciente, @area)
    assert_includes @area.pacientes_asignados, @paciente
  end

  def test_rechaza_paciente_no_registrado
    @servicio.registrar_area(@area)

    assert_raises(ArgumentError) do
      @servicio.asignar_paciente(@paciente, @area)
    end
  end

  def test_rechaza_area_no_registrada
    @servicio.registrar_paciente(@paciente)

    assert_raises(ArgumentError) do
      @servicio.asignar_paciente(@paciente, @area)
    end
  end

  def test_rechaza_area_incompatible_con_nivel_de_triaje
    consulta = Emergencias::Recursos::ConsultaRapida.new

    @servicio.registrar_area(consulta)
    @servicio.registrar_paciente(@paciente)

    assert_raises(ArgumentError) do
      @servicio.asignar_paciente(@paciente, consulta)
    end
  end

  def test_rechaza_asignacion_a_una_segunda_area
    otra_area = Emergencias::Recursos::Reanimacion.new(
      identificador: 'RE-2'
    )

    @servicio.registrar_area(@area)
    @servicio.registrar_area(otra_area)
    @servicio.registrar_paciente(@paciente)

    @servicio.asignar_paciente(@paciente, @area)

    assert_raises(ArgumentError) do
      @servicio.asignar_paciente(@paciente, otra_area)
    end
  end

  def test_rechaza_asignacion_si_no_hay_camas_disponibles
    area = Emergencias::Recursos::Reanimacion.new(numero_camas: 1)

    paciente_dos = Emergencias::Paciente.new(
      identificador: 'P-002',
      nivel_triaje: Emergencias::NIVEL_I
    )

    @servicio.registrar_area(area)
    @servicio.registrar_paciente(@paciente)
    @servicio.registrar_paciente(paciente_dos)

    @servicio.asignar_paciente(@paciente, area)

    assert_raises(ArgumentError) do
      @servicio.asignar_paciente(paciente_dos, area)
    end
  end

  def test_contadores_se_actualizan_con_varios_recursos
    @servicio.registrar_area(@area)
    @servicio.registrar_area(
      Emergencias::Recursos::ConsultaRapida.new
    )

    @servicio.registrar_personal(@personal)
    @servicio.registrar_personal(
      Emergencias::Recursos::Enfermero.new
    )

    @servicio.registrar_vehiculo(@vehiculo)
    @servicio.registrar_vehiculo(
      Emergencias::Recursos::AmbulanciaSVB.new
    )

    @servicio.registrar_paciente(@paciente)
    @servicio.registrar_paciente(
      Emergencias::Paciente.new(identificador: 'P-002')
    )

    assert_equal 2, @servicio.numero_areas
    assert_equal 2, @servicio.numero_personal
    assert_equal 2, @servicio.numero_vehiculos
    assert_equal 2, @servicio.numero_pacientes
  end
end
