
# frozen_string_literal: true

require_relative 'test_helper'

# Pruebas de la clase Paciente.
#
# Comprueba sus atributos, estados, niveles de triaje,
# igualdad, comparación y comportamiento independiente de Recurso.
class TestPaciente < Minitest::Test
  def setup
    @paciente = Emergencias::Paciente.new(
      nombre: 'Juan Pérez',
      identificador: 'P-001',
      estado: :estable,
      nivel_triaje: Emergencias::NIVEL_III
    )
  end

  # Comprueba la inicialización de los atributos.
  def test_inicializacion
    assert_equal 'Juan Pérez', @paciente.nombre
    assert_equal 'P-001', @paciente.identificador
    assert_equal :estable, @paciente.estado
    assert_equal Emergencias::NIVEL_III, @paciente.nivel_triaje
  end

  # Comprueba que se aceptan todos los estados definidos.
  def test_acepta_todos_los_estados
    Emergencias::Paciente::ESTADOS.each do |estado|
      @paciente.estado = estado
      assert_equal estado, @paciente.estado
    end
  end

  # Comprueba que se rechazan estados no válidos.
  def test_rechaza_estado_no_valido
    assert_raises(ArgumentError) do
      @paciente.estado = :desconocido
    end
  end

  # Comprueba que se aceptan todos los niveles de triaje.
  def test_acepta_todos_los_niveles_de_triaje
    niveles = [
      Emergencias::NIVEL_I,
      Emergencias::NIVEL_II,
      Emergencias::NIVEL_III,
      Emergencias::NIVEL_IV,
      Emergencias::NIVEL_V
    ]

    niveles.each do |nivel|
      @paciente.nivel_triaje = nivel
      assert_equal nivel, @paciente.nivel_triaje
    end
  end

  # Comprueba que se rechazan niveles de triaje no válidos.
  def test_rechaza_nivel_de_triaje_no_valido
    assert_raises(ArgumentError) do
      @paciente.nivel_triaje = 6
    end
  end

  # Comprueba que no se admite un nombre vacío.
  def test_rechaza_nombre_vacio
    assert_raises(ArgumentError) do
      Emergencias::Paciente.new(nombre: ' ')
    end
  end

  # Comprueba que no se admite un identificador vacío.
  def test_rechaza_identificador_vacio
    assert_raises(ArgumentError) do
      Emergencias::Paciente.new(identificador: '')
    end
  end

  # Comprueba la representación textual del paciente.
  def test_representacion_textual
    texto = @paciente.to_s

    assert_includes texto, 'Juan Pérez'
    assert_includes texto, 'P-001'
    assert_includes texto, 'estable'
    assert_includes texto, '3'
  end

  # Dos pacientes con el mismo identificador son iguales.
  def test_pacientes_con_mismo_identificador_son_iguales
    otro = Emergencias::Paciente.new(
      nombre: 'Otra persona',
      identificador: 'P-001'
    )

    assert_equal @paciente, otro
    refute_same @paciente, otro
  end

  # Los pacientes con identificadores diferentes no son iguales.
  def test_pacientes_con_identificadores_diferentes_no_son_iguales
    otro = Emergencias::Paciente.new(
      nombre: 'Juan Pérez',
      identificador: 'P-002'
    )

    refute_equal @paciente, otro
  end

  # Comprueba que un paciente no es igual a un recurso.
  def test_pacientes_de_tipos_diferentes_no_son_iguales
    otro = Emergencias::Recursos::Recurso.new(
      identificador: 'P-001'
    )

    refute_equal @paciente, otro
  end

  # Comprueba la coherencia entre igualdad y hash.
  def test_pacientes_iguales_tienen_el_mismo_hash
    otro = Emergencias::Paciente.new(
      nombre: 'Otra persona',
      identificador: 'P-001'
    )

    assert_equal @paciente.hash, otro.hash
  end

  # Comprueba el hash de pacientes con identificadores diferentes.
  def test_pacientes_diferentes_pueden_tener_hash_diferente
    otro = Emergencias::Paciente.new(
      nombre: 'Juan Pérez',
      identificador: 'P-002'
    )

    refute_equal @paciente.hash, otro.hash
  end

  # Comprueba que Paciente incluye el módulo Comparable.
  def test_paciente_incluye_comparable
    assert_includes Emergencias::Paciente.ancestors, Comparable
  end

  # Comprueba que los pacientes se ordenan por nivel de triaje.
  # El nivel I tiene prioridad sobre el nivel V.
  def test_comparacion_de_pacientes_por_nivel_de_triaje
    paciente_urgente = Emergencias::Paciente.new(
      nombre: 'Paciente urgente',
      identificador: 'P-002',
      nivel_triaje: Emergencias::NIVEL_I
    )

    paciente_menos_urgente = Emergencias::Paciente.new(
      nombre: 'Paciente menos urgente',
      identificador: 'P-003',
      nivel_triaje: Emergencias::NIVEL_V
    )

    assert_operator paciente_urgente, :<, paciente_menos_urgente
    assert_operator paciente_menos_urgente, :>, paciente_urgente
    assert_equal 0, @paciente <=> @paciente
  end

  # Comprueba que los pacientes se pueden ordenar.
  def test_ordenacion_de_pacientes_por_triaje
    pacientes = [
      Emergencias::Paciente.new(
        nombre: 'Paciente nivel V',
        identificador: 'P-005',
        nivel_triaje: Emergencias::NIVEL_V
      ),
      Emergencias::Paciente.new(
        nombre: 'Paciente nivel I',
        identificador: 'P-001',
        nivel_triaje: Emergencias::NIVEL_I
      ),
      Emergencias::Paciente.new(
        nombre: 'Paciente nivel III',
        identificador: 'P-003',
        nivel_triaje: Emergencias::NIVEL_III
      )
    ]

    ordenados = pacientes.sort

    assert_equal Emergencias::NIVEL_I, ordenados[0].nivel_triaje
    assert_equal Emergencias::NIVEL_III, ordenados[1].nivel_triaje
    assert_equal Emergencias::NIVEL_V, ordenados[2].nivel_triaje
  end

  # Comprueba que no se comparan pacientes con objetos de otros tipos.
  def test_comparacion_con_objeto_de_tipo_diferente
    assert_nil(@paciente <=> 'P-001')
  end

  # Comprueba que Paciente no hereda de Recurso.
  def test_paciente_no_hereda_de_recurso
    refute_operator Emergencias::Paciente,
                    :<,
                    Emergencias::Recursos::Recurso
  end
end