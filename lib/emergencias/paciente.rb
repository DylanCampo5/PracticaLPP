
# frozen_string_literal: true

# Módulo principal de la gema.
module Emergencias
  # Representa a un paciente atendido por el servicio de emergencias.
  #
  # Cada paciente tiene un nombre, un identificador, un estado clínico
  # y un nivel de triaje asignado según el Sistema Español de Triaje.
  #
  # Incluye Comparable para establecer un orden de prioridad entre pacientes.
  # Los pacientes de nivel I tienen mayor prioridad que los de nivel V.
  class Paciente
    # Estados clínicos posibles de un paciente.
    ESTADOS = %i[estable leve grave critico terminal].freeze

    # Atributos de lectura del paciente.
    #
    # @return [String] nombre del paciente.
    # @return [String, Integer] identificador del paciente.
    # @return [Symbol] estado clínico del paciente.
    # @return [Integer] nivel de triaje SET.
    attr_reader :nombre, :identificador, :estado, :nivel_triaje

    # Permite comparar pacientes mediante su nivel de triaje.
    include Comparable

    # Inicializa un paciente.
    #
    # @param nombre [String] nombre del paciente.
    # @param identificador [String, Integer] identificador del paciente.
    # @param estado [Symbol] estado clínico inicial.
    # @param nivel_triaje [Integer] nivel SET entre NIVEL_I y NIVEL_V.
    # @raise [ArgumentError] si el nombre, identificador, estado o nivel
    #   no son válidos.
    def initialize(nombre: 'Paciente', identificador: 'P-0',
                   estado: :estable, nivel_triaje: NIVEL_V)
      unless nombre.is_a?(String) && !nombre.strip.empty?
        raise ArgumentError, 'El nombre no puede estar vacío'
      end

      unless (identificador.is_a?(String) || identificador.is_a?(Integer)) &&
             !identificador.to_s.strip.empty?
        raise ArgumentError, 'El identificador no puede estar vacío'
      end

      @nombre = nombre
      @identificador = identificador
      self.estado = estado
      self.nivel_triaje = nivel_triaje
    end

    # Modifica el estado clínico del paciente.
    #
    # @param nuevo_estado [Symbol] nuevo estado clínico.
    # @raise [ArgumentError] si el estado no pertenece a ESTADOS.
    # @return [Symbol] estado asignado.
    def estado=(nuevo_estado)
      unless ESTADOS.include?(nuevo_estado)
        raise ArgumentError, 'Estado de paciente no válido'
      end

      @estado = nuevo_estado
    end

    # Modifica el nivel de triaje del paciente.
    #
    # @param nuevo_nivel [Integer] nuevo nivel de triaje SET.
    # @raise [ArgumentError] si el nivel no está entre NIVEL_I y NIVEL_V.
    # @return [Integer] nivel de triaje asignado.
    def nivel_triaje=(nuevo_nivel)
      niveles_validos = [NIVEL_I, NIVEL_II, NIVEL_III, NIVEL_IV, NIVEL_V]

      unless niveles_validos.include?(nuevo_nivel)
        raise ArgumentError, 'Nivel de triaje no válido'
      end

      @nivel_triaje = nuevo_nivel
    end

    # Compara dos pacientes mediante su nivel de triaje.
    #
    # Un nivel numéricamente menor representa una prioridad asistencial
    # mayor. Por tanto, un paciente de nivel I se ordena antes que uno
    # de nivel II, III, IV o V.
    #
    # @param otro [Object] paciente con el que se compara.
    # @return [Integer, nil] -1, 0 o 1 según la prioridad,
    #   o nil si el objeto no es un paciente.
    def <=>(otro)
      return nil unless otro.is_a?(Paciente)

      nivel_triaje <=> otro.nivel_triaje
    end

    # Devuelve una representación textual del paciente.
    #
    # @return [String] descripción del paciente.
    def to_s
      "Paciente #{@nombre} (#{@identificador}) - " \
        "Estado: #{@estado} - Nivel SET: #{@nivel_triaje}"
    end

    # Comprueba la igualdad entre dos pacientes.
    #
    # Dos pacientes se consideran iguales si son instancias de la clase
    # Paciente y tienen el mismo identificador.
    #
    # @param otro [Object] objeto que se desea comparar.
    # @return [Boolean] true si los pacientes son iguales; false en caso contrario.
    def ==(otro)
      otro.instance_of?(Paciente) && identificador == otro.identificador
    end

    # Alias del método de igualdad.
    alias eql? ==

    # Calcula el código hash del paciente.
    #
    # @return [Integer] valor hash basado en la clase y el identificador.
    def hash
      [self.class, identificador].hash
    end
  end
end