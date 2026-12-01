# frozen_string_literal: true

# Cargamos la configuración de pruebas.
require_relative 'test_helper'

# Pruebas del lenguaje de dominio específico.
class TestDSL < Minitest::Test

  # Comprueba que se devuelven los tres grupos de recursos.
  def test_configurar_devuelve_los_tres_grupos
    recursos = Emergencias.configurar {}

    assert_equal [:areas_atencion, :personal, :vehiculos_emergencia], recursos.keys
  end

  # Comprueba la creación de todas las áreas de atención.
  def test_crea_las_areas_de_atencion
    recursos = Emergencias.configurar do
      areas_atencion do
        triaje
        reanimacion
        box_atencion_aguda
        consulta_rapida
        observacion
      end
    end

    clases = recursos[:areas_atencion].map(&:class)

    assert_equal [
      Emergencias::Recursos::Triaje,
      Emergencias::Recursos::Reanimacion,
      Emergencias::Recursos::BoxAtencionAguda,
      Emergencias::Recursos::ConsultaRapida,
      Emergencias::Recursos::Observacion
    ], clases
  end

  # Comprueba la creación de todo el personal.
  def test_crea_el_personal
    recursos = Emergencias.configurar do
      personal do
        medico_urgencias
        enfermero
        tcae
        tes
        medico_coordinador
        celador
        administrativo
        residente
        estudiante
        piloto
      end
    end

    clases = recursos[:personal].map(&:class)

    assert_equal [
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
    ], clases
  end

  # Comprueba la creación de todos los vehículos.
  def test_crea_los_vehiculos_de_emergencia
    recursos = Emergencias.configurar do
      vehiculos_emergencia do
        ambulancia_svb
        ambulancia_sva
        vehiculo_intervencion_rapida
        helicoptero_medicalizado
      end
    end

    clases = recursos[:vehiculos_emergencia].map(&:class)

    assert_equal [
      Emergencias::Recursos::AmbulanciaSVB,
      Emergencias::Recursos::AmbulanciaSVA,
      Emergencias::Recursos::VehiculoIntervencionRapida,
      Emergencias::Recursos::HelicopteroMedicalizado
    ], clases
  end

  # Comprueba que los grupos no utilizados permanecen vacíos.
  def test_los_grupos_no_declarados_permanecen_vacios
    recursos = Emergencias.configurar do
      areas_atencion do
        triaje
      end
    end

    assert_empty recursos[:personal]
    assert_empty recursos[:vehiculos_emergencia]
  end

  # Comprueba que se reconocen los recursos declarados.
  def test_reconoce_los_recursos_del_grupo
    grupo = Emergencias::GrupoDSL.new(
      [],
      triaje: Emergencias::Recursos::Triaje
    )

    assert grupo.respond_to?(:triaje)
    refute grupo.respond_to?(:recurso_inexistente)
  end

  # Comprueba que un recurso desconocido genera un error.
  def test_un_recurso_desconocido_genera_error
      
    assert_raises(NameError) do
      Emergencias.configurar do
        areas_atencion do
          recurso_inexistente
        end
      end
    end
  end

  # Comprueba que se pueden configurar conjuntamente los tres grupos.
  def test_configura_conjuntamente_todos_los_grupos
    recursos = Emergencias.configurar do
      areas_atencion do
        reanimacion
      end

      personal do
        medico_urgencias
      end

      vehiculos_emergencia do
        ambulancia_sva
      end
    end

    assert_equal 1, recursos[:areas_atencion].length
    assert_equal 1, recursos[:personal].length
    assert_equal 1, recursos[:vehiculos_emergencia].length
  end
end
