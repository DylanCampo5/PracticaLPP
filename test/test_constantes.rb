# frozen_string_literal: true

require_relative 'test_helper'

# Pruebas de las constantes del sistema español de triaje (SET).
class TestConstantes < Minitest::Test
  def test_existen_los_cinco_niveles
    assert_equal [1, 2, 3, 4, 5],
                 [
                   Emergencias::NIVEL_I,
                   Emergencias::NIVEL_II,
                   Emergencias::NIVEL_III,
                   Emergencias::NIVEL_IV,
                   Emergencias::NIVEL_V
                 ]
  end

  def test_categorias_de_triaje
    assert_equal 'Resucitación', Emergencias::CATEGORIAS_TRIAJE[Emergencias::NIVEL_I]
    assert_equal 'Emergencia', Emergencias::CATEGORIAS_TRIAJE[Emergencias::NIVEL_II]
    assert_equal 'Urgencia', Emergencias::CATEGORIAS_TRIAJE[Emergencias::NIVEL_III]
    assert_equal 'Menos urgente', Emergencias::CATEGORIAS_TRIAJE[Emergencias::NIVEL_IV]
    assert_equal 'No urgente', Emergencias::CATEGORIAS_TRIAJE[Emergencias::NIVEL_V]
  end

  def test_colores_de_triaje
    assert_equal 'Rojo', Emergencias::COLORES_TRIAJE[Emergencias::NIVEL_I]
    assert_equal 'Naranja', Emergencias::COLORES_TRIAJE[Emergencias::NIVEL_II]
    assert_equal 'Amarillo', Emergencias::COLORES_TRIAJE[Emergencias::NIVEL_III]
    assert_equal 'Verde', Emergencias::COLORES_TRIAJE[Emergencias::NIVEL_IV]
    assert_equal 'Azul', Emergencias::COLORES_TRIAJE[Emergencias::NIVEL_V]
  end

  def test_tiempos_maximos_de_triaje
    assert_equal 0, Emergencias::TIEMPOS_MAXIMOS_TRIAJE[Emergencias::NIVEL_I]
    assert_equal 15, Emergencias::TIEMPOS_MAXIMOS_TRIAJE[Emergencias::NIVEL_II]
    assert_equal 60, Emergencias::TIEMPOS_MAXIMOS_TRIAJE[Emergencias::NIVEL_III]
    assert_equal 120, Emergencias::TIEMPOS_MAXIMOS_TRIAJE[Emergencias::NIVEL_IV]
    assert_equal 240, Emergencias::TIEMPOS_MAXIMOS_TRIAJE[Emergencias::NIVEL_V]
  end

  def test_constantes_de_triaje_son_inmutables
    assert Emergencias::CATEGORIAS_TRIAJE.frozen?
    assert Emergencias::COLORES_TRIAJE.frozen?
    assert Emergencias::TIEMPOS_MAXIMOS_TRIAJE.frozen?
  end
end
