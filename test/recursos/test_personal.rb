# frozen_string_literal: true

# Carga la configuración común de los tests.
require_relative "../test_helper"

# Define las pruebas de los recursos correspondientes al personal.
class TestPersonal < Minitest::Test
  # Pruebas del médico de urgencias.
  def test_medico_urgencias_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::MedicoUrgencias
  end

  def test_medico_urgencias_puede_crearse
    assert_instance_of Emergencias::Recursos::MedicoUrgencias,
                       Emergencias::Recursos::MedicoUrgencias.new
  end

  def test_medico_urgencias_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::MedicoUrgencias',
                 Emergencias::Recursos::MedicoUrgencias.name
  end

  # Pruebas del enfermero.
  def test_enfermero_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::Enfermero
  end

  def test_enfermero_puede_crearse
    assert_instance_of Emergencias::Recursos::Enfermero,
                       Emergencias::Recursos::Enfermero.new
  end

  def test_enfermero_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::Enfermero',
                 Emergencias::Recursos::Enfermero.name
  end

  # Pruebas del técnico en cuidados auxiliares de enfermería.
  def test_tcae_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::TCAE
  end

  def test_tcae_puede_crearse
    assert_instance_of Emergencias::Recursos::TCAE,
                       Emergencias::Recursos::TCAE.new
  end

  def test_tcae_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::TCAE',
                 Emergencias::Recursos::TCAE.name
  end

  # Pruebas del técnico en emergencias sanitarias.
  def test_tes_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::TES
  end

  def test_tes_puede_crearse
    assert_instance_of Emergencias::Recursos::TES,
                       Emergencias::Recursos::TES.new
  end

  def test_tes_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::TES',
                 Emergencias::Recursos::TES.name
  end

  # Pruebas del médico coordinador.
  def test_medico_coordinador_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::MedicoCoordinador
  end

  def test_medico_coordinador_puede_crearse
    assert_instance_of Emergencias::Recursos::MedicoCoordinador,
                       Emergencias::Recursos::MedicoCoordinador.new
  end

  def test_medico_coordinador_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::MedicoCoordinador',
                 Emergencias::Recursos::MedicoCoordinador.name
  end

  # Pruebas del celador.
  def test_celador_es_una_clase
    assert_kind_of Class, Emergencias::Recursos::Celador
  end

  def test_celador_puede_crearse
    assert_instance_of Emergencias::Recursos::Celador,
                       Emergencias::Recursos::Celador.new
  end

  def test_celador_tiene_el_nombre_correcto
    assert_equal 'Emergencias::Recursos::Celador',
                 Emergencias::Recursos::Celador.name
  end
   # Pruebas de las clases adicionales de personal.
  def test_administrativo_puede_crearse
    assert_instance_of Emergencias::Recursos::Administrativo,
                       Emergencias::Recursos::Administrativo.new
  end

  def test_residente_puede_crearse
    assert_instance_of Emergencias::Recursos::Residente,
                       Emergencias::Recursos::Residente.new
  end

  def test_estudiante_puede_crearse
    assert_instance_of Emergencias::Recursos::Estudiante,
                       Emergencias::Recursos::Estudiante.new
  end

  def test_piloto_puede_crearse
    assert_instance_of Emergencias::Recursos::Piloto,
                       Emergencias::Recursos::Piloto.new
  end

  # Pruebas de la jerarquía de herencia del personal.
  def test_todas_las_clases_de_personal_heredan_de_personal
    clases = [
      Emergencias::Recursos::MedicoUrgencias,
      Emergencias::Recursos::Enfermero,
      Emergencias::Recursos::TCAE,
      Emergencias::Recursos::TES,
      Emergencias::Recursos::MedicoCoordinador,
      Emergencias::Recursos::Celador,
      Emergencias::Recursos::Administrativo,
      Emergencias::Recursos::Residente,
      Emergencias::Recursos::Estudiante,
      Emergencias::Recursos::Piloto
    ]

    clases.each do |clase|
      assert_operator clase, :<, Emergencias::Recursos::Personal
    end
  end

  # Pruebas de los atributos comunes del personal.
  def test_personal_tiene_turno_y_especialidad
    personal = Emergencias::Recursos::MedicoUrgencias.new(
      turno: :noche,
      especialidad: 'Urgencias'
    )

    assert_equal :noche, personal.turno
    assert_equal 'Urgencias', personal.especialidad
  end

  def test_personal_rechaza_un_turno_no_valido
    assert_raises(ArgumentError) do
      Emergencias::Recursos::MedicoUrgencias.new(turno: :madrugada)
    end
  end
end
