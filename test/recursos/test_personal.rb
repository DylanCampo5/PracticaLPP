
# frozen_string_literal: true

# Carga la configuración común de los tests.
require_relative '../test_helper'

# Define las pruebas de los recursos correspondientes al personal.
class TestPersonal < Minitest::Test
  # Devuelve todas las clases concretas de personal.
  def clases_de_personal
    [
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
  end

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

  # Comprueba la herencia directa de todas las clases de personal.
  def test_todas_las_clases_de_personal_heredan_de_personal
    clases_de_personal.each do |clase|
      assert_operator clase, :<, Emergencias::Recursos::Personal
    end
  end

  # Comprueba la herencia indirecta desde Recurso.
  def test_personal_hereda_indirectamente_de_recurso
    clases_de_personal.each do |clase|
      assert_operator clase, :<, Emergencias::Recursos::Recurso
    end
  end

  # Comprueba que las instancias pertenecen a sus clases base.
  def test_instancias_de_personal_son_recursos
    clases_de_personal.each do |clase|
      miembro = clase.new

      assert_kind_of Emergencias::Recursos::Personal, miembro
      assert_kind_of Emergencias::Recursos::Recurso, miembro
    end
  end

  # Comprueba que las subclases heredan los atributos de Recurso.
  def test_personal_hereda_atributos_de_recurso
    miembro = Emergencias::Recursos::MedicoUrgencias.new(
      nombre: 'Profesional de prueba',
      identificador: 'PER-1'
    )

    assert_equal 'Profesional de prueba', miembro.nombre
    assert_equal 'PER-1', miembro.identificador
    assert_equal :libre, miembro.estado
  end

  # Comprueba que las subclases heredan la representación textual.
  def test_personal_hereda_representacion_textual
    miembro = Emergencias::Recursos::Enfermero.new(
      nombre: 'Enfermero de prueba',
      identificador: 'PER-2'
    )

    assert_kind_of String, miembro.to_s
    assert_includes miembro.to_s, 'Enfermero de prueba'
  end

  # Comprueba los atributos específicos del personal.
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

  # Comprueba la igualdad heredada de Recurso.
  def test_personal_con_mismo_identificador_son_iguales
    primero = Emergencias::Recursos::Enfermero.new(
      identificador: 'PER-3'
    )
    segundo = Emergencias::Recursos::Enfermero.new(
      identificador: 'PER-3'
    )

    assert_equal primero, segundo
    refute_same primero, segundo
    assert_equal primero.hash, segundo.hash
  end

  # Dos clases concretas distintas no son iguales aunque compartan ID.
  def test_personal_de_clases_diferentes_no_son_iguales
    medico = Emergencias::Recursos::MedicoUrgencias.new(
      identificador: 'PER-4'
    )
    enfermero = Emergencias::Recursos::Enfermero.new(
      identificador: 'PER-4'
    )

    refute_equal medico, enfermero
  end

  # Comprueba la comparación heredada de Recurso mediante Comparable.
  def test_personal_se_compara_por_identificador
    primero = Emergencias::Recursos::Enfermero.new(
      identificador: 'PER-1'
    )
    segundo = Emergencias::Recursos::Enfermero.new(
      identificador: 'PER-2'
    )

    assert_operator primero, :<, segundo
    assert_operator segundo, :>, primero
  end

  # Comprueba que el bloque del constructor configura turno y especialidad.
  def test_constructor_con_bloque_configura_turno_y_especialidad
    medico = Emergencias::Recursos::MedicoUrgencias.new(identificador: 'MED-9') do |m|
      m.turno = :noche
      m.especialidad = 'Cuidados críticos'
    end

    assert_equal :noche, medico.turno
    assert_equal 'Cuidados críticos', medico.especialidad
  end

  # Comprueba que un bloque sin parámetros se evalúa en el miembro del personal.
  def test_constructor_con_bloque_sin_parametros
    enfermero = Emergencias::Recursos::Enfermero.new { self.turno = :tarde }

    assert_equal :tarde, enfermero.turno
  end

  # Comprueba que turno= rechaza turnos que no existen.
  def test_turno_se_valida
    tes = Emergencias::Recursos::TES.new

    assert_raises(ArgumentError) { tes.turno = :madrugada }
    assert_raises(ArgumentError) { tes.turno = 'manana' }
    assert_equal :manana, tes.turno
  end
end
