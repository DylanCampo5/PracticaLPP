
# frozen_string_literal: true

# Módulo principal de la gema.
module Emergencias
  # Nivel I del SET: resucitación.
  NIVEL_I = 1

  # Nivel II del SET: emergencia.
  NIVEL_II = 2

  # Nivel III del SET: urgencia.
  NIVEL_III = 3

  # Nivel IV del SET: menos urgente.
  NIVEL_IV = 4

  # Nivel V del SET: no urgente.
  NIVEL_V = 5

  # Categorías correspondientes a cada nivel de triaje.
  #
  # @return [Hash<Integer, String>] relación entre nivel SET y categoría.
  CATEGORIAS_TRIAJE = {
    NIVEL_I => 'Resucitación',
    NIVEL_II => 'Emergencia',
    NIVEL_III => 'Urgencia',
    NIVEL_IV => 'Menos urgente',
    NIVEL_V => 'No urgente'
  }.freeze

  # Colores correspondientes a cada nivel de triaje.
  #
  # @return [Hash<Integer, String>] relación entre nivel SET y color.
  COLORES_TRIAJE = {
    NIVEL_I => 'Rojo',
    NIVEL_II => 'Naranja',
    NIVEL_III => 'Amarillo',
    NIVEL_IV => 'Verde',
    NIVEL_V => 'Azul'
  }.freeze

  # Tiempo máximo orientativo de espera en minutos para cada nivel.
  #
  # El nivel I requiere atención inmediata.
  #
  # @return [Hash<Integer, Integer>] relación entre nivel SET y tiempo máximo.
  TIEMPOS_MAXIMOS_TRIAJE = {
    NIVEL_I => 0,
    NIVEL_II => 15,
    NIVEL_III => 60,
    NIVEL_IV => 120,
    NIVEL_V => 240
  }.freeze
end

