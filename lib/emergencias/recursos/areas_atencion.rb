# frozen_string_literal: true

# Módulo principal de la gema.
module Emergencias
  # Módulo que agrupa los recursos de la gema.
  module Recursos
    # Clase base para las diferentes áreas de atención.
    #
    # Cada área dispone de un número de camas, unos niveles SET compatibles
    # y una colección de pacientes asignados.
    class AreaAtencion < Recurso
      # Atributos de lectura del área de atención.
      #
      # @return [Integer] número de camas del área.
      # @return [Array<Integer>] niveles SET compatibles.
      # @return [Array<Paciente>] pacientes asignados.
      attr_reader :numero_camas, :niveles_compatibles, :pacientes_asignados

      # Inicializa un área de atención.
      #
      # @param nombre [String] nombre del área.
      # @param identificador [String, Integer] identificador del área.
      # @param estado [Symbol] estado del recurso.
      # @param numero_camas [Integer] número de camas disponibles.
      # @param niveles_compatibles [Array<Integer>] niveles SET admitidos.
      # @raise [ArgumentError] si el número de camas no es un entero positivo.
      def initialize(nombre: 'Área de atención', identificador: 'A-0',
                     estado: :libre, numero_camas: 1,
                     niveles_compatibles: [])
        super(nombre: nombre, identificador: identificador, estado: estado)

        unless numero_camas.is_a?(Integer) && numero_camas.positive?
          raise ArgumentError, 'El número de camas debe ser un entero positivo'
        end

        @numero_camas = numero_camas
        @niveles_compatibles = niveles_compatibles.freeze
        @pacientes_asignados = []
      end

      # Modifica el número de camas del área.
      #
      # @param camas [Integer] nuevo número de camas.
      # @return [Integer] número de camas asignado.
      # @raise [ArgumentError] si no es un entero positivo o es inferior
      #   al número de pacientes ya asignados.
      def numero_camas=(camas)
        unless camas.is_a?(Integer) && camas.positive?
          raise ArgumentError, 'El número de camas debe ser un entero positivo'
        end

        if camas < @pacientes_asignados.length
          raise ArgumentError, 'Hay más pacientes asignados que camas'
        end

        @numero_camas = camas
      end

      # Modifica los niveles SET compatibles con el área.
      #
      # @param niveles [Array<Integer>] niveles entre NIVEL_I y NIVEL_V.
      # @return [Array<Integer>] niveles asignados.
      # @raise [ArgumentError] si algún nivel no es válido.
      def niveles_compatibles=(niveles)
        validos = [NIVEL_I, NIVEL_II, NIVEL_III, NIVEL_IV, NIVEL_V]

        unless niveles.is_a?(Array) && niveles.all? { |nivel| validos.include?(nivel) }
          raise ArgumentError, 'Los niveles de triaje no son válidos'
        end

        @niveles_compatibles = niveles.dup.freeze
      end

      # Comprueba si un nivel SET es compatible con el área.
      #
      # @param nivel [Integer] nivel de triaje que se desea comprobar.
      # @return [Boolean] true si el nivel es compatible.
      def compatible_con?(nivel)
        @niveles_compatibles.include?(nivel)
      end

      # Asigna un paciente al área si existe capacidad y compatibilidad.
      #
      # Primero comprueba que el nivel SET del paciente sea compatible
      # y después verifica que queden camas disponibles.
      #
      # @param paciente [Paciente] paciente que se desea asignar.
      # @raise [ArgumentError] si el nivel de triaje es incompatible.
      # @raise [ArgumentError] si el paciente ya está asignado al área.
      # @raise [ArgumentError] si el área no tiene camas disponibles.
      # @return [Paciente] paciente asignado.
      def asignar_paciente(paciente)
        unless compatible_con?(paciente.nivel_triaje)
          raise ArgumentError, 'Nivel de triaje incompatible con el área'
        end

        if @pacientes_asignados.include?(paciente)
          raise ArgumentError, 'El paciente ya está asignado al área'
        end

        if @pacientes_asignados.length >= @numero_camas
          raise ArgumentError, 'El área no tiene camas disponibles'
        end

        @pacientes_asignados << paciente
        paciente
      end

      # Devuelve una representación textual del área.
      #
      # Añade al texto del recurso las camas, los niveles SET compatibles
      # y los pacientes asignados.
      #
      # @return [String] descripción del área de atención.
      def to_s
        "#{super} - Camas: #{@numero_camas} - " \
          "Niveles SET: #{@niveles_compatibles.join(', ')} - " \
          "Pacientes asignados: #{@pacientes_asignados.length}"
      end
    end

    # Área destinada a la clasificación inicial de los pacientes.
    #
    # Admite los niveles SET II, III, IV y V.
    class Triaje < AreaAtencion
      # Inicializa el área de triaje.
      #
      # @param nombre [String] nombre del área.
      # @param identificador [String, Integer] identificador del área.
      # @param estado [Symbol] estado del recurso.
      # @param numero_camas [Integer] número de camas disponibles.
      def initialize(nombre: 'Triaje', identificador: 'TR-0',
                     estado: :libre, numero_camas: 1)
        super(nombre: nombre, identificador: identificador, estado: estado,
              numero_camas: numero_camas,
              niveles_compatibles: [NIVEL_II, NIVEL_III, NIVEL_IV, NIVEL_V])
      end
    end

    # Área destinada a la atención inmediata de pacientes críticos.
    #
    # Solo admite pacientes de nivel SET I.
    class Reanimacion < AreaAtencion
      # Inicializa el área de reanimación.
      #
      # @param nombre [String] nombre del área.
      # @param identificador [String, Integer] identificador del área.
      # @param estado [Symbol] estado del recurso.
      # @param numero_camas [Integer] número de camas disponibles.
      def initialize(nombre: 'Reanimación', identificador: 'REA-0',
                     estado: :libre, numero_camas: 1)
        super(nombre: nombre, identificador: identificador, estado: estado,
              numero_camas: numero_camas, niveles_compatibles: [NIVEL_I])
      end
    end

    # Área destinada a pacientes que requieren atención aguda.
    #
    # Admite pacientes de nivel SET II y III.
    class BoxAtencionAguda < AreaAtencion
      # Inicializa un box de atención aguda.
      #
      # @param nombre [String] nombre del área.
      # @param identificador [String, Integer] identificador del área.
      # @param estado [Symbol] estado del recurso.
      # @param numero_camas [Integer] número de camas disponibles.
      def initialize(nombre: 'Box de atención aguda', identificador: 'BOX-0',
                     estado: :libre, numero_camas: 1)
        super(nombre: nombre, identificador: identificador, estado: estado,
              numero_camas: numero_camas,
              niveles_compatibles: [NIVEL_II, NIVEL_III])
      end
    end

    # Área destinada a consultas de menor urgencia.
    #
    # Admite pacientes de nivel SET IV y V.
    class ConsultaRapida < AreaAtencion
      # Inicializa el área de consulta rápida.
      #
      # @param nombre [String] nombre del área.
      # @param identificador [String, Integer] identificador del área.
      # @param estado [Symbol] estado del recurso.
      # @param numero_camas [Integer] número de camas disponibles.
      def initialize(nombre: 'Consulta rápida', identificador: 'CR-0',
                     estado: :libre, numero_camas: 1)
        super(nombre: nombre, identificador: identificador, estado: estado,
              numero_camas: numero_camas,
              niveles_compatibles: [NIVEL_IV, NIVEL_V])
      end
    end

    # Área destinada a la observación de pacientes.
    #
    # Admite pacientes de nivel SET II, III, IV y V.
    class Observacion < AreaAtencion
      # Inicializa el área de observación.
      #
      # @param nombre [String] nombre del área.
      # @param identificador [String, Integer] identificador del área.
      # @param estado [Symbol] estado del recurso.
      # @param numero_camas [Integer] número de camas disponibles.
      def initialize(nombre: 'Observación', identificador: 'OBS-0',
                     estado: :libre, numero_camas: 1)
        super(nombre: nombre, identificador: identificador, estado: estado,
              numero_camas: numero_camas,
              niveles_compatibles: [NIVEL_II, NIVEL_III, NIVEL_IV, NIVEL_V])
      end
    end
  end
end
