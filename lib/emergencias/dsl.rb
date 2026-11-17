# frozen_string_literal: true

# Módulo principal de la gema.
module Emergencias
  # Interpreta los recursos declarados en cada grupo.
  class GrupoDSL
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

  # Construye la configuración de recursos.
  class DSL
    attr_reader :recursos

    def initialize
      @recursos = {
        areas_atencion: [],
        personal: [],
        vehiculos_emergencia: []
      }
    end

    # Grupo de áreas de atención.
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

    # Grupo de personal.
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

    # Grupo de vehículos de emergencia.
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

  # Punto de entrada del DSL.
  def self.configurar(&bloque)
    configuracion = DSL.new
    configuracion.instance_eval(&bloque)
    configuracion.recursos
  end
end
