
# frozen_string_literal: true

# Módulo principal de la gema.
module Emergencias
  # Interpreta los recursos declarados en cada grupo del DSL.
  #
  # Permite crear objetos a partir de los métodos definidos en un hash
  # que relaciona los nombres del DSL con las clases correspondientes.
  class GrupoDSL
    # Inicializa un grupo de recursos.
    #
    # @param destino [Array] colección donde se guardarán los recursos creados.
    # @param definiciones [Hash] relación entre nombres del DSL y clases de recursos.
    def initialize(destino, definiciones)
      @destino = destino
      @definiciones = definiciones
    end

    # Añade al grupo el recurso indicado.
    #
    # Intercepta las llamadas a métodos que no están definidos explícitamente.
    # Si el nombre existe en las definiciones y no se reciben argumentos
    # ni bloques, crea una instancia de la clase correspondiente.
    #
    # @param nombre [Symbol] nombre del recurso solicitado.
    # @param argumentos [Array] argumentos proporcionados al método.
    # @param bloque [Proc, nil] bloque asociado a la llamada.
    # @return [Object] instancia creada o resultado de la llamada original.
    def method_missing(nombre, *argumentos, &bloque)
      clase = @definiciones[nombre]

      return super unless clase && argumentos.empty? && bloque.nil?

      @destino << clase.new
    end

    # Indica qué recursos reconoce el grupo.
    #
    # Permite que respond_to? reconozca los nombres de recursos
    # definidos en el grupo del DSL.
    #
    # @param nombre [Symbol] nombre del método consultado.
    # @param include_private [Boolean] indica si se incluyen métodos privados.
    # @return [Boolean] true si el grupo reconoce el nombre.
    def respond_to_missing?(nombre, include_private = false)
      @definiciones.key?(nombre) || super
    end
  end

  # Construye y almacena la configuración de recursos de emergencia.
  #
  # Proporciona los grupos de áreas de atención, personal y vehículos
  # que pueden configurarse mediante bloques Ruby.
  class DSL
    # Devuelve las colecciones de recursos configuradas.
    #
    # @return [Hash] grupos de áreas, personal y vehículos de emergencia.
    attr_reader :recursos

    # Inicializa las colecciones de recursos vacías.
    #
    # Crea un hash con las tres categorías de recursos disponibles.
    def initialize
      @recursos = {
        areas_atencion: [],
        personal: [],
        vehiculos_emergencia: []
      }
    end

    # Define los recursos del grupo de áreas de atención.
    #
    # Registra las clases disponibles para crear áreas de triaje,
    # reanimación, atención aguda, consulta rápida y observación.
    #
    # @yield bloque DSL donde se declaran las áreas.
    # @return [Array] áreas de atención creadas.
    def areas_atencion(&bloque)
      definiciones = {
        triaje: Recursos::Triaje,
        reanimacion: Recursos::Reanimacion,
        box_atencion_aguda: Recursos::BoxAtencionAguda,
        consulta_rapida: Recursos::ConsultaRapida,
        observacion: Recursos::Observacion
      }

      GrupoDSL.new(@recursos[:areas_atencion], definiciones).instance_eval(&bloque)
    end

    # Define los recursos del grupo de personal.
    #
    # Permite crear los diferentes perfiles profesionales disponibles
    # en el servicio de emergencias.
    #
    # @yield bloque DSL donde se declara el personal.
    # @return [Array] miembros del personal creados.
    def personal(&bloque)
      definiciones = {
        medico_urgencias: Recursos::MedicoUrgencias,
        enfermero: Recursos::Enfermero,
        tcae: Recursos::TCAE,
        tes: Recursos::TES,
        medico_coordinador: Recursos::MedicoCoordinador,
        celador: Recursos::Celador,
        administrativo: Recursos::Administrativo,
        residente: Recursos::Residente,
        estudiante: Recursos::Estudiante,
        piloto: Recursos::Piloto
      }

      GrupoDSL.new(@recursos[:personal], definiciones).instance_eval(&bloque)
    end

    # Define los recursos del grupo de vehículos de emergencia.
    #
    # Permite crear ambulancias SVB y SVA, vehículos de intervención
    # rápida y helicópteros medicalizados.
    #
    # @yield bloque DSL donde se declaran los vehículos.
    # @return [Array] vehículos de emergencia creados.
    def vehiculos_emergencia(&bloque)
      definiciones = {
        ambulancia_svb: Recursos::AmbulanciaSVB,
        ambulancia_sva: Recursos::AmbulanciaSVA,
        vehiculo_intervencion_rapida: Recursos::VehiculoIntervencionRapida,
        helicoptero_medicalizado: Recursos::HelicopteroMedicalizado
      }

      GrupoDSL.new(@recursos[:vehiculos_emergencia], definiciones).instance_eval(&bloque)
    end
  end

  # Punto de entrada del DSL para configurar los recursos de emergencia.
  #
  # Crea una configuración nueva, evalúa el bloque recibido y devuelve
  # las colecciones de recursos creadas.
  #
  # @param bloque [Proc] bloque Ruby que declara los recursos.
  # @return [Hash] colecciones con los recursos configurados.
  def self.configurar(&bloque)
    configuracion = DSL.new
    configuracion.instance_eval(&bloque)
    configuracion.recursos
  end
end

