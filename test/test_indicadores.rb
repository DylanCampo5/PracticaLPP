
# frozen_string_literal: true

require_relative 'test_helper'

# Pruebas de los indicadores funcionales de ServicioUrgencias.
#
# Comprueba el cálculo del personal asistencial por cama,
# la cobertura de vehículos, la presión asistencial y la
# composición de funciones mediante clausuras.
class TestIndicadores < Minitest::Test
  # Prepara un servicio de urgencias vacío para cada prueba.
  #
  # @return [void]
  def setup
    @servicio = Emergencias::ServicioUrgencias.new
  end

  # Registra un miembro del personal en el servicio.
  #
  # @param tipo [Class] clase del profesional que se desea crear.
  # @param identificador [String] identificador del profesional.
  # @param turno [Symbol] turno de trabajo del profesional.
  # @return [Recursos::Personal] profesional registrado.
  def registrar_personal(tipo, identificador, turno: :manana)
    miembro = tipo.new(
      identificador: identificador,
      turno: turno
    )
    @servicio.registrar_recurso(miembro)
    miembro
  end

  # Registra un área de atención en el servicio.
  #
  # @param tipo [Class] clase del área que se desea crear.
  # @param identificador [String] identificador del área.
  # @param camas [Integer] número de camas del área.
  # @return [Recursos::AreaAtencion] área registrada.
  def registrar_area(tipo, identificador, camas:)
    area = tipo.new(
      identificador: identificador,
      numero_camas: camas
    )
    @servicio.registrar_recurso(area)
    area
  end

  # Indicador de personal asistencial por cama.

  # Comprueba que se cuenta el personal asistencial y se excluyen otros roles.
  #
  # @return [void]
  def test_indicador_personal_por_cama_cuenta_personal_asistencial
    registrar_personal(Emergencias::Recursos::MedicoUrgencias, 'MED-1')
    registrar_personal(Emergencias::Recursos::Enfermero, 'ENF-1')
    registrar_personal(Emergencias::Recursos::TCAE, 'TCAE-1')
    registrar_personal(Emergencias::Recursos::TES, 'TES-1')

    registrar_area(
      Emergencias::Recursos::Triaje,
      'TRI-1',
      camas: 3
    )

    resultado = @servicio.indicador_personal_por_cama

    assert_in_delta 1.0, resultado, 0.001
  end

  # Comprueba que el indicador filtra al personal por turno.
  #
  # @return [void]
  def test_indicador_personal_por_cama_filtra_por_turno
    registrar_personal(
      Emergencias::Recursos::MedicoUrgencias,
      'MED-1',
      turno: :manana
    )

    registrar_personal(
      Emergencias::Recursos::Enfermero,
      'ENF-1',
      turno: :noche
    )

    registrar_area(
      Emergencias::Recursos::Triaje,
      'TRI-1',
      camas: 2
    )

    resultado = @servicio.indicador_personal_por_cama(turno: :manana)

    assert_in_delta 0.5, resultado, 0.001
  end

  # Comprueba que el indicador admite una función de ponderación.
  #
  # La lambda utiliza el tipo de área para determinar su peso.
  #
  # @return [void]
  def test_indicador_personal_por_cama_admite_ponderacion
    registrar_personal(Emergencias::Recursos::MedicoUrgencias, 'MED-1')
    registrar_personal(Emergencias::Recursos::Enfermero, 'ENF-1')

    registrar_area(
      Emergencias::Recursos::Triaje,
      'TRI-1',
      camas: 2
    )

    ponderacion = lambda do |area|
      area.is_a?(Emergencias::Recursos::Triaje) ? 2.0 : 1.0
    end

    resultado = @servicio.indicador_personal_por_cama(
      ponderacion: ponderacion
    )

    assert_in_delta 0.5, resultado, 0.001
  end

  # Comprueba que el indicador devuelve cero cuando no existen camas.
  #
  # @return [void]
  def test_indicador_personal_por_cama_devuelve_cero_sin_camas
    registrar_personal(Emergencias::Recursos::MedicoUrgencias, 'MED-1')

    resultado = @servicio.indicador_personal_por_cama

    assert_equal 0.0, resultado
  end

  # Comprueba que se rechazan los turnos no válidos.
  #
  # @return [void]
  def test_indicador_personal_por_cama_rechaza_turno_invalido
    assert_raises(ArgumentError) do
      @servicio.indicador_personal_por_cama(turno: :invalido)
    end
  end

  # Comprueba que se rechazan ponderaciones que no son funciones.
  #
  # @return [void]
  def test_indicador_personal_por_cama_rechaza_ponderacion_invalida
    assert_raises(ArgumentError) do
      @servicio.indicador_personal_por_cama(ponderacion: 10)
    end
  end

  # Comprueba que se rechazan ponderaciones no positivas.
  #
  # @return [void]
  def test_indicador_personal_por_cama_rechaza_peso_no_positivo
    registrar_area(
      Emergencias::Recursos::Triaje,
      'TRI-1',
      camas: 2
    )

    assert_raises(ArgumentError) do
      @servicio.indicador_personal_por_cama(
        ponderacion: ->(_area) { 0 }
      )
    end
  end

  # Cobertura de vehículos.

  # Comprueba que la cobertura es completa cuando no hay vehículos.
  #
  # @return [void]
  def test_cobertura_vehiculos_sin_vehiculos_devuelve_uno
    assert_equal 1.0, @servicio.cobertura_vehiculos
  end

  # Comprueba que la cobertura se determina por el rol más limitante.
  #
  # @return [void]
  def test_cobertura_vehiculos_calcula_el_rol_mas_limitante
    registrar_personal(Emergencias::Recursos::TES, 'TES-1')
    registrar_personal(Emergencias::Recursos::MedicoUrgencias, 'MED-1')
    registrar_personal(Emergencias::Recursos::Enfermero, 'ENF-1')

    vehiculo1 = Emergencias::Recursos::AmbulanciaSVA.new(
      identificador: 'SVA-1'
    )

    vehiculo2 = Emergencias::Recursos::AmbulanciaSVA.new(
      identificador: 'SVA-2'
    )

    @servicio.registrar_recurso(vehiculo1)
    @servicio.registrar_recurso(vehiculo2)

    resultado = @servicio.cobertura_vehiculos

    assert_in_delta 0.5, resultado, 0.001
  end

  # Comprueba que la cobertura nunca supera el valor uno.
  #
  # @return [void]
  def test_cobertura_vehiculos_no_supera_uno
    registrar_personal(Emergencias::Recursos::TES, 'TES-1')
    registrar_personal(Emergencias::Recursos::TES, 'TES-2')
    registrar_personal(Emergencias::Recursos::TES, 'TES-3')

    vehiculo = Emergencias::Recursos::AmbulanciaSVB.new(
      identificador: 'SVB-1'
    )

    @servicio.registrar_recurso(vehiculo)

    assert_equal 1.0, @servicio.cobertura_vehiculos
  end

  # Comprueba que no se cuentan los vehículos que no están disponibles.
  #
  # @return [void]
  def test_cobertura_vehiculos_ignora_vehiculos_no_disponibles
    vehiculo = Emergencias::Recursos::AmbulanciaSVB.new(
      identificador: 'SVB-1'
    )
    vehiculo.estado = :ocupado

    @servicio.registrar_recurso(vehiculo)

    assert_equal 1.0, @servicio.cobertura_vehiculos
  end

  # Comprueba que la cobertura considera únicamente al personal del turno.
  #
  # @return [void]
  def test_cobertura_vehiculos_filtra_personal_por_turno
    registrar_personal(
      Emergencias::Recursos::TES,
      'TES-1',
      turno: :noche
    )

    vehiculo = Emergencias::Recursos::AmbulanciaSVB.new(
      identificador: 'SVB-1'
    )

    @servicio.registrar_recurso(vehiculo)

    assert_equal 0.0, @servicio.cobertura_vehiculos(turno: :manana)
  end

  # Comprueba que se rechazan los turnos no válidos.
  #
  # @return [void]
  def test_cobertura_vehiculos_rechaza_turno_invalido
    assert_raises(ArgumentError) do
      @servicio.cobertura_vehiculos(turno: :invalido)
    end
  end

  # Indicador de presión asistencial.

  # Comprueba que el indicador calcula la ocupación: pacientes
  # asignados entre camas disponibles.
  #
  # @return [void]
  def test_indicador_presion_asistencial_calcula_cociente
    area = registrar_area(
      Emergencias::Recursos::Triaje,
      'TRI-1',
      camas: 4
    )

    paciente1 = Emergencias::Paciente.new(
      identificador: 'PAC-1',
      nivel_triaje: Emergencias::NIVEL_III
    )

    paciente2 = Emergencias::Paciente.new(
      identificador: 'PAC-2',
      nivel_triaje: Emergencias::NIVEL_IV
    )

    area.asignar_paciente(paciente1)
    area.asignar_paciente(paciente2)

    assert_in_delta 0.5, @servicio.indicador_presion_asistencial, 0.001
  end

  # Comprueba que el indicador devuelve cero cuando no hay pacientes.
  #
  # @return [void]
  def test_indicador_presion_asistencial_sin_pacientes
    registrar_area(
      Emergencias::Recursos::Triaje,
      'TRI-1',
      camas: 4
    )

    assert_equal 0.0, @servicio.indicador_presion_asistencial
  end

  # Comprueba que el indicador vale 1.0 cuando todas las camas están
  # ocupadas.
  #
  # @return [void]
  def test_indicador_presion_asistencial_con_todas_las_camas_ocupadas
    area = registrar_area(
      Emergencias::Recursos::Triaje,
      'TRI-1',
      camas: 2
    )

    paciente1 = Emergencias::Paciente.new(
      identificador: 'PAC-1',
      nivel_triaje: Emergencias::NIVEL_III
    )

    paciente2 = Emergencias::Paciente.new(
      identificador: 'PAC-2',
      nivel_triaje: Emergencias::NIVEL_IV
    )

    area.asignar_paciente(paciente1)
    area.asignar_paciente(paciente2)

    assert_in_delta 1.0, @servicio.indicador_presion_asistencial, 0.001
  end

  # Comprueba el comportamiento cuando no hay áreas ni pacientes.
  #
  # @return [void]
  def test_indicador_presion_asistencial_sin_areas
    assert_equal 0.0, @servicio.indicador_presion_asistencial
  end

  # Composición de funciones.

  # Comprueba que se pueden componer dos funciones.
  #
  # @return [void]
  def test_componer_dos_funciones
    duplicar = ->(numero) { numero * 2 }
    incrementar = ->(numero) { numero + 1 }

    composicion = @servicio.componer(duplicar, incrementar)

    assert_equal 8, composicion.call(3)
  end

  # Comprueba que la composición respeta el orden de derecha a izquierda.
  #
  # @return [void]
  def test_componer_respeta_el_orden_de_ejecucion
    restar = ->(numero) { numero - 2 }
    multiplicar = ->(numero) { numero * 3 }

    composicion = @servicio.componer(restar, multiplicar)

    assert_equal 13, composicion.call(5)
  end

  # Comprueba que se pueden componer varias funciones.
  #
  # @return [void]
  def test_componer_varias_funciones
    duplicar = ->(numero) { numero * 2 }
    incrementar = ->(numero) { numero + 1 }
    elevar_al_cuadrado = ->(numero) { numero**2 }

    composicion = @servicio.componer(
      elevar_al_cuadrado,
      incrementar,
      duplicar
    )

    assert_equal 121, composicion.call(5)
  end

  # Comprueba que una composición sin funciones conserva el valor inicial.
  #
  # @return [void]
  def test_componer_sin_funciones
    composicion = @servicio.componer

    assert_equal 10, composicion.call(10)
  end

  # Comprueba que se rechazan elementos que no son funciones.
  #
  # @return [void]
  def test_componer_rechaza_elementos_no_invocables
    assert_raises(ArgumentError) do
      @servicio.componer(10, 'no es una función')
    end
  end

  # Comprueba que una clausura captura una variable del contexto externo.
  #
  # @return [void]
  def test_indicador_personal_por_cama_captura_contexto_en_clausura
    registrar_personal(Emergencias::Recursos::MedicoUrgencias, 'MED-1')

    registrar_area(
      Emergencias::Recursos::Triaje,
      'TRI-1',
      camas: 2
    )

    peso_triaje = 2.0

    ponderacion = lambda do |area|
      area.is_a?(Emergencias::Recursos::Triaje) ? peso_triaje : 1.0
    end

    resultado = @servicio.indicador_personal_por_cama(
      ponderacion: ponderacion
    )

    assert_in_delta 0.25, resultado, 0.001
  end

  # Comprueba que el indicador de presión ignora las áreas no disponibles.
  #
  # @return [void]
  def test_indicador_presion_asistencial_ignora_areas_no_disponibles
    area = registrar_area(Emergencias::Recursos::Triaje, 'TRI-1', camas: 2)
    cerrada = registrar_area(Emergencias::Recursos::Triaje, 'TRI-2', camas: 6)
    area.asignar_paciente(
      Emergencias::Paciente.new(identificador: 'PAC-1', nivel_triaje: Emergencias::NIVEL_III)
    )
    cerrada.estado = :no_disponible

    assert_in_delta 0.5, @servicio.indicador_presion_asistencial, 0.001
  end

  # Comprueba que sin camas disponibles el indicador de presión vale cero.
  #
  # @return [void]
  def test_indicador_presion_asistencial_sin_camas_disponibles
    area = registrar_area(Emergencias::Recursos::Triaje, 'TRI-1', camas: 2)
    area.estado = :no_disponible

    assert_equal 0.0, @servicio.indicador_presion_asistencial
  end
end
