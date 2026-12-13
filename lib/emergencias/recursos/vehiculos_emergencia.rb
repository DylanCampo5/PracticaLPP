# frozen_string_literal: true

# Módulo principal de la gema.
module Emergencias
  # Módulo que agrupa los recursos de la gema.
  module Recursos
    # Clase base para los vehículos de emergencia.
    #
    # Cada vehículo dispone de una base de operaciones y una tripulación.
    # Las clases especializadas establecen los requisitos de dicha tripulación.
    class VehiculoEmergencia < Recurso
      # Atributos de lectura del vehículo.
      #
      # @return [String] base de operaciones del vehículo.
      # @return [Array<Personal>] miembros de la tripulación.
      attr_reader :base_operaciones, :tripulacion

      # Roles que debe incluir como mínimo la tripulación del vehículo.
      #
      # Es la única definición de la dotación mínima de cada tipo de
      # vehículo. La validación de la tripulación y el indicador de
      # cobertura de vehículos la consultan en lugar de duplicarla.
      # Cada subclase redefine este método.
      #
      # @return [Array<Class>] clases de personal exigidas, una por puesto.
      def self.roles_minimos
        []
      end

      # Inicializa un vehículo de emergencia.
      #
      # @param nombre [String] nombre del vehículo.
      # @param identificador [String, Integer] identificador del vehículo.
      # @param estado [Symbol] estado del recurso.
      # @param base_operaciones [String] ubicación de la base.
      # @param tripulacion [Array<Personal>] miembros de la tripulación.
      # @raise [ArgumentError] si la tripulación no es un array.
      def initialize(nombre: 'Vehículo de emergencia', identificador: 'VE-0',
                     estado: :libre, base_operaciones: 'Base central',
                     tripulacion: [])
        super(nombre: nombre, identificador: identificador, estado: estado)

        unless tripulacion.is_a?(Array)
          raise ArgumentError, 'La tripulación debe ser un array'
        end

        @base_operaciones = base_operaciones
        @tripulacion = tripulacion.dup
        validar_tripulacion!
      end

      # Modifica la base de operaciones del vehículo.
      #
      # @param base [String] nueva base de operaciones.
      # @return [String] base asignada.
      # @raise [ArgumentError] si la base está vacía.
      def base_operaciones=(base)
        unless base.is_a?(String) && !base.strip.empty?
          raise ArgumentError, 'La base de operaciones no puede estar vacía'
        end

        @base_operaciones = base
      end

      # Devuelve una representación textual del vehículo.
      #
      # Añade al texto del recurso la base de operaciones y la tripulación.
      #
      # @return [String] descripción del vehículo de emergencia.
      def to_s
        nombres = @tripulacion.map(&:nombre).join(', ')
        "#{super} - Base: #{@base_operaciones} - Tripulación: #{nombres}"
      end

      # Añade un miembro a la tripulación.
      #
      # Comprueba que el miembro pertenece al personal y que, después
      # de añadirlo, la tripulación sigue cumpliendo los requisitos.
      # Si la validación falla, restaura la tripulación anterior.
      #
      # @param miembro [Personal] persona que se desea incorporar.
      # @return [Personal] miembro añadido.
      # @raise [ArgumentError] si el miembro no pertenece al personal
      #   o si la tripulación no cumple los requisitos del vehículo.
      def agregar_tripulante(miembro)
        unless miembro.is_a?(Personal)
          raise ArgumentError, 'El tripulante debe pertenecer al personal'
        end

        tripulacion_anterior = @tripulacion

        @tripulacion = @tripulacion + [miembro] unless @tripulacion.include?(miembro)

        begin
          validar_tripulacion!
        rescue StandardError
          @tripulacion = tripulacion_anterior
          raise
        end

        miembro
      end

      private

      # Comprueba si la tripulación incluye todos los roles mínimos.
      #
      # @return [Boolean] true si hay al menos un miembro de cada rol exigido.
      def cumple_roles_minimos?
        self.class.roles_minimos.all? do |rol|
          @tripulacion.any? { |miembro| miembro.is_a?(rol) }
        end
      end

      # Comprueba que la tripulación cumple los requisitos del vehículo.
      #
      # Este método se redefine en las subclases para indicar el mensaje
      # de error de cada tipo de vehículo. Los roles exigidos se obtienen
      # de roles_minimos.
      #
      # @return [nil] no realiza validaciones en la clase base.
      def validar_tripulacion!
        return
      end
    end

    # Representa una ambulancia de soporte vital básico.
    #
    # Su tripulación debe contar al menos con un técnico en emergencias
    # sanitarias (TES).
    class AmbulanciaSVB < VehiculoEmergencia
      # Roles mínimos de la tripulación.
      #
      # @return [Array<Class>] un TES.
      def self.roles_minimos
        [TES]
      end

      # Inicializa una ambulancia de soporte vital básico.
      #
      # @param nombre [String] nombre de la ambulancia.
      # @param identificador [String, Integer] identificador de la ambulancia.
      # @param estado [Symbol] estado del recurso.
      # @param base_operaciones [String] ubicación de la base.
      # @param tripulacion [Array<Personal>] miembros de la tripulación.
      def initialize(nombre: 'Ambulancia SVB', identificador: 'SVB-0',
                     estado: :libre, base_operaciones: 'Base central',
                     tripulacion: [TES.new])
        super(nombre: nombre, identificador: identificador,
              estado: estado, base_operaciones: base_operaciones,
              tripulacion: tripulacion)
      end

      private

      # Valida que la ambulancia SVB tenga al menos un TES.
      #
      # @raise [ArgumentError] si no hay ningún TES en la tripulación.
      def validar_tripulacion!
        return if cumple_roles_minimos?

        raise ArgumentError, 'Una ambulancia SVB necesita al menos un TES'
      end
    end

    # Representa una ambulancia de soporte vital avanzado.
    #
    # Necesita un médico de urgencias, un enfermero y un TES.
    class AmbulanciaSVA < VehiculoEmergencia
      # Roles mínimos de la tripulación.
      #
      # @return [Array<Class>] médico de urgencias, enfermero y TES.
      def self.roles_minimos
        [MedicoUrgencias, Enfermero, TES]
      end

      # Inicializa una ambulancia de soporte vital avanzado.
      #
      # @param nombre [String] nombre de la ambulancia.
      # @param identificador [String, Integer] identificador de la ambulancia.
      # @param estado [Symbol] estado del recurso.
      # @param base_operaciones [String] ubicación de la base.
      # @param tripulacion [Array<Personal>] miembros de la tripulación.
      def initialize(nombre: 'Ambulancia SVA', identificador: 'SVA-0',
                     estado: :libre, base_operaciones: 'Base central',
                     tripulacion: [MedicoUrgencias.new, Enfermero.new, TES.new])
        super(nombre: nombre, identificador: identificador,
              estado: estado, base_operaciones: base_operaciones,
              tripulacion: tripulacion)
      end

      private

      # Valida que la ambulancia SVA tenga médico, enfermero y TES.
      #
      # @raise [ArgumentError] si falta alguno de los perfiles requeridos.
      def validar_tripulacion!
        return if cumple_roles_minimos?

        raise ArgumentError, 'Una ambulancia SVA necesita médico, enfermero y TES'
      end
    end

    # Representa un vehículo de intervención rápida.
    #
    # Su tripulación debe contar con un médico de urgencias y un enfermero.
    class VehiculoIntervencionRapida < VehiculoEmergencia
      # Roles mínimos de la tripulación.
      #
      # @return [Array<Class>] médico de urgencias y enfermero.
      def self.roles_minimos
        [MedicoUrgencias, Enfermero]
      end

      # Inicializa un vehículo de intervención rápida.
      #
      # @param nombre [String] nombre del vehículo.
      # @param identificador [String, Integer] identificador del vehículo.
      # @param estado [Symbol] estado del recurso.
      # @param base_operaciones [String] ubicación de la base.
      # @param tripulacion [Array<Personal>] miembros de la tripulación.
      def initialize(nombre: 'Vehículo de intervención rápida', identificador: 'VIR-0',
                     estado: :libre, base_operaciones: 'Base central',
                     tripulacion: [MedicoUrgencias.new, Enfermero.new])
        super(nombre: nombre, identificador: identificador,
              estado: estado, base_operaciones: base_operaciones,
              tripulacion: tripulacion)
      end

      private

      # Valida que el vehículo tenga médico y enfermero.
      #
      # @raise [ArgumentError] si falta alguno de los perfiles requeridos.
      def validar_tripulacion!
        return if cumple_roles_minimos?

        raise ArgumentError, 'Un VIR necesita médico y enfermero'
      end
    end

    # Representa un helicóptero medicalizado.
    #
    # Su tripulación debe contar con un médico de urgencias,
    # un enfermero y un piloto.
    class HelicopteroMedicalizado < VehiculoEmergencia
      # Roles mínimos de la tripulación.
      #
      # @return [Array<Class>] médico de urgencias, enfermero y piloto.
      def self.roles_minimos
        [MedicoUrgencias, Enfermero, Piloto]
      end

      # Inicializa un helicóptero medicalizado.
      #
      # @param nombre [String] nombre del helicóptero.
      # @param identificador [String, Integer] identificador del helicóptero.
      # @param estado [Symbol] estado del recurso.
      # @param base_operaciones [String] ubicación de la base o helipuerto.
      # @param tripulacion [Array<Personal>] miembros de la tripulación.
      def initialize(nombre: 'Helicóptero medicalizado', identificador: 'HM-0',
                     estado: :libre, base_operaciones: 'Helipuerto central',
                     tripulacion: [MedicoUrgencias.new, Enfermero.new, Piloto.new])
        super(nombre: nombre, identificador: identificador,
              estado: estado, base_operaciones: base_operaciones,
              tripulacion: tripulacion)
      end

      private

      # Valida que el helicóptero tenga médico, enfermero y piloto.
      #
      # @raise [ArgumentError] si falta alguno de los perfiles requeridos.
      def validar_tripulacion!
        return if cumple_roles_minimos?

        raise ArgumentError, 'El helicóptero necesita médico, enfermero y piloto'
      end
    end
  end
end
