
# frozen_string_literal: true

# Módulo principal de la gema Emergencias.
module Emergencias
  # Agrupa las clases que representan los recursos del servicio de emergencias.
  module Recursos
    # Clase base de la jerarquía de recursos de emergencias.
    #
    # Define las características comunes de las áreas de atención,
    # los miembros del personal y los vehículos de emergencia.
    #
    # Cada recurso dispone de un nombre, un identificador y un estado.
    # Los estados permitidos son libre, ocupado y no disponible.
    #
    # La igualdad entre recursos se determina por su clase y su identificador.
    #
    # @example Crear un recurso
    #   recurso = Emergencias::Recursos::Recurso.new(
    #     nombre: 'Recurso de prueba',
    #     identificador: 'R-1',
    #     estado: :libre
    #   )
    #
    # @attr_reader nombre [String] nombre del recurso.
    # @attr_reader identificador [String, Integer] identificador del recurso.
    # @attr_reader estado [Symbol] estado actual del recurso.
    class Recurso
      # Estados admitidos para los recursos.
      #
      # @return [Array<Symbol>] estados libre, ocupado y no disponible.
      ESTADOS = %i[libre ocupado no_disponible].freeze

      # Nombre, identificador y estado del recurso.
      attr_reader :nombre, :identificador, :estado

      # Inicializa un recurso.
      #
      # @param nombre [String] nombre descriptivo del recurso.
      # @param identificador [String, Integer] identificador único del recurso.
      # @param estado [Symbol] estado inicial del recurso.
      # @raise [ArgumentError] si el estado no pertenece a ESTADOS.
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
      # @raise [ArgumentError] si el estado no es válido.
      # @return [Symbol] estado asignado.
      def estado=(nuevo_estado)
        unless estado_valido?(nuevo_estado)
          raise ArgumentError, 'Estado de recurso no válido'
        end

        @estado = nuevo_estado
      end

      # Devuelve una representación textual del recurso.
      #
      # @return [String] descripción con el tipo, nombre, identificador y estado.
      def to_s
        "#{self.class.name.split('::').last}: #{@nombre} " \
          "(#{@identificador}) - Estado: #{@estado}"
      end

      # Comprueba la igualdad entre dos recursos.
      #
      # Dos recursos son iguales si pertenecen exactamente a la misma clase
      # y tienen el mismo identificador.
      #
      # @param otro [Object] objeto que se desea comparar.
      # @return [Boolean] true si ambos recursos son iguales; false en otro caso.
      def ==(otro)
        otro.instance_of?(self.class) && identificador == otro.identificador
      end

      # Alias de igualdad utilizado por las colecciones de Ruby.
      alias eql? ==

      # Calcula el valor hash del recurso.
      #
      # Utiliza la clase y el identificador para mantener la coherencia
      # con los métodos == y eql?.
      #
      # @return [Integer] valor hash del recurso.
      def hash
        [self.class, identificador].hash
      end

      protected

      # Comprueba si un estado pertenece a los estados permitidos.
      #
      # Este método está protegido para que pueda ser utilizado
      # por las clases derivadas.
      #
      # @param valor [Symbol] estado que se desea comprobar.
      # @return [Boolean] true si el estado es válido.
      def estado_valido?(valor)
        ESTADOS.include?(valor)
      end

      private

      # Devuelve el identificador interno del recurso.
      #
      # Este método es privado y solo puede utilizarse desde la propia clase.
      #
      # @return [String, Integer] identificador interno.
      def identificador_interno
        @identificador
      end
    end
  end
end

