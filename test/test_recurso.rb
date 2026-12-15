
# frozen_string_literal: true

require_relative 'test_helper'

# Pruebas de la clase Recurso.
#
# Comprueba la inicialización, los estados, la representación textual,
# la igualdad, la comparación, la visibilidad y la jerarquía de herencia.
class TestRecurso < Minitest::Test
  def setup
    @recurso = Emergencias::Recursos::Recurso.new(
      nombre: 'Sala de urgencias',
      identificador: 'R-001',
      estado: :libre
    )
  end

  # Comprueba que se inicializan correctamente los atributos.
  def test_inicializacion
    assert_equal 'Sala de urgencias', @recurso.nombre
    assert_equal 'R-001', @recurso.identificador
    assert_equal :libre, @recurso.estado
  end

  # Comprueba que se puede cambiar el estado del recurso.
  def test_estado_ocupado
    @recurso.estado = :ocupado
    assert_equal :ocupado, @recurso.estado
  end

  # Comprueba el estado no disponible.
  def test_estado_no_disponible
    @recurso.estado = :no_disponible
    assert_equal :no_disponible, @recurso.estado
  end

  # Comprueba que se rechazan estados no definidos.
  def test_rechaza_estado_no_valido
    assert_raises(ArgumentError) do
      @recurso.estado = :desconocido
    end
  end

  # Comprueba la representación textual del recurso.
  def test_representacion_textual
    texto = @recurso.to_s

    assert_includes texto, 'Recurso'
    assert_includes texto, 'Sala de urgencias'
    assert_includes texto, 'R-001'
    assert_includes texto, 'libre'
  end

  # Dos recursos de la misma clase e identificador son iguales.
  def test_igualdad_de_recursos_con_mismo_identificador
    otro = Emergencias::Recursos::Recurso.new(
      nombre: 'Otra sala',
      identificador: 'R-001'
    )

    assert_equal @recurso, otro
    refute_same @recurso, otro
  end

  # Los recursos con identificadores diferentes no son iguales.
  def test_recursos_con_identificadores_diferentes_no_son_iguales
    otro = Emergencias::Recursos::Recurso.new(
      nombre: 'Sala de urgencias',
      identificador: 'R-002'
    )

    refute_equal @recurso, otro
  end

  # Comprueba que la igualdad exige la misma clase concreta.
  def test_recursos_de_clases_diferentes_no_son_iguales
    otro = Emergencias::Recursos::AreaAtencion.new(
      identificador: 'R-001'
    )

    refute_equal @recurso, otro
  end

  # Comprueba que los objetos iguales tienen el mismo hash.
  def test_recursos_iguales_tienen_el_mismo_hash
    otro = Emergencias::Recursos::Recurso.new(
      identificador: 'R-001'
    )

    assert_equal @recurso.hash, otro.hash
  end

  # Comprueba que Recurso incluye el módulo Comparable.
  def test_recurso_incluye_comparable
    assert_includes Emergencias::Recursos::Recurso.ancestors,
                    Comparable
  end

  # Comprueba que los recursos se comparan por identificador.
  def test_comparacion_de_recursos_por_identificador
    recurso_anterior = Emergencias::Recursos::Recurso.new(
      identificador: 'R-001'
    )

    recurso_posterior = Emergencias::Recursos::Recurso.new(
      identificador: 'R-002'
    )

    assert_operator recurso_anterior, :<, recurso_posterior
    assert_operator recurso_posterior, :>, recurso_anterior
    assert_equal 0, recurso_anterior <=> recurso_anterior
  end

  # Comprueba que no se comparan recursos con objetos de otros tipos.
  def test_comparacion_con_objeto_de_tipo_diferente
    assert_nil(@recurso <=> 'R-001')
  end

  # Comprueba que el método de validación de estado es protegido.
  def test_metodo_estado_valido_es_protegido
    refute_includes Emergencias::Recursos::Recurso.public_instance_methods,
                    :estado_valido?

    assert_includes Emergencias::Recursos::Recurso.protected_instance_methods,
                    :estado_valido?

    refute_includes Emergencias::Recursos::Recurso.private_instance_methods,
                    :estado_valido?
  end

  # Comprueba que el identificador interno es privado.
  def test_metodo_identificador_interno_es_privado
    refute_includes Emergencias::Recursos::Recurso.public_instance_methods,
                    :identificador_interno

    refute_includes Emergencias::Recursos::Recurso.protected_instance_methods,
                    :identificador_interno

    assert_includes Emergencias::Recursos::Recurso.private_instance_methods,
                    :identificador_interno
  end

  # Comprueba que los lectores de atributos son públicos.
  def test_atributos_son_publicos
    assert_includes Emergencias::Recursos::Recurso.public_instance_methods,
                    :nombre

    assert_includes Emergencias::Recursos::Recurso.public_instance_methods,
                    :identificador

    assert_includes Emergencias::Recursos::Recurso.public_instance_methods,
                    :estado
  end

  # Comprueba que los métodos de comportamiento son públicos.
  def test_metodos_de_comportamiento_son_publicos
    metodos_publicos = [
      :to_s,
      :==,
      :eql?,
      :hash,
      :<=>,
      :estado=
    ]

    metodos_publicos.each do |metodo|
      assert_includes Emergencias::Recursos::Recurso.public_instance_methods,
                      metodo
    end
  end

  # Comprueba la herencia directa de las clases principales de recursos.
  def test_herencia_directa_de_las_clases_de_recursos
    assert_equal Emergencias::Recursos::Recurso,
                 Emergencias::Recursos::AreaAtencion.superclass

    assert_equal Emergencias::Recursos::Recurso,
                 Emergencias::Recursos::Personal.superclass

    assert_equal Emergencias::Recursos::Recurso,
                 Emergencias::Recursos::VehiculoEmergencia.superclass
  end

  # Comprueba la herencia indirecta de las áreas de atención.
  def test_herencia_indirecta_de_areas_de_atencion
    assert_operator Emergencias::Recursos::Triaje,
                    :<,
                    Emergencias::Recursos::AreaAtencion

    assert_operator Emergencias::Recursos::Triaje,
                    :<,
                    Emergencias::Recursos::Recurso
  end

  # Comprueba la herencia indirecta del personal.
  def test_herencia_indirecta_del_personal
    assert_operator Emergencias::Recursos::MedicoUrgencias,
                    :<,
                    Emergencias::Recursos::Personal

    assert_operator Emergencias::Recursos::MedicoUrgencias,
                    :<,
                    Emergencias::Recursos::Recurso
  end

  # Comprueba la herencia indirecta de los vehículos.
  def test_herencia_indirecta_de_vehiculos
    assert_operator Emergencias::Recursos::AmbulanciaSVB,
                    :<,
                    Emergencias::Recursos::VehiculoEmergencia

    assert_operator Emergencias::Recursos::AmbulanciaSVB,
                    :<,
                    Emergencias::Recursos::Recurso
  end

  # Comprueba que el constructor ejecuta el bloque con el recurso.
  def test_constructor_con_bloque_que_recibe_el_recurso
    recurso = Emergencias::Recursos::Recurso.new(identificador: 'R-002') do |r|
      r.nombre = 'Sala configurada'
      r.estado = :ocupado
    end

    assert_equal 'Sala configurada', recurso.nombre
    assert_equal :ocupado, recurso.estado
  end

  # Comprueba que un bloque sin parámetros se evalúa dentro del recurso.
  def test_constructor_con_bloque_sin_parametros
    recurso = Emergencias::Recursos::Recurso.new do
      self.nombre = 'Evaluado con instance_eval'
    end

    assert_equal 'Evaluado con instance_eval', recurso.nombre
  end

  # Comprueba que el bloque es opcional.
  def test_constructor_sin_bloque
    assert_equal 'R-001', @recurso.identificador
  end

  # Comprueba que el bloque ve la subclase ya construida.
  def test_el_bloque_se_ejecuta_tras_construir_la_subclase
    tripulantes = nil

    Emergencias::Recursos::AmbulanciaSVB.new do |vehiculo|
      tripulantes = vehiculo.tripulacion.length
    end

    assert_equal 1, tripulantes
  end

  # Comprueba que configurar devuelve el propio recurso.
  def test_configurar_devuelve_el_recurso
    assert_same @recurso, @recurso.configurar { |r| r.estado = :no_disponible }
    assert_equal :no_disponible, @recurso.estado
  end

  # Comprueba el cambio de nombre y su validación.
  def test_nombre_se_puede_cambiar_y_se_valida
    @recurso.nombre = 'Nuevo nombre'

    assert_equal 'Nuevo nombre', @recurso.nombre
    assert_raises(ArgumentError) { @recurso.nombre = ' ' }
    assert_raises(ArgumentError) { @recurso.nombre = nil }
  end

  # Comprueba el cambio de identificador y su validación.
  def test_identificador_se_puede_cambiar_y_se_valida
    @recurso.identificador = 'R-009'
    assert_equal 'R-009', @recurso.identificador

    @recurso.identificador = 9
    assert_equal 9, @recurso.identificador

    assert_raises(ArgumentError) { @recurso.identificador = '' }
    assert_raises(ArgumentError) { @recurso.identificador = nil }
  end

  # Comprueba que se pueden comparar identificadores de distinto tipo.
  def test_comparar_identificadores_de_distinto_tipo
    numerico = Emergencias::Recursos::Recurso.new(identificador: 101)
    textual = Emergencias::Recursos::Recurso.new(identificador: 'PE-1')

    assert_equal(-1, numerico <=> textual)
    assert_equal 1, textual <=> numerico
  end

  # Comprueba que los identificadores numéricos se comparan por valor.
  def test_comparar_identificadores_numericos_por_valor
    nueve = Emergencias::Recursos::Recurso.new(identificador: 9)
    diez = Emergencias::Recursos::Recurso.new(identificador: 10)

    assert_equal(-1, nueve <=> diez)
    assert_operator nueve, :<, diez
  end

  # Comprueba que min, max y sort funcionan con identificadores mixtos.
  def test_ordenar_recursos_con_identificadores_mixtos
    recursos = [101, 'PE-1', 7, '1A', 20].map do |identificador|
      Emergencias::Recursos::Recurso.new(identificador: identificador)
    end

    assert_equal [7, 20, 101, '1A', 'PE-1'], recursos.sort.map(&:identificador)
    assert_equal 7, recursos.min.identificador
    assert_equal 'PE-1', recursos.max.identificador
  end

  # Comprueba que comparar con algo que no es un recurso devuelve nil.
  def test_comparar_con_un_objeto_que_no_es_recurso
    assert_nil @recurso <=> 'R-001'
    assert_nil @recurso <=> 1
  end
end
