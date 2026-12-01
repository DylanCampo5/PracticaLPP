# frozen_string_literal: true

require_relative 'test_helper'

class TestPaciente < Minitest::Test
  def setup
    @paciente = Emergencias::Paciente.new(
      nombre: 'Juan Pérez',
      identificador: 'P-001',
      estado: :estable,
      nivel_triaje: Emergencias::NIVEL_III
    )
  end

  def test_inicializacion
    assert_equal 'Juan Pérez', @paciente.nombre
    assert_equal 'P-001', @paciente.identificador
    assert_equal :estable, @paciente.estado
    assert_equal Emergencias::NIVEL_III, @paciente.nivel_triaje
  end

  def test_acepta_todos_los_estados
    Emergencias::Paciente::ESTADOS.each do |estado|
      @paciente.estado = estado
      assert_equal estado, @paciente.estado
    end
  end

  def test_rechaza_estado_no_valido
    assert_raises(ArgumentError) do
      @paciente.estado = :desconocido
    end
  end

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

  def test_rechaza_nivel_de_triaje_no_valido
    assert_raises(ArgumentError) do
      @paciente.nivel_triaje = 6
    end
  end

  def test_rechaza_nombre_vacio
    assert_raises(ArgumentError) do
      Emergencias::Paciente.new(nombre: ' ')
    end
  end

  def test_rechaza_identificador_vacio
    assert_raises(ArgumentError) do
      Emergencias::Paciente.new(identificador: '')
    end
  end

  def test_representacion_textual
    texto = @paciente.to_s

    assert_includes texto, 'Juan Pérez'
    assert_includes texto, 'P-001'
    assert_includes texto, 'estable'
    assert_includes texto, '3'
  end

  def test_pacientes_con_mismo_identificador_son_iguales
    otro = Emergencias::Paciente.new(
      nombre: 'Otra persona',
      identificador: 'P-001'
    )

    assert_equal @paciente, otro
  end

  def test_pacientes_con_identificadores_diferentes_no_son_iguales
    otro = Emergencias::Paciente.new(
      nombre: 'Juan Pérez',
      identificador: 'P-002'
    )

    refute_equal @paciente, otro
  end

  def test_pacientes_de_tipos_diferentes_no_son_iguales
    otro = Emergencias::Recursos::Recurso.new(
      identificador: 'P-001'
    )

    refute_equal @paciente, otro
  end

  def test_pacientes_iguales_tienen_el_mismo_hash
    otro = Emergencias::Paciente.new(
      nombre: 'Otra persona',
      identificador: 'P-001'
    )

    assert_equal @paciente.hash, otro.hash
  end

  def test_pacientes_diferentes_pueden_tener_hash_diferente
    otro = Emergencias::Paciente.new(
      nombre: 'Juan Pérez',
      identificador: 'P-002'
    )

    refute_equal @paciente.hash, otro.hash
  end
end
