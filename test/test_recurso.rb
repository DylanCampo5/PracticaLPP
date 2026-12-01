# frozen_string_literal: true

require_relative 'test_helper'

class TestRecurso < Minitest::Test
  def setup
    @recurso = Emergencias::Recursos::Recurso.new(
      nombre: 'Sala de urgencias',
      identificador: 'R-001',
      estado: :libre
    )
  end

  def test_inicializacion
    assert_equal 'Sala de urgencias', @recurso.nombre
    assert_equal 'R-001', @recurso.identificador
    assert_equal :libre, @recurso.estado
  end

  def test_estado_ocupado
    @recurso.estado = :ocupado
    assert_equal :ocupado, @recurso.estado
  end

  def test_estado_no_disponible
    @recurso.estado = :no_disponible
    assert_equal :no_disponible, @recurso.estado
  end

  def test_rechaza_estado_no_valido
    assert_raises(ArgumentError) do
      @recurso.estado = :desconocido
    end
  end

  def test_representacion_textual
    texto = @recurso.to_s

    assert_includes texto, 'Recurso'
    assert_includes texto, 'Sala de urgencias'
    assert_includes texto, 'R-001'
    assert_includes texto, 'libre'
  end

  def test_igualdad_de_recursos_con_mismo_identificador
    otro = Emergencias::Recursos::Recurso.new(
      nombre: 'Otra sala',
      identificador: 'R-001'
    )

    assert_equal @recurso, otro
  end

  def test_recursos_con_identificadores_diferentes_no_son_iguales
    otro = Emergencias::Recursos::Recurso.new(
      nombre: 'Sala de urgencias',
      identificador: 'R-002'
    )

    refute_equal @recurso, otro
  end

  def test_recursos_de_clases_diferentes_no_son_iguales
    otro = Emergencias::Recursos::AreaAtencion.new(
      identificador: 'R-001'
    )

    refute_equal @recurso, otro
  end

  def test_metodo_estado_valido_es_protegido
    refute_includes Emergencias::Recursos::Recurso.public_instance_methods,
                    :estado_valido?

    assert_includes Emergencias::Recursos::Recurso.protected_instance_methods,
                    :estado_valido?
  end

  def test_metodo_identificador_interno_es_privado
    refute_includes Emergencias::Recursos::Recurso.public_instance_methods,
                    :identificador_interno

    assert_includes Emergencias::Recursos::Recurso.private_instance_methods,
                    :identificador_interno
  end

  def test_atributos_son_publicos
    assert_includes Emergencias::Recursos::Recurso.public_instance_methods,
                    :nombre

    assert_includes Emergencias::Recursos::Recurso.public_instance_methods,
                    :identificador

    assert_includes Emergencias::Recursos::Recurso.public_instance_methods,
                    :estado
  end
end
