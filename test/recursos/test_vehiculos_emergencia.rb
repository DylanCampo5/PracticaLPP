# frozen_string_literal: true

# Carga la configuración común de los tests.
require_relative "../test_helper"

# Define las pruebas de los recursos correspondientes a los vehículos.
class TestVehiculosEmergencia < Minitest::Test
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
  # Pruebas de la jerarquía de herencia de los vehículos.
  def test_todos_los_vehiculos_heredan_de_vehiculo_emergencia
    clases = [
      Emergencias::Recursos::AmbulanciaSVB,
      Emergencias::Recursos::AmbulanciaSVA,
      Emergencias::Recursos::VehiculoIntervencionRapida,
      Emergencias::Recursos::HelicopteroMedicalizado
    ]

    clases.each do |clase|
      assert_operator clase, :<, Emergencias::Recursos::VehiculoEmergencia
    end
  end

  # Pruebas de los atributos comunes de los vehículos.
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
end
