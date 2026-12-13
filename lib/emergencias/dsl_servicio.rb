# frozen_string_literal: true

require 'time'

# Módulo principal de la gema.
module Emergencias
  # Constructores del DSL declarativo de servicios de urgencias.
  #
  # Cada bloque del DSL se evalúa con instance_eval sobre un constructor,
  # de modo que los programas de usuario no reciben el objeto como
  # parámetro. Los métodos de declaración de cada constructor se generan
  # con class_eval.
  module Declarativo
    # Estados de recurso admitidos por el DSL.
    ESTADOS = Recursos::Recurso::ESTADOS

    # Clases de área de atención según el símbolo :tipo del DSL.
    TIPOS_AREA = {
      triaje: Recursos::Triaje,
      reanimacion: Recursos::Reanimacion,
      atencion_aguda: Recursos::BoxAtencionAguda,
      atencion_rapida: Recursos::ConsultaRapida,
      observacion: Recursos::Observacion
    }.freeze

    # Clases de personal según el símbolo :rol del DSL.
    ROLES = {
      medico: Recursos::MedicoUrgencias,
      enfermero: Recursos::Enfermero,
      tcae: Recursos::TCAE,
      tes: Recursos::TES,
      coordinador: Recursos::MedicoCoordinador,
      otro: Recursos::Personal
    }.freeze

    # Clases de vehículo según el símbolo :tipo del DSL.
    TIPOS_VEHICULO = {
      soporte_vital_basico: Recursos::AmbulanciaSVB,
      soporte_vital_avanzado: Recursos::AmbulanciaSVA,
      intervencion_rapida: Recursos::VehiculoIntervencionRapida,
      helicoptero: Recursos::HelicopteroMedicalizado
    }.freeze

    # Niveles de triaje según el símbolo :nivel del DSL.
    NIVELES = {
      set_1: NIVEL_I, set_2: NIVEL_II, set_3: NIVEL_III,
      set_4: NIVEL_IV, set_5: NIVEL_V
    }.freeze

    # Elemento declarado en el DSL: tipo de elemento y nombre.
    Descripcion = Struct.new(:tipo, :nombre) do
      # Texto que identifica el elemento en los mensajes de error.
      #
      # @return [String] tipo y nombre del elemento.
      def to_s
        "#{tipo} '#{nombre}'"
      end
    end

    # Base común de los constructores del DSL.
    #
    # Guarda los datos declarados en el bloque y comprueba que no falte
    # ninguno obligatorio.
    class Constructor
      # Declara los métodos del DSL que guardan un valor.
      #
      # Genera con class_eval un método por cada nombre; llamarlo con un
      # valor lo almacena y llamarlo sin argumentos lo devuelve.
      #
      # @param nombres [Array<Symbol>] atributos que admite el bloque.
      # @return [void]
      def self.atributos(*nombres)
        nombres.each do |nombre|
          class_eval do
            define_method(nombre) do |*valor|
              return @datos[nombre] if valor.empty?

              @datos[nombre] = valor.first
            end
          end
        end
      end

      # Inicializa el constructor.
      #
      # @param descripcion [Descripcion] elemento que se declara; da el
      #   nombre del recurso y el texto de los mensajes de error.
      def initialize(descripcion)
        @descripcion = descripcion
        @datos = {}
      end

      # Evalúa el bloque del DSL dentro del constructor.
      #
      # @yield bloque con las declaraciones.
      # @return [Constructor] el propio constructor.
      def evaluar(&bloque)
        instance_eval(&bloque) if bloque
        self
      end

      private

      # Obtiene un dato obligatorio.
      #
      # @param clave [Symbol] dato que se necesita.
      # @return [Object] valor declarado.
      # @raise [ArgumentError] si el dato no se ha declarado.
      def requerido(clave)
        @datos.fetch(clave) do
          raise ArgumentError, "Falta '#{clave}' en #{@descripcion}"
        end
      end

      # Obtiene la clase asociada a un símbolo del DSL.
      #
      # @param tabla [Hash<Symbol, Class>] símbolos admitidos.
      # @param clave [Symbol] símbolo declarado.
      # @return [Class] clase correspondiente.
      # @raise [ArgumentError] si el símbolo no está admitido.
      def clase_de(tabla, clave)
        tabla.fetch(clave) do
          raise ArgumentError,
                "Valor '#{clave}' no válido en #{@descripcion}; " \
                "admitidos: #{tabla.keys.join(', ')}"
        end
      end

      # Resuelve una lista que puede darse como argumentos o como bloque.
      #
      # @param valores [Array] valores recibidos como argumentos.
      # @param bloque [Proc, nil] bloque que devuelve valores.
      # @return [Array] lista plana de valores.
      def lista(valores, bloque)
        valores = [bloque.call] if bloque && valores.empty?
        valores.flatten
      end
    end

    # Constructor de áreas de atención.
    class ConstructorArea < Constructor
      atributos :identificador, :estado, :tipo, :camas

      # Declara los niveles de triaje que admite el área.
      #
      # @param niveles [Array<Integer>] niveles SET.
      # @yield bloque opcional que devuelve los niveles.
      # @return [Array<Integer>] niveles declarados.
      def niveles_triaje(*niveles, &bloque)
        @datos[:niveles_triaje] = lista(niveles, bloque)
      end

      # Crea el área declarada.
      #
      # @return [Recursos::AreaAtencion] área configurada.
      def construir
        niveles = @datos[:niveles_triaje]

        clase_de(TIPOS_AREA, requerido(:tipo)).new(
          nombre: @descripcion.nombre, identificador: requerido(:identificador),
          estado: requerido(:estado), numero_camas: requerido(:camas)
        ) { |area| area.niveles_compatibles = niveles if niveles }
      end
    end

    # Constructor de personal.
    class ConstructorPersona < Constructor
      atributos :identificador, :estado, :rol, :turno

      # Crea el profesional declarado.
      #
      # @return [Recursos::Personal] profesional creado.
      def construir
        clase_de(ROLES, requerido(:rol)).new(
          nombre: @descripcion.nombre, identificador: requerido(:identificador),
          estado: requerido(:estado), turno: requerido(:turno)
        )
      end
    end

    # Constructor de vehículos.
    class ConstructorVehiculo < Constructor
      atributos :identificador, :estado, :tipo, :base_de_operaciones

      # Inicializa el constructor de un vehículo.
      #
      # @param descripcion [Descripcion] elemento que se declara.
      # @param buscar_personal [Proc] función que devuelve el profesional
      #   con el identificador recibido o lanza ArgumentError.
      def initialize(descripcion, buscar_personal)
        super(descripcion)
        @buscar_personal = buscar_personal
      end

      # Declara la tripulación mediante identificadores de personal.
      #
      # @param identificadores [Array<Integer>] identificadores declarados.
      # @yield bloque opcional que devuelve los identificadores.
      # @return [Array<Integer>] identificadores declarados.
      def tripulacion(*identificadores, &bloque)
        @datos[:tripulacion] = lista(identificadores, bloque)
      end

      # Crea el vehículo declarado.
      #
      # @return [Recursos::VehiculoEmergencia] vehículo creado.
      def construir
        tripulantes = requerido(:tripulacion).map(&@buscar_personal)

        clase_de(TIPOS_VEHICULO, requerido(:tipo)).new(
          nombre: @descripcion.nombre, identificador: requerido(:identificador),
          estado: requerido(:estado), tripulacion: tripulantes,
          base_operaciones: requerido(:base_de_operaciones)
        )
      end
    end

    # Constructor de pacientes.
    class ConstructorPaciente < Constructor
      atributos :identificador, :estado, :nivel, :hora

      # Crea el paciente declarado.
      #
      # @return [Array(Paciente, Time)] paciente y hora de clasificación.
      def construir
        paciente = Paciente.new(
          nombre: @descripcion.nombre, identificador: requerido(:identificador),
          estado: requerido(:estado),
          nivel_triaje: clase_de(NIVELES, requerido(:nivel))
        )

        [paciente, Time.parse(requerido(:hora))]
      end
    end

    # Constructor del servicio de urgencias.
    #
    # Evalúa el bloque principal y registra en el servicio cada elemento
    # declarado con area, persona, vehiculo y paciente.
    class ConstructorServicio
      # @return [ServicioUrgencias] servicio que se está construyendo.
      attr_reader :servicio

      # Inicializa el constructor con un servicio vacío.
      #
      # @param nombre [String] nombre del servicio.
      # @param identificador [Integer] identificador del servicio.
      def initialize(nombre, identificador)
        @servicio = ServicioUrgencias.new(nombre: nombre, identificador: identificador)
      end

      # Evalúa el bloque principal del DSL.
      #
      # @yield bloque con las declaraciones del servicio.
      # @return [ServicioUrgencias] servicio construido.
      def evaluar(&bloque)
        instance_eval(&bloque) if bloque
        @servicio
      end

      # Declara un área de atención.
      #
      # @param nombre [String] nombre del área.
      # @yield bloque con los datos del área.
      # @return [Recursos::AreaAtencion] área registrada.
      def area(nombre:, &bloque)
        registrar(ConstructorArea, 'área', nombre, &bloque)
      end

      # Declara un miembro del personal.
      #
      # @param nombre [String] nombre del profesional.
      # @yield bloque con los datos del profesional.
      # @return [Recursos::Personal] profesional registrado.
      def persona(nombre:, &bloque)
        registrar(ConstructorPersona, 'persona', nombre, &bloque)
      end

      # Declara un vehículo de emergencia.
      #
      # @param nombre [String] nombre del vehículo.
      # @yield bloque con los datos del vehículo.
      # @return [Recursos::VehiculoEmergencia] vehículo registrado.
      def vehiculo(nombre:, &bloque)
        buscar = lambda do |identificador|
          @servicio.personal.find { |miembro| miembro.identificador == identificador } ||
            raise(ArgumentError, "La tripulación usa el identificador #{identificador}, " \
                                 'que no es de ningún profesional declarado')
        end

        registrar(ConstructorVehiculo, 'vehículo', nombre, buscar, &bloque)
      end

      # Declara un paciente y lo admite en un área compatible.
      #
      # @param nombre [String] nombre del paciente.
      # @yield bloque con los datos del paciente.
      # @return [Paciente] paciente admitido.
      def paciente(nombre:, &bloque)
        descripcion = Descripcion.new('paciente', nombre)
        paciente, hora = ConstructorPaciente.new(descripcion).evaluar(&bloque).construir
        @servicio.admitir_paciente(paciente, hora_clasificacion: hora)
        paciente
      end

      private

      # Crea un recurso con su constructor y lo registra sin duplicados.
      #
      # @param constructor [Class] clase del constructor del recurso.
      # @param tipo [String] tipo de elemento para los mensajes de error.
      # @param nombre [String] nombre del recurso.
      # @param extra [Array] argumentos adicionales del constructor.
      # @return [Recursos::Recurso] recurso registrado.
      # @raise [ArgumentError] si el recurso ya estaba declarado.
      def registrar(constructor, tipo, nombre, *extra, &bloque)
        descripcion = Descripcion.new(tipo, nombre)
        recurso = constructor.new(descripcion, *extra).evaluar(&bloque).construir

        if @servicio.any? { |existente| existente == recurso }
          raise ArgumentError, "Identificador repetido en #{descripcion}"
        end

        @servicio.registrar_recurso(recurso)
      end
    end
  end

  # Define y evalúa un servicio de urgencias con la sintaxis del DSL.
  #
  # @example
  #   servicio = Emergencias.servicio_urgencias nombre: 'Hospital', identificador: 1 do
  #     area nombre: 'Triaje A' do
  #       identificador 101
  #       estado :libre
  #       tipo :triaje
  #       camas 4
  #       niveles_triaje 1, 2, 3
  #     end
  #   end
  #
  # @param nombre [String] nombre del servicio.
  # @param identificador [Integer] identificador del servicio.
  # @yield bloque con las áreas, personas, vehículos y pacientes.
  # @return [ServicioUrgencias] servicio construido.
  def self.servicio_urgencias(nombre:, identificador:, &bloque)
    Declarativo::ConstructorServicio.new(nombre, identificador).evaluar(&bloque)
  end

  # Permite escribir servicio_urgencias sin prefijo.
  #
  # Se incluye en el programa de usuario con include Emergencias::Sintaxis.
  module Sintaxis
    # Delegado de Emergencias.servicio_urgencias.
    #
    # @param nombre [String] nombre del servicio.
    # @param identificador [Integer] identificador del servicio.
    # @yield bloque del DSL.
    # @return [ServicioUrgencias] servicio construido.
    def servicio_urgencias(nombre:, identificador:, &bloque)
      Emergencias.servicio_urgencias(nombre: nombre, identificador: identificador, &bloque)
    end
  end
end
