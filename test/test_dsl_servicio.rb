# frozen_string_literal: true

require_relative 'test_helper'

# Pruebas del DSL declarativo de servicios de urgencias.
#
# Comprueba que la sintaxis de la gramática construye un
# ServicioUrgencias con sus áreas, personal, vehículos y pacientes,
# y que los errores de declaración se notifican con ArgumentError.
class TestDslServicio < Minitest::Test
  include Emergencias::Sintaxis

  # Construye el servicio de ejemplo con todos los tipos de elemento.
  #
  # @return [Emergencias::ServicioUrgencias] servicio declarado.
  def servicio_completo
    servicio_urgencias nombre: 'Hospital Universitario', identificador: 1 do
      area nombre: 'Sala de Triaje A' do
        identificador 101
        estado :libre
        tipo :triaje
        camas 4
        niveles_triaje 1, 2, 3
      end

      persona nombre: 'Dra. Nombre Apellido' do
        identificador 201
        estado :libre
        rol :medico
        turno :manana
      end

      persona nombre: 'Tec. Tripulacion' do
        identificador 202
        estado :libre
        rol :tes
        turno :manana
      end

      vehiculo nombre: 'Ambulancia Alfa 1' do
        identificador 301
        estado :libre
        tipo :soporte_vital_basico
        base_de_operaciones 'Base Central Norte'
        tripulacion 202
      end

      paciente nombre: 'Nombre Apellido' do
        identificador 401
        estado :estable
        nivel :set_3
        hora '2026-12-02 12:00:00'
      end
    end
  end

  # Comprueba que el DSL devuelve un servicio con sus datos.
  #
  # @return [void]
  def test_devuelve_un_servicio_de_urgencias
    servicio = servicio_completo

    assert_instance_of Emergencias::ServicioUrgencias, servicio
    assert_equal 'Hospital Universitario', servicio.nombre
    assert_equal 1, servicio.identificador
    assert_equal [1, 2, 1, 1],
                 [servicio.numero_areas, servicio.numero_personal,
                  servicio.numero_vehiculos, servicio.numero_pacientes]
  end

  # Comprueba los datos y el tipo de cada elemento declarado.
  #
  # @return [void]
  def test_los_elementos_tienen_los_datos_declarados
    servicio = servicio_completo
    area = servicio.areas.first
    medico = servicio.personal.first
    vehiculo = servicio.vehiculos.first

    assert_instance_of Emergencias::Recursos::Triaje, area
    assert_equal [101, 4, [1, 2, 3]],
                 [area.identificador, area.numero_camas, area.niveles_compatibles]
    assert_instance_of Emergencias::Recursos::MedicoUrgencias, medico
    assert_equal :manana, medico.turno
    assert_instance_of Emergencias::Recursos::AmbulanciaSVB, vehiculo
    assert_equal 'Base Central Norte', vehiculo.base_operaciones
    assert_equal [202], vehiculo.tripulacion.map(&:identificador)
  end

  # Comprueba que el paciente se admite en un área compatible.
  #
  # @return [void]
  def test_el_paciente_se_asigna_a_un_area
    servicio = servicio_completo
    paciente = servicio.each_paciente.first

    assert_equal Emergencias::NIVEL_III, paciente.nivel_triaje
    assert_includes servicio.areas.first.pacientes_asignados, paciente
    assert_equal Time.parse('2026-12-02 12:00:00'),
                 servicio.pacientes.first[:hora_clasificacion]
  end

  # Comprueba que también se puede llamar sin incluir la sintaxis.
  #
  # @return [void]
  def test_servicio_urgencias_sin_incluir_la_sintaxis
    servicio = Emergencias.servicio_urgencias(nombre: 'Vacío', identificador: 2)

    assert_equal 0, servicio.numero_areas
  end

  # Comprueba que las listas admiten la forma de bloque.
  #
  # @return [void]
  def test_listas_como_bloque
    servicio = servicio_urgencias nombre: 'H', identificador: 1 do
      area nombre: 'Obs' do
        identificador 1
        estado :libre
        tipo :observacion
        camas 2
        niveles_triaje { [4, 5] }
      end
      persona nombre: 'TES' do
        identificador 2
        estado :libre
        rol :tes
        turno :tarde
      end
      vehiculo nombre: 'SVB' do
        identificador 3
        estado :libre
        tipo :soporte_vital_basico
        base_de_operaciones 'Base'
        tripulacion { [2] }
      end
    end

    assert_equal [4, 5], servicio.areas.first.niveles_compatibles
    assert_equal 1, servicio.vehiculos.first.tripulacion.length
  end

  # Comprueba que el área usa los niveles de su tipo si no se declaran.
  #
  # @return [void]
  def test_area_sin_niveles_usa_los_de_su_tipo
    servicio = servicio_urgencias nombre: 'H', identificador: 1 do
      area nombre: 'Rea' do
        identificador 1
        estado :libre
        tipo :reanimacion
        camas 1
      end
    end

    assert_equal [Emergencias::NIVEL_I], servicio.areas.first.niveles_compatibles
  end

  # Comprueba que los atributos se pueden consultar dentro del bloque.
  #
  # @return [void]
  def test_los_atributos_se_pueden_consultar_en_el_bloque
    leido = nil

    servicio_urgencias nombre: 'H', identificador: 1 do
      persona nombre: 'X' do
        identificador 5
        estado :libre
        rol :otro
        turno :noche
        leido = identificador
      end
    end

    assert_equal 5, leido
  end

  # Errores de declaración.

  # Comprueba que falta un dato obligatorio.
  #
  # @return [void]
  def test_dato_obligatorio_ausente
    error = assert_raises(ArgumentError) do
      servicio_urgencias nombre: 'H', identificador: 1 do
        area nombre: 'Sin camas' do
          identificador 1
          estado :libre
          tipo :triaje
        end
      end
    end

    assert_match(/Falta 'camas' en área 'Sin camas'/, error.message)
  end

  # Comprueba que un tipo desconocido indica los admitidos.
  #
  # @return [void]
  def test_tipo_desconocido
    error = assert_raises(ArgumentError) do
      servicio_urgencias nombre: 'H', identificador: 1 do
        persona nombre: 'X' do
          identificador 1
          estado :libre
          rol :bombero
          turno :manana
        end
      end
    end

    assert_match(/bombero.*admitidos: medico/, error.message)
  end

  # Comprueba que la tripulación debe usar personal ya declarado.
  #
  # @return [void]
  def test_tripulacion_con_identificador_desconocido
    error = assert_raises(ArgumentError) do
      servicio_urgencias nombre: 'H', identificador: 1 do
        vehiculo nombre: 'SVB' do
          identificador 1
          estado :libre
          tipo :soporte_vital_basico
          base_de_operaciones 'Base'
          tripulacion 99
        end
      end
    end

    assert_match(/identificador 99/, error.message)
  end

  # Comprueba que no se repite el identificador de un recurso.
  #
  # @return [void]
  def test_identificador_repetido
    assert_raises(ArgumentError) do
      servicio_urgencias nombre: 'H', identificador: 1 do
        2.times do |vez|
          persona nombre: "TES #{vez}" do
            identificador 7
            estado :libre
            rol :tes
            turno :manana
          end
        end
      end
    end
  end

  # Comprueba que se validan los valores de los recursos.
  #
  # @return [void]
  def test_estado_y_nivel_no_validos
    assert_raises(ArgumentError) do
      servicio_urgencias nombre: 'H', identificador: 1 do
        persona nombre: 'X' do
          identificador 1
          estado :dormido
          rol :tes
          turno :manana
        end
      end
    end

    assert_raises(ArgumentError) do
      servicio_urgencias nombre: 'H', identificador: 1 do
        paciente nombre: 'P' do
          identificador 1
          estado :estable
          nivel :set_9
          hora '2026-12-02 12:00:00'
        end
      end
    end
  end

  # Comprueba que una tripulación incompleta lo notifica.
  #
  # @return [void]
  def test_tripulacion_incompleta
    assert_raises(ArgumentError) do
      servicio_urgencias nombre: 'H', identificador: 1 do
        persona nombre: 'Médico' do
          identificador 1
          estado :libre
          rol :medico
          turno :manana
        end
        vehiculo nombre: 'SVA' do
          identificador 2
          estado :libre
          tipo :soporte_vital_avanzado
          base_de_operaciones 'Base'
          tripulacion 1
        end
      end
    end
  end
end
