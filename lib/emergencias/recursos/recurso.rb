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

      # Crea un recurso y lo configura con un bloque opcional.
      #
      # El bloque se ejecuta cuando el recurso ya está completamente
      # construido, también en las subclases. Si no recibe parámetros se
      # evalúa dentro del recurso (instance_eval); si recibe uno, se le
      # pasa el recurso.
      #
      # @param argumentos [Array] argumentos posicionales del constructor.
      # @param opciones [Hash] argumentos con nombre del constructor.
      # @yield [recurso] bloque de configuración opcional.
      # @return [Recurso] recurso creado y configurado.
      def self.new(*argumentos, **opciones, &configuracion)
        recurso = super(*argumentos, **opciones, &nil)
        recurso.configurar(&configuracion) if configuracion
        recurso
      end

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

      # Aplica un bloque de configuración al recurso.
      #
      # @yield [recurso] bloque que modifica el recurso.
      # @return [Recurso] el propio recurso.
      def configurar(&bloque)
        bloque.arity.zero? ? instance_eval(&bloque) : bloque.call(self)
        self
      end

      # Modifica el nombre del recurso.
      #
      # @param nuevo_nombre [String] nuevo nombre, no vacío.
      # @return [String] nombre asignado.
      # @raise [ArgumentError] si el nombre no es un texto no vacío.
      def nombre=(nuevo_nombre)
        unless nuevo_nombre.is_a?(String) && !nuevo_nombre.strip.empty?
          raise ArgumentError, 'El nombre no puede estar vacío'
        end

        @nombre = nuevo_nombre
      end

      # Modifica el identificador del recurso.
      #
      # @param nuevo_identificador [String, Integer] nuevo identificador.
      # @return [String, Integer] identificador asignado.
      # @raise [ArgumentError] si el identificador está vacío.
      def identificador=(nuevo_identificador)
        unless (nuevo_identificador.is_a?(String) || nuevo_identificador.is_a?(Integer)) &&
               !nuevo_identificador.to_s.strip.empty?
          raise ArgumentError, 'El identificador no puede estar vacío'
        end

        @identificador = nuevo_identificador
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
      # La comparación permite ordenar recursos de distintas subclases y
      # es un orden total: los identificadores numéricos van antes que los
      # de texto, los números se ordenan por valor y los textos
      # alfabéticamente. Así min, max y sort de Enumerable funcionan en un
      # servicio con identificadores mixtos, como 101 y 'PE-1'.
      #
      # @param otro [Object] recurso con el que se compara.
      # @return [Integer, nil] -1, 0 o 1 según el orden,
      #   o nil si el objeto no es un recurso.
      def <=>(otro)
        return nil unless otro.is_a?(Recurso)

        clave_de_orden <=> otro.clave_de_orden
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

      protected

      # Clave con la que se ordenan los recursos.
      #
      # Los identificadores numéricos (grupo 0) preceden a los de texto
      # (grupo 1), de modo que identificadores de distinto tipo siempre
      # son comparables.
      #
      # @return [Array] grupo y valor del identificador.
      def clave_de_orden
        identificador.is_a?(Numeric) ? [0, identificador] : [1, identificador.to_s]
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
