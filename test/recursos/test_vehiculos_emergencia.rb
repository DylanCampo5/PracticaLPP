
# frozen_string_literal: true

# Carga la configuración común de los tests.
require_relative "../test_helper"

# Pruebas de los vehículos de emergencia.
#
# Comprueba su creación, jerarquía de herencia, comportamiento heredado,
# comparación, igualdad y gestión de tripulaciones.
class TestVehiculosEmergencia < Minitest::Test
  # Devuelve las clases concretas de vehículos de emergencia.
  def clases_de_vehiculos
    [
      Emergencias::Recursos::AmbulanciaSVB,
      Emergencias::Recursos::AmbulanciaSVA,
      Emergencias::Recursos::VehiculoIntervencionRapida,
      Emergencias::Recursos::HelicopteroMedicalizado
    ]
  end

  # Pruebas de la ambulancia de soporte vital básico.
  def test_ambulancia_svb_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::AmbulanciaSVB
  end

  def test_ambulancia_svb_puede_crearse
    assert_instance_of Emergencias::Recursos::AmbulanciaSVB,
                       Emergencias::Recursos::AmbulanciaSVB.new
  end

  def test_ambulancia_svb_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::AmbulanciaSVB',
                 Emergencias::Recursos::AmbulanciaSVB.name
  end

  # Pruebas de la ambulancia de soporte vital avanzado.
  def test_ambulancia_sva_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::AmbulanciaSVA
  end

  def test_ambulancia_sva_puede_crearse
    assert_instance_of Emergencias::Recursos::AmbulanciaSVA,
                       Emergencias::Recursos::AmbulanciaSVA.new
  end

  def test_ambulancia_sva_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::AmbulanciaSVA',
                 Emergencias::Recursos::AmbulanciaSVA.name
  end

  # Pruebas del vehículo de intervención rápida.
  def test_vehiculo_intervencion_rapida_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::VehiculoIntervencionRapida
  end

  def test_vehiculo_intervencion_rapida_puede_crearse
    assert_instance_of Emergencias::Recursos::VehiculoIntervencionRapida,
                       Emergencias::Recursos::VehiculoIntervencionRapida.new
  end

  def test_vehiculo_intervencion_rapida_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::VehiculoIntervencionRapida',
                 Emergencias::Recursos::VehiculoIntervencionRapida.name
  end

  # Pruebas del helicóptero medicalizado.
  def test_helicoptero_medicalizado_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::HelicopteroMedicalizado
  end

  def test_helicoptero_medicalizado_puede_crearse
    assert_instance_of Emergencias::Recursos::HelicopteroMedicalizado,
                       Emergencias::Recursos::HelicopteroMedicalizado.new
  end

  def test_helicoptero_medicalizado_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::HelicopteroMedicalizado',
                 Emergencias::Recursos::HelicopteroMedicalizado.name
  end

  # Comprueba que todos los vehículos heredan directamente de
  # VehiculoEmergencia.
  def test_todos_los_vehiculos_heredan_de_vehiculo_emergencia
    clases_de_vehiculos.each do |clase|
      assert_equal Emergencias::Recursos::VehiculoEmergencia,
                   clase.superclass
    end
  end

  # Comprueba que todos los vehículos heredan indirectamente de Recurso.
  def test_todos_los_vehiculos_heredan_indirectamente_de_recurso
    clases_de_vehiculos.each do |clase|
      assert_operator clase,
                      :<,
                      Emergencias::Recursos::Recurso
    end
  end

  # Comprueba que las instancias pertenecen a las clases base de su jerarquía.
  def test_instancias_de_vehiculos_son_recursos
    clases_de_vehiculos.each do |clase|
      vehiculo = clase.new

      assert_kind_of Emergencias::Recursos::VehiculoEmergencia, vehiculo
      assert_kind_of Emergencias::Recursos::Recurso, vehiculo
    end
  end

  # Comprueba que los vehículos heredan los atributos de Recurso.
  def test_vehiculo_hereda_atributos_de_recurso
    vehiculo = Emergencias::Recursos::AmbulanciaSVB.new(
      nombre: 'Ambulancia de prueba',
      identificador: 'SVB-100'
    )

    assert_equal 'Ambulancia de prueba', vehiculo.nombre
    assert_equal 'SVB-100', vehiculo.identificador
    assert_equal :libre, vehiculo.estado
  end

  # Comprueba que los vehículos heredan la representación textual.
  def test_vehiculo_hereda_representacion_textual
    vehiculo = Emergencias::Recursos::AmbulanciaSVB.new(
      identificador: 'SVB-101'
    )

    assert_kind_of String, vehiculo.to_s
    assert_includes vehiculo.to_s, 'SVB-101'
  end

  # Comprueba la igualdad entre vehículos de la misma clase e identificador.
  def test_vehiculos_de_misma_clase_e_identificador_son_iguales
    primero = Emergencias::Recursos::AmbulanciaSVB.new(
      identificador: 'SVB-102'
    )

    segundo = Emergencias::Recursos::AmbulanciaSVB.new(
      identificador: 'SVB-102'
    )

    assert_equal primero, segundo
    refute_same primero, segundo
    assert_equal primero.hash, segundo.hash
  end

  # Comprueba que vehículos de clases diferentes no son iguales.
  def test_vehiculos_de_clases_diferentes_no_son_iguales
    ambulancia = Emergencias::Recursos::AmbulanciaSVB.new(
      identificador: 'VEH-100'
    )

    otro_vehiculo = Emergencias::Recursos::AmbulanciaSVA.new(
      identificador: 'VEH-100'
    )

    refute_equal ambulancia, otro_vehiculo
  end

  # Comprueba que los vehículos se comparan por identificador.
  def test_comparacion_de_vehiculos_por_identificador
    primero = Emergencias::Recursos::AmbulanciaSVB.new(
      identificador: 'SVB-001'
    )

    segundo = Emergencias::Recursos::AmbulanciaSVB.new(
      identificador: 'SVB-002'
    )

    assert_operator primero, :<, segundo
    assert_operator segundo, :>, primero
    assert_equal 0, primero <=> primero
  end

  # Comprueba que un vehículo no se compara con objetos de otros tipos.
  def test_comparacion_con_objeto_de_tipo_diferente
    vehiculo = Emergencias::Recursos::AmbulanciaSVB.new(
      identificador: 'SVB-103'
    )

    assert_nil(vehiculo <=> 'SVB-103')
  end

  # Pruebas de los atributos específicos de los vehículos.
  def test_vehiculo_tiene_base_de_operaciones_y_tripulacion
    vehiculo = Emergencias::Recursos::AmbulanciaSVB.new(
      base_operaciones: 'Hospital Central'
    )

    assert_equal 'Hospital Central', vehiculo.base_operaciones
    assert_kind_of Array, vehiculo.tripulacion
    refute_empty vehiculo.tripulacion
  end

  # Pruebas de la dotación mínima de los vehículos.
  def test_ambulancia_svb_necesita_al_menos_un_tes
    tes = Emergencias::Recursos::TES.new

    assert_instance_of Emergencias::Recursos::AmbulanciaSVB,
                       Emergencias::Recursos::AmbulanciaSVB.new(
                         tripulacion: [tes]
                       )
  end

  def test_ambulancia_svb_rechaza_tripulacion_sin_tes
    assert_raises(ArgumentError) do
      Emergencias::Recursos::AmbulanciaSVB.new(
        tripulacion: [Emergencias::Recursos::Enfermero.new]
      )
    end
  end

  def test_ambulancia_sva_necesita_medico_enfermero_y_tes
    tripulacion = [
      Emergencias::Recursos::MedicoUrgencias.new,
      Emergencias::Recursos::Enfermero.new,
      Emergencias::Recursos::TES.new
    ]

    vehiculo = Emergencias::Recursos::AmbulanciaSVA.new(
      tripulacion: tripulacion
    )

    assert_equal 3, vehiculo.tripulacion.length
  end

  def test_ambulancia_sva_rechaza_tripulacion_incompleta
    tripulacion = [
      Emergencias::Recursos::MedicoUrgencias.new,
      Emergencias::Recursos::TES.new
    ]

    assert_raises(ArgumentError) do
      Emergencias::Recursos::AmbulanciaSVA.new(
        tripulacion: tripulacion
      )
    end
  end

  def test_vir_necesita_medico_y_enfermero
    tripulacion = [
      Emergencias::Recursos::MedicoUrgencias.new,
      Emergencias::Recursos::Enfermero.new
    ]

    vehiculo = Emergencias::Recursos::VehiculoIntervencionRapida.new(
      tripulacion: tripulacion
    )

    assert_equal 2, vehiculo.tripulacion.length
  end

  def test_vir_rechaza_tripulacion_sin_enfermero
    assert_raises(ArgumentError) do
      Emergencias::Recursos::VehiculoIntervencionRapida.new(
        tripulacion: [Emergencias::Recursos::MedicoUrgencias.new]
      )
    end
  end

  def test_helicoptero_necesita_medico_enfermero_y_piloto
    tripulacion = [
      Emergencias::Recursos::MedicoUrgencias.new,
      Emergencias::Recursos::Enfermero.new,
      Emergencias::Recursos::Piloto.new
    ]

    vehiculo = Emergencias::Recursos::HelicopteroMedicalizado.new(
      tripulacion: tripulacion
    )

    assert_equal 3, vehiculo.tripulacion.length
  end

  def test_helicoptero_rechaza_tripulacion_sin_piloto
    tripulacion = [
      Emergencias::Recursos::MedicoUrgencias.new,
      Emergencias::Recursos::Enfermero.new
    ]

    assert_raises(ArgumentError) do
      Emergencias::Recursos::HelicopteroMedicalizado.new(
        tripulacion: tripulacion
      )
    end
  end

  # Pruebas de incorporación de tripulantes.
  def test_agregar_tripulante
    vehiculo = Emergencias::Recursos::AmbulanciaSVB.new
    tes = Emergencias::Recursos::TES.new

    vehiculo.agregar_tripulante(tes)

    assert_includes vehiculo.tripulacion, tes
  end

  def test_agregar_tripulante_rechaza_personas_que_no_son_personal
    vehiculo = Emergencias::Recursos::AmbulanciaSVB.new

    assert_raises(ArgumentError) do
      vehiculo.agregar_tripulante('No es personal')
    end
  end

  # Comprueba que el bloque del constructor configura la base de operaciones.
  def test_constructor_con_bloque_configura_la_base
    vehiculo = Emergencias::Recursos::AmbulanciaSVB.new do |v|
      v.base_operaciones = 'Base Sur'
    end

    assert_equal 'Base Sur', vehiculo.base_operaciones
  end

  # Comprueba que base_operaciones= rechaza valores vacíos.
  def test_base_operaciones_se_valida
    vehiculo = Emergencias::Recursos::AmbulanciaSVB.new

    assert_raises(ArgumentError) { vehiculo.base_operaciones = '' }
    assert_raises(ArgumentError) { vehiculo.base_operaciones = nil }
  end
end
