
# frozen_string_literal: true

# Módulo principal de la gema.
module Emergencias
  # Módulo que agrupa los recursos de la gema.
  module Recursos
    # Clase base para todos los recursos del servicio de emergencias.
    #
    # Los recursos pueden ser áreas de atención, miembros del personal
    # o vehículos de emergencia.
    #
    # Incluye el módulo Comparable para permitir comparar recursos
    # mediante su identificador.
    class Recurso
      # Estados posibles de un recurso.
      ESTADOS = %i[libre ocupado no_disponible].freeze

      # Atributos de lectura del recurso.
      #
      # @return [String] nombre del recurso.
      # @return [String, Integer] identificador del recurso.
      # @return [Symbol] estado actual del recurso.
      attr_reader :nombre, :identificador, :estado

      # Permite comparar recursos mediante el identificador.
      include Comparable

      # Inicializa un recurso.
      #
      # @param nombre [String] nombre del recurso.
      # @param identificador [String, Integer] identificador único.
      # @param estado [Symbol] estado inicial del recurso.
      # @raise [ArgumentError] si el estado no es válido.
      def initialize(nombre: 'Recurso', identificador: 'R-0', estado: :libre)
        @nombre = nombre
        @identificador = identificador
        self.estado = estado
      end

      # Modifica el estado del recurso.
      #
      # Comprueba que el nuevo estado pertenece a los estados permitidos.
      #
      # @param nuevo_estado [Symbol] nuevo estado del recurso.
      # @return [Symbol] estado asignado.
      # @raise [ArgumentError] si el estado no es válido.
      def estado=(nuevo_estado)
        unless estado_valido?(nuevo_estado)
          raise ArgumentError, 'Estado de recurso no válido'
        end

        @estado = nuevo_estado
      end

      # Compara dos recursos mediante sus identificadores.
      #
      # La comparación permite ordenar recursos de distintas subclases,
      # siempre que sus identificadores sean comparables.
      #
      # @param otro [Object] recurso con el que se compara.
      # @return [Integer, nil] -1, 0 o 1 según el orden,
      #   o nil si el objeto no es un recurso comparable.
      def <=>(otro)
        return nil unless otro.is_a?(Recurso)

        identificador <=> otro.identificador
      end

      # Devuelve una representación textual del recurso.
      #
      # @return [String] descripción del recurso.
      def to_s
        "#{self.class.name.split('::').last}: #{@nombre} " \
          "(#{@identificador}) - Estado: #{@estado}"
      end

      # Comprueba la igualdad entre dos recursos.
      #
      # Dos recursos son iguales si pertenecen exactamente a la misma
      # clase y tienen el mismo identificador.
      #
      # @param otro [Object] objeto que se desea comparar.
      # @return [Boolean] true si son iguales; false en caso contrario.
      def ==(otro)
        otro.instance_of?(self.class) && identificador == otro.identificador
      end

      # Alias del método de igualdad.
      alias eql? ==

      # Calcula el código hash del recurso.
      #
      # Utiliza la clase y el identificador para mantener la coherencia
      # con los métodos == y eql?.
      #
      # @return [Integer] código hash del recurso.
      def hash
        [self.class, identificador].hash
      end

      protected

      # Comprueba si un estado pertenece a los estados permitidos.
      #
      # Este método está protegido para que las subclases puedan utilizarlo.
      #
      # @param valor [Symbol] estado que se desea validar.
      # @return [Boolean] true si el estado es válido.
      def estado_valido?(valor)
        ESTADOS.include?(valor)
      end

      private

      # Devuelve el identificador interno del recurso.
      #
      # Este método es privado y solo puede utilizarse dentro de la clase
      # o de sus métodos.
      #
      # @return [String, Integer] identificador del recurso.
      def identificador_interno
        @identificador
      end
    end
  end
end