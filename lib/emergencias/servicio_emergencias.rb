
# frozen_string_literal: true

# Módulo principal de la gema.
module Emergencias
  # Gestiona los recursos y pacientes del servicio de emergencias.
  #
  # Permite registrar áreas de atención, personal, vehículos y pacientes.
  # También controla la asignación de pacientes a las áreas registradas,
  # comprobando la compatibilidad con su nivel de triaje.
  class ServicioEmergencias
    # Áreas de atención registradas.
    #
    # @return [Array<Recursos::AreaAtencion>] áreas disponibles en el servicio.
    attr_reader :areas_atencion

    # Personal registrado.
    #
    # @return [Array<Recursos::Personal>] miembros del personal.
    attr_reader :personal

    # Vehículos registrados.
    #
    # @return [Array<Recursos::VehiculoEmergencia>] vehículos del servicio.
    attr_reader :vehiculos

    # Pacientes registrados.
    #
    # @return [Array<Paciente>] pacientes atendidos por el servicio.
    attr_reader :pacientes

    # Inicializa un servicio de emergencias vacío.
    #
    # Crea las colecciones donde se almacenarán las áreas,
    # el personal, los vehículos y los pacientes registrados.
    def initialize
      @areas_atencion = []
      @personal = []
      @vehiculos = []
      @pacientes = []
    end

    # Registra un área de atención.
    #
    # Comprueba que el objeto pertenece a la clase AreaAtencion
    # o a alguna de sus subclases. Evita registrar áreas duplicadas.
    #
    # @param area [Recursos::AreaAtencion] área que se desea registrar.
    # @return [Recursos::AreaAtencion] área registrada.
    # @raise [ArgumentError] si el objeto no es un área de atención.
    def registrar_area(area)
      validar_tipo(area, Recursos::AreaAtencion)
      @areas_atencion << area unless @areas_atencion.include?(area)
      area
    end

    # Registra un miembro del personal.
    #
    # Comprueba que el objeto pertenece a la clase Personal
    # o a alguna de sus subclases. Evita registrar miembros duplicados.
    #
    # @param miembro [Recursos::Personal] miembro que se desea registrar.
    # @return [Recursos::Personal] miembro registrado.
    # @raise [ArgumentError] si el objeto no pertenece al personal.
    def registrar_personal(miembro)
      validar_tipo(miembro, Recursos::Personal)
      @personal << miembro unless @personal.include?(miembro)
      miembro
    end

    # Registra un vehículo de emergencia.
    #
    # Comprueba que el objeto pertenece a la clase VehiculoEmergencia
    # o a alguna de sus subclases. Evita registrar vehículos duplicados.
    #
    # @param vehiculo [Recursos::VehiculoEmergencia] vehículo que se registra.
    # @return [Recursos::VehiculoEmergencia] vehículo registrado.
    # @raise [ArgumentError] si el objeto no es un vehículo de emergencia.
    def registrar_vehiculo(vehiculo)
      validar_tipo(vehiculo, Recursos::VehiculoEmergencia)
      @vehiculos << vehiculo unless @vehiculos.include?(vehiculo)
      vehiculo
    end

    # Registra un paciente.
    #
    # Comprueba que el objeto pertenece a la clase Paciente.
    # Evita registrar pacientes duplicados.
    #
    # @param paciente [Paciente] paciente que se desea registrar.
    # @return [Paciente] paciente registrado.
    # @raise [ArgumentError] si el objeto no es un paciente.
    def registrar_paciente(paciente)
      validar_tipo(paciente, Paciente)
      @pacientes << paciente unless @pacientes.include?(paciente)
      paciente
    end

    # Asigna un paciente a un área previamente registrada.
    #
    # Comprueba que el paciente y el área están registrados,
    # que el nivel de triaje es compatible con el área y que
    # el paciente no está asignado a otra área.
    #
    # @param paciente [Paciente] paciente que se desea asignar.
    # @param area [Recursos::AreaAtencion] área de destino.
    # @return [Paciente] paciente asignado al área.
    # @raise [ArgumentError] si el paciente no está registrado.
    # @raise [ArgumentError] si el área no está registrada.
    # @raise [ArgumentError] si el nivel de triaje no es compatible.
    # @raise [ArgumentError] si el paciente ya está asignado a otra área.
    def asignar_paciente(paciente, area)
      unless @pacientes.include?(paciente)
        raise ArgumentError, 'El paciente no está registrado en el servicio'
      end

      unless @areas_atencion.include?(area)
        raise ArgumentError, 'El área no está registrada en el servicio'
      end

      unless area.compatible_con?(paciente.nivel_triaje)
        raise ArgumentError, 'El área no es compatible con el nivel de triaje'
      end

      asignado_a_otra_area = @areas_atencion.any? do |area_registrada|
        area_registrada.pacientes_asignados.include?(paciente) &&
          !area_registrada.equal?(area)
      end

      if asignado_a_otra_area
        raise ArgumentError, 'El paciente ya está asignado a otra área'
      end

      area.asignar_paciente(paciente)
    end

    # Devuelve el número de áreas registradas.
    #
    # @return [Integer] cantidad de áreas.
    def numero_areas
      @areas_atencion.length
    end

    # Devuelve el número de miembros del personal registrados.
    #
    # @return [Integer] cantidad de miembros del personal.
    def numero_personal
      @personal.length
    end

    # Devuelve el número de vehículos registrados.
    #
    # @return [Integer] cantidad de vehículos.
    def numero_vehiculos
      @vehiculos.length
    end

    # Devuelve el número de pacientes registrados.
    #
    # @return [Integer] cantidad de pacientes.
    def numero_pacientes
      @pacientes.length
    end

    private

    # Comprueba que un objeto pertenece a la clase esperada.
    #
    # Utiliza is_a? para aceptar también objetos pertenecientes
    # a subclases de la clase indicada.
    #
    # @param objeto [Object] objeto que se desea comprobar.
    # @param clase_esperada [Class] clase que debe cumplir el objeto.
    # @return [nil] si el objeto pertenece a la clase esperada.
    # @raise [ArgumentError] si el objeto no pertenece a dicha clase.
    def validar_tipo(objeto, clase_esperada)
      return if objeto.is_a?(clase_esperada)

      raise ArgumentError, "Se esperaba un objeto de tipo #{clase_esperada}"
    end
  end
end

