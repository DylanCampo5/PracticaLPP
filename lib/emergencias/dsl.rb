# frozen_string_literal: true

# Módulo principal de la gema.
module Emergencias
  # Interpreta los recursos declarados en cada grupo del DSL.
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
    def method_missing(nombre, *argumentos, &bloque)
      clase = @definiciones[nombre]

      return super unless clase && argumentos.empty? && bloque.nil?

      @destino << clase.new
    end

    # Indica qué recursos reconoce el grupo.
    def respond_to_missing?(nombre, include_private = false)
      @definiciones.key?(nombre) || super
    end
  end

  # Construye y almacena la configuración de recursos de emergencia.
  class DSL
    # Devuelve las colecciones de recursos configuradas.
    # @return [Hash] grupos de áreas, personal y vehículos de emergencia.
    attr_reader :recursos

    # Inicializa las colecciones de recursos vacías.
    def initialize
      @recursos = {
        areas_atencion: [],
        personal: [],
        vehiculos_emergencia: []
      }
    end

    # Define los recursos del grupo de áreas de atención.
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
    def personal(&bloque)
      definiciones = {
        medico_urgencias: Recursos::MedicoUrgencias,
        enfermero: Recursos::Enfermero,
        tcae: Recursos::TCAE,
        tes: Recursos::TES,
        medico_coordinador: Recursos::MedicoCoordinador,
        celador: Recursos::Celador
      }

      GrupoDSL.new(@recursos[:personal], definiciones).instance_eval(&bloque)
    end

    # Define los recursos del grupo de vehículos de emergencia.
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
  # @param bloque [Proc] bloque Ruby que declara los recursos.
  # @return [Hash] colecciones con los recursos configurados.
  def self.configurar(&bloque)
    configuracion = DSL.new
    configuracion.instance_eval(&bloque)
    configuracion.recursos
  end
end
