
# frozen_string_literal: true

# Módulo principal de la gema.
module Emergencias
  # Gestiona los recursos y pacientes de un servicio de urgencias.
  #
  # Permite registrar áreas de atención, personal, vehículos y pacientes.
  # También permite consultar recursos disponibles, buscar áreas compatibles
  # con un nivel de triaje, registrar tripulaciones y fusionar servicios.
  #
  # Los pacientes se almacenan junto con su nivel de triaje y la hora
  # en la que fueron clasificados.
  class ServicioUrgencias
    # Nombre del servicio.
    #
    # @return [String] nombre del servicio de urgencias.
    attr_reader :nombre

    # Identificador del servicio.
    #
    # @return [String, Integer] identificador del servicio.
    attr_reader :identificador

    # Pacientes registrados con sus datos de clasificación.
    #
    # Cada elemento es un Hash con las claves:
    # :paciente, :nivel_triaje y :hora_clasificacion.
    #
    # @return [Array<Hash>] pacientes registrados.
    attr_reader :pacientes

    # Áreas de atención registradas.
    #
    # @return [Array<Recursos::AreaAtencion>] áreas del servicio.
    attr_reader :areas

    # Personal registrado.
    #
    # @return [Array<Recursos::Personal>] profesionales del servicio.
    attr_reader :personal

    # Vehículos de emergencia registrados.
    #
    # @return [Array<Recursos::VehiculoEmergencia>] vehículos del servicio.
    attr_reader :vehiculos

    # Inicializa un servicio de urgencias.
    #
    # @param nombre [String] nombre del servicio.
    # @param identificador [String, Integer] identificador del servicio.
    # @raise [ArgumentError] si el nombre o identificador no son válidos.
    def initialize(nombre: 'Servicio de urgencias', identificador: 'SU-0')
      unless nombre.is_a?(String) && !nombre.strip.empty?
        raise ArgumentError, 'El nombre del servicio no puede estar vacío'
      end

      unless (identificador.is_a?(String) || identificador.is_a?(Integer)) &&
             !identificador.to_s.strip.empty?
        raise ArgumentError, 'El identificador del servicio no puede estar vacío'
      end

      @nombre = nombre
      @identificador = identificador
      @pacientes = []
      @areas = []
      @personal = []
      @vehiculos = []
    end

    # Registra un recurso en el servicio.
    #
    # El tipo de recurso se determina mediante polimorfismo:
    # puede ser un área, un miembro del personal o un vehículo.
    #
    # @param recurso [Recursos::Recurso] recurso que se desea registrar.
    # @return [Recursos::Recurso] recurso registrado.
    # @raise [ArgumentError] si el objeto no es un tipo de recurso admitido.
    def registrar_recurso(recurso)
      case recurso
      when Recursos::AreaAtencion
        @areas << recurso unless @areas.include?(recurso)
      when Recursos::Personal
        @personal << recurso unless @personal.include?(recurso)
      when Recursos::VehiculoEmergencia
        @vehiculos << recurso unless @vehiculos.include?(recurso)
      else
        raise ArgumentError, 'El objeto no es un recurso válido'
      end

      recurso
    end

    # Busca los recursos disponibles de un tipo determinado.
    #
    # Se consideran disponibles los recursos cuyo estado es :libre.
    # Se aceptan clases base y subclases.
    #
    # @param tipo [Class] clase del recurso que se desea buscar.
    # @return [Array<Recursos::Recurso>] recursos disponibles.
    # @raise [ArgumentError] si el tipo no es una clase de recurso.
    def recursos_disponibles(tipo)
      unless tipo.is_a?(Class) && tipo <= Recursos::Recurso
        raise ArgumentError, 'El tipo indicado no es una clase de recurso'
      end

      todos_los_recursos.select do |recurso|
        recurso.is_a?(tipo) && recurso.estado == :libre
      end
    end

    # Determina la cantidad de recursos disponibles de un tipo.
    #
    # @param tipo [Class] clase del recurso que se desea contabilizar.
    # @return [Integer] número de recursos disponibles.
    # @raise [ArgumentError] si el tipo no es una clase de recurso.
    def cantidad_recursos_disponibles(tipo)
      recursos_disponibles(tipo).length
    end

    # Busca un área disponible compatible con un nivel de triaje.
    #
    # El área debe estar libre, admitir el nivel SET indicado
    # y disponer de camas sin ocupar.
    #
    # @param nivel_triaje [Integer] nivel SET del paciente.
    # @return [Recursos::AreaAtencion, nil] primera área compatible
    #   y disponible, o nil si no existe ninguna.
    def buscar_area_disponible(nivel_triaje)
      @areas.find do |area|
        area.estado == :libre &&
          area.compatible_con?(nivel_triaje) &&
          area.pacientes_asignados.length < area.numero_camas
      end
    end

    # Registra un paciente con su nivel de triaje y hora de clasificación.
    #
    # El nivel de triaje se obtiene del propio paciente.
    # Si no se proporciona una hora, se utiliza la hora actual.
    #
    # @param paciente [Paciente] paciente que se desea registrar.
    # @param hora_clasificacion [Time] momento de clasificación.
    # @return [Hash] información del paciente registrado.
    # @raise [ArgumentError] si el objeto no es un paciente,
    #   si la hora no es válida o si el paciente ya está registrado.
    def registrar_paciente(paciente, hora_clasificacion: Time.now)
      unless paciente.is_a?(Paciente)
        raise ArgumentError, 'El objeto debe ser un paciente'
      end

      unless hora_clasificacion.is_a?(Time)
        raise ArgumentError, 'La hora de clasificación debe ser un objeto Time'
      end

      if @pacientes.any? { |registro| registro[:paciente] == paciente }
        raise ArgumentError, 'El paciente ya está registrado'
      end

      registro = {
        paciente: paciente,
        nivel_triaje: paciente.nivel_triaje,
        hora_clasificacion: hora_clasificacion
      }

      @pacientes << registro
      registro
    end

    # Registra un miembro del personal como tripulante de un vehículo.
    #
    # Comprueba que el vehículo y el profesional están registrados
    # en el servicio antes de añadir el tripulante.
    #
    # La validación de los requisitos de la tripulación se delega
    # al propio vehículo.
    #
    # @param vehiculo [Recursos::VehiculoEmergencia] vehículo de destino.
    # @param miembro [Recursos::Personal] profesional que se incorpora.
    # @return [Recursos::Personal] miembro añadido a la tripulación.
    # @raise [ArgumentError] si el vehículo o el profesional no están
    #   registrados en el servicio.
    def registrar_tripulante(vehiculo, miembro)
      unless @vehiculos.include?(vehiculo)
        raise ArgumentError, 'El vehículo no está registrado en el servicio'
      end

      unless @personal.include?(miembro)
        raise ArgumentError, 'El profesional no está registrado en el servicio'
      end

      vehiculo.agregar_tripulante(miembro)
    end

    # Devuelve una representación textual del servicio.
    #
    # @return [String] descripción del servicio y sus cantidades.
    def to_s
      "Servicio de urgencias: #{@nombre} (#{@identificador}) - " \
        "Pacientes: #{@pacientes.length}, Áreas: #{@areas.length}, " \
        "Personal: #{@personal.length}, Vehículos: #{@vehiculos.length}"
    end

    # Devuelve el número total de recursos de un tipo en varios servicios.
    #
    # Se cuentan los recursos registrados, independientemente de su estado.
    # Se aceptan clases base y subclases.
    #
    # @param servicios [Array<ServicioUrgencias>] servicios que se consultan.
    # @param tipo [Class] clase de recurso que se desea contabilizar.
    # @return [Integer] número total de recursos del tipo indicado.
    # @raise [ArgumentError] si los servicios o el tipo no son válidos.
    def self.total_recursos(servicios, tipo)
      unless servicios.is_a?(Array) &&
             servicios.all? { |servicio| servicio.is_a?(ServicioUrgencias) }
        raise ArgumentError, 'Se necesita un array de servicios de urgencias'
      end

      unless tipo.is_a?(Class) && tipo <= Recursos::Recurso
        raise ArgumentError, 'El tipo indicado no es una clase de recurso'
      end

      servicios.sum do |servicio|
        servicio.recursos_disponibles(tipo).length +
          servicio.recursos_no_disponibles(tipo).length
      end
    end

    # Devuelve los recursos de un tipo que no están disponibles.
    #
    # Se consideran no disponibles los recursos cuyo estado es distinto
    # de :libre, incluyendo :ocupado y :no_disponible.
    #
    # @param tipo [Class] clase del recurso que se desea consultar.
    # @return [Array<Recursos::Recurso>] recursos no disponibles.
    # @raise [ArgumentError] si el tipo no es una clase de recurso.
    def recursos_no_disponibles(tipo)
      unless tipo.is_a?(Class) && tipo <= Recursos::Recurso
        raise ArgumentError, 'El tipo indicado no es una clase de recurso'
      end

      todos_los_recursos.select do |recurso|
        recurso.is_a?(tipo) && recurso.estado != :libre
      end
    end

    # Fusiona dos servicios de urgencias.
    #
    # Crea un nuevo servicio que reúne las áreas, el personal,
    # los vehículos y los pacientes de ambos servicios.
    # Los elementos duplicados no se registran dos veces.
    #
    # @param servicio1 [ServicioUrgencias] primer servicio.
    # @param servicio2 [ServicioUrgencias] segundo servicio.
    # @return [ServicioUrgencias] nuevo servicio fusionado.
    # @raise [ArgumentError] si alguno de los argumentos no es un servicio.
    def self.fusionar(servicio1, servicio2)
      unless servicio1.is_a?(ServicioUrgencias) &&
             servicio2.is_a?(ServicioUrgencias)
        raise ArgumentError, 'Se necesitan dos servicios de urgencias'
      end

      nuevo_servicio = new(
        nombre: "Fusión de #{servicio1.nombre} y #{servicio2.nombre}",
        identificador: "#{servicio1.identificador}-#{servicio2.identificador}"
      )

      [servicio1, servicio2].each do |servicio|
        servicio.areas.each do |area|
          nuevo_servicio.registrar_recurso(area)
        end

        servicio.personal.each do |miembro|
          nuevo_servicio.registrar_recurso(miembro)
        end

        servicio.vehiculos.each do |vehiculo|
          nuevo_servicio.registrar_recurso(vehiculo)
        end

        servicio.pacientes.each do |registro|
          paciente = registro[:paciente]

          next if nuevo_servicio.pacientes.any? do |existente|
            existente[:paciente] == paciente
          end

          nuevo_servicio.registrar_paciente(
            paciente,
            hora_clasificacion: registro[:hora_clasificacion]
          )
        end
      end

      nuevo_servicio
    end

    private

    # Devuelve todos los recursos registrados en el servicio.
    #
    # Agrupa las áreas, el personal y los vehículos para facilitar
    # las búsquedas y consultas polimórficas.
    #
    # @return [Array<Recursos::Recurso>] recursos del servicio.
    def todos_los_recursos
      @areas + @personal + @vehiculos
    end
  end
end