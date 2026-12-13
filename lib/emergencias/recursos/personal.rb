# frozen_string_literal: true

# Módulo principal de la gema.
module Emergencias
  # Módulo que agrupa los recursos de la gema.
  module Recursos
    # Clase base para los miembros del personal sanitario y de apoyo.
    #
    # Cada miembro del personal tiene un turno de trabajo y una especialidad.
    # Hereda los atributos y métodos de la clase Recurso.
    class Personal < Recurso
      # Turnos disponibles para el personal.
      TURNOS = %i[manana tarde noche].freeze

      # Atributos de lectura del personal.
      #
      # @return [Symbol] turno de trabajo.
      # @return [String, nil] especialidad del trabajador.
      attr_reader :turno, :especialidad

      # Inicializa un miembro del personal.
      #
      # @param nombre [String] nombre del trabajador.
      # @param identificador [String, Integer] identificador del trabajador.
      # @param estado [Symbol] estado del recurso.
      # @param turno [Symbol] turno de trabajo.
      # @param especialidad [String, nil] especialidad profesional.
      # @raise [ArgumentError] si el turno no es válido.
      def initialize(nombre: 'Personal', identificador: 'PE-0',
                     estado: :libre, turno: :manana, especialidad: nil)
        super(nombre: nombre, identificador: identificador, estado: estado)

        unless TURNOS.include?(turno)
          raise ArgumentError, 'Turno no válido'
        end

        @turno = turno
        @especialidad = especialidad
      end

      # Modifica el turno de trabajo.
      #
      # @param nuevo_turno [Symbol] uno de los valores de TURNOS.
      # @return [Symbol] turno asignado.
      # @raise [ArgumentError] si el turno no es válido.
      def turno=(nuevo_turno)
        raise ArgumentError, 'Turno no válido' unless TURNOS.include?(nuevo_turno)

        @turno = nuevo_turno
      end

      # Modifica la especialidad.
      #
      # @param nueva_especialidad [String, nil] nueva especialidad.
      # @return [String, nil] especialidad asignada.
      def especialidad=(nueva_especialidad)
        @especialidad = nueva_especialidad
      end

      # Devuelve una representación textual del miembro del personal.
      #
      # Añade al texto del recurso el turno y la especialidad.
      #
      # @return [String] descripción del miembro del personal.
      def to_s
        "#{super} - Turno: #{@turno} - Especialidad: #{@especialidad || 'sin especificar'}"
      end
    end

    # Representa al médico encargado de atender urgencias.
    class MedicoUrgencias < Personal
      # Inicializa un médico de urgencias.
      #
      # @param nombre [String] nombre del médico.
      # @param identificador [String, Integer] identificador del médico.
      # @param estado [Symbol] estado del recurso.
      # @param turno [Symbol] turno de trabajo.
      # @param especialidad [String] especialidad médica.
      def initialize(nombre: 'Médico de urgencias', identificador: 'MU-0',
                     estado: :libre, turno: :manana,
                     especialidad: 'Medicina de urgencias')
        super(nombre: nombre, identificador: identificador,
              estado: estado, turno: turno, especialidad: especialidad)
      end
    end

    # Representa al personal de enfermería.
    class Enfermero < Personal
      # Inicializa un miembro del personal de enfermería.
      #
      # @param nombre [String] nombre del enfermero o enfermera.
      # @param identificador [String, Integer] identificador profesional.
      # @param estado [Symbol] estado del recurso.
      # @param turno [Symbol] turno de trabajo.
      # @param especialidad [String] especialidad profesional.
      def initialize(nombre: 'Enfermero/a', identificador: 'EN-0',
                     estado: :libre, turno: :manana,
                     especialidad: 'Enfermería')
        super(nombre: nombre, identificador: identificador,
              estado: estado, turno: turno, especialidad: especialidad)
      end
    end

    # Representa al técnico en cuidados auxiliares de enfermería.
    class TCAE < Personal
      # Inicializa un técnico en cuidados auxiliares de enfermería.
      #
      # @param nombre [String] nombre del trabajador.
      # @param identificador [String, Integer] identificador profesional.
      # @param estado [Symbol] estado del recurso.
      # @param turno [Symbol] turno de trabajo.
      # @param especialidad [String] especialidad profesional.
      def initialize(nombre: 'TCAE', identificador: 'TC-0',
                     estado: :libre, turno: :manana,
                     especialidad: 'Cuidados auxiliares de enfermería')
        super(nombre: nombre, identificador: identificador,
              estado: estado, turno: turno, especialidad: especialidad)
      end
    end

    # Representa al técnico en emergencias sanitarias.
    class TES < Personal
      # Inicializa un técnico en emergencias sanitarias.
      #
      # @param nombre [String] nombre del técnico.
      # @param identificador [String, Integer] identificador profesional.
      # @param estado [Symbol] estado del recurso.
      # @param turno [Symbol] turno de trabajo.
      # @param especialidad [String] especialidad profesional.
      def initialize(nombre: 'TES', identificador: 'TES-0',
                     estado: :libre, turno: :manana,
                     especialidad: 'Emergencias sanitarias')
        super(nombre: nombre, identificador: identificador,
              estado: estado, turno: turno, especialidad: especialidad)
      end
    end

    # Representa al médico coordinador del servicio de emergencias.
    class MedicoCoordinador < Personal
      # Inicializa un médico coordinador.
      #
      # @param nombre [String] nombre del médico.
      # @param identificador [String, Integer] identificador profesional.
      # @param estado [Symbol] estado del recurso.
      # @param turno [Symbol] turno de trabajo.
      # @param especialidad [String] especialidad profesional.
      def initialize(nombre: 'Médico coordinador', identificador: 'MC-0',
                     estado: :libre, turno: :manana,
                     especialidad: 'Coordinación médica')
        super(nombre: nombre, identificador: identificador,
              estado: estado, turno: turno, especialidad: especialidad)
      end
    end

    # Representa al celador o camillero encargado del traslado de pacientes.
    class Celador < Personal
      # Inicializa un celador.
      #
      # @param nombre [String] nombre del trabajador.
      # @param identificador [String, Integer] identificador profesional.
      # @param estado [Symbol] estado del recurso.
      # @param turno [Symbol] turno de trabajo.
      # @param especialidad [String] especialidad profesional.
      def initialize(nombre: 'Celador', identificador: 'CE-0',
                     estado: :libre, turno: :manana,
                     especialidad: 'Traslado de pacientes')
        super(nombre: nombre, identificador: identificador,
              estado: estado, turno: turno, especialidad: especialidad)
      end
    end

    # Representa al personal administrativo del servicio.
    class Administrativo < Personal
      # Inicializa un administrativo.
      #
      # @param nombre [String] nombre del trabajador.
      # @param identificador [String, Integer] identificador profesional.
      # @param estado [Symbol] estado del recurso.
      # @param turno [Symbol] turno de trabajo.
      # @param especialidad [String] especialidad profesional.
      def initialize(nombre: 'Administrativo', identificador: 'AD-0',
                     estado: :libre, turno: :manana,
                     especialidad: 'Admisión')
        super(nombre: nombre, identificador: identificador,
              estado: estado, turno: turno, especialidad: especialidad)
      end
    end

    # Representa al médico residente en formación.
    class Residente < Personal
      # Inicializa un médico residente.
      #
      # @param nombre [String] nombre del residente.
      # @param identificador [String, Integer] identificador profesional.
      # @param estado [Symbol] estado del recurso.
      # @param turno [Symbol] turno de trabajo.
      # @param especialidad [String] especialidad profesional.
      def initialize(nombre: 'Residente', identificador: 'RE-0',
                     estado: :libre, turno: :manana,
                     especialidad: 'Formación sanitaria')
        super(nombre: nombre, identificador: identificador,
              estado: estado, turno: turno, especialidad: especialidad)
      end
    end

    # Representa al estudiante que realiza formación sanitaria.
    class Estudiante < Personal
      # Inicializa un estudiante.
      #
      # @param nombre [String] nombre del estudiante.
      # @param identificador [String, Integer] identificador profesional.
      # @param estado [Symbol] estado del recurso.
      # @param turno [Symbol] turno de trabajo.
      # @param especialidad [String] especialidad formativa.
      def initialize(nombre: 'Estudiante', identificador: 'ES-0',
                     estado: :libre, turno: :manana,
                     especialidad: 'Formación sanitaria')
        super(nombre: nombre, identificador: identificador,
              estado: estado, turno: turno, especialidad: especialidad)
      end
    end

    # Representa al piloto de un helicóptero medicalizado.
    class Piloto < Personal
      # Inicializa un piloto.
      #
      # @param nombre [String] nombre del piloto.
      # @param identificador [String, Integer] identificador profesional.
      # @param estado [Symbol] estado del recurso.
      # @param turno [Symbol] turno de trabajo.
      # @param especialidad [String] especialidad profesional.
      def initialize(nombre: 'Piloto', identificador: 'PI-0',
                     estado: :libre, turno: :manana,
                     especialidad: 'Pilotaje')
        super(nombre: nombre, identificador: identificador,
              estado: estado, turno: turno, especialidad: especialidad)
      end
    end
  end
end
