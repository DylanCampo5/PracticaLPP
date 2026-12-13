# frozen_string_literal: true

# Módulo principal de la gema.
module Emergencias
  # Gestiona los recursos y pacientes de un servicio de urgencias.
  #
  # Permite registrar áreas de atención, personal, vehículos y pacientes.
  # También permite consultar recursos disponibles y fusionar servicios.
  #
  # Incluye Enumerable para permitir recorrer los recursos registrados
  # y utiliza el módulo Indicadores para calcular indicadores funcionales.
  class ServicioUrgencias
    include Enumerable
    include Indicadores

    # Umbrales con los que se evalúan los indicadores de capacidad.
    #
    # - personal_por_cama: mínimo de personal asistencial por cama.
    # - cobertura_vehiculos: cobertura mínima de las tripulaciones.
    # - presion_asistencial: ocupación a partir de la cual el servicio se
    #   considera saturado (0.85 equivale al 85 % de las camas ocupadas).
    #
    # @return [Hash<Symbol, Float>] umbrales por defecto.
    UMBRALES_CAPACIDAD = {
      personal_por_cama: 0.5,
      cobertura_vehiculos: 1.0,
      presion_asistencial: 0.85
    }.freeze

    # Reglas que disparan una alerta de capacidad.
    #
    # Cada regla es una función pura que recibe el informe de capacidad
    # y los umbrales, y devuelve true si la alerta debe activarse.
    #
    # @return [Hash<Symbol, Proc>] regla asociada a cada alerta.
    REGLAS_ALERTA = {
      personal_insuficiente: lambda do |informe, umbrales|
        informe[:personal_por_cama] < umbrales[:personal_por_cama]
      end,
      vehiculos_sin_cobertura: lambda do |informe, umbrales|
        informe[:cobertura_vehiculos] < umbrales[:cobertura_vehiculos]
      end,
      saturacion_asistencial: lambda do |informe, umbrales|
        informe[:presion_asistencial] >= umbrales[:presion_asistencial]
      end
    }.freeze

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

    # Itera sobre todos los recursos registrados en el servicio.
    #
    # @yield [recurso] entrega cada recurso registrado.
    # @yieldparam recurso [Recursos::Recurso] recurso del servicio.
    # @return [Enumerator, ServicioUrgencias] enumerador sin bloque
    #   o el propio servicio cuando se proporciona un bloque.
    def each
      return enum_for(__method__) unless block_given?

      todos_los_recursos.each { |recurso| yield recurso }
      self
    end

    # Itera sobre las áreas de atención registradas.
    #
    # @yield [area] entrega cada área de atención.
    # @yieldparam area [Recursos::AreaAtencion] área del servicio.
    # @return [Enumerator, ServicioUrgencias] enumerador sin bloque
    #   o el propio servicio cuando se proporciona un bloque.
    def each_area
      return enum_for(__method__) unless block_given?

      @areas.each { |area| yield area }
      self
    end

    # Itera sobre los miembros del personal registrados.
    #
    # @yield [miembro] entrega cada miembro del personal.
    # @yieldparam miembro [Recursos::Personal] profesional del servicio.
    # @return [Enumerator, ServicioUrgencias] enumerador sin bloque
    #   o el propio servicio cuando se proporciona un bloque.
    def each_personal
      return enum_for(__method__) unless block_given?

      @personal.each { |miembro| yield miembro }
      self
    end

    # Itera sobre los vehículos de emergencia registrados.
    #
    # @yield [vehiculo] entrega cada vehículo.
    # @yieldparam vehiculo [Recursos::VehiculoEmergencia] vehículo del servicio.
    # @return [Enumerator, ServicioUrgencias] enumerador sin bloque
    #   o el propio servicio cuando se proporciona un bloque.
    def each_vehiculo
      return enum_for(__method__) unless block_given?

      @vehiculos.each { |vehiculo| yield vehiculo }
      self
    end

    # Itera sobre los pacientes registrados.
    #
    # Entrega los objetos Paciente, no los hashes de clasificación.
    #
    # @yield [paciente] entrega cada paciente registrado.
    # @yieldparam paciente [Paciente] paciente del servicio.
    # @return [Enumerator, ServicioUrgencias] enumerador sin bloque
    #   o el propio servicio cuando se proporciona un bloque.
    def each_paciente
      return enum_for(__method__) unless block_given?

      @pacientes.each { |registro| yield registro[:paciente] }
      self
    end

    # Registra un recurso en el servicio.
    #
    # @param recurso [Recursos::Recurso] recurso que se desea registrar.
    # @return [Recursos::Recurso] recurso registrado.
    # @raise [ArgumentError] si el objeto no es un recurso admitido.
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
    def cantidad_recursos_disponibles(tipo)
      recursos_disponibles(tipo).length
    end

    # Busca un área disponible compatible con un nivel de triaje.
    #
    # Un bloque opcional actúa como predicado adicional: solo se
    # consideran las áreas para las que devuelve true.
    #
    # @param nivel_triaje [Integer] nivel SET del paciente.
    # @yield [area] condición adicional que debe cumplir el área.
    # @return [Recursos::AreaAtencion, nil] área compatible o nil.
    def buscar_area_disponible(nivel_triaje, &predicado)
      predicado ||= ->(_area) { true }

      @areas.find do |area|
        area.estado == :libre &&
          area.compatible_con?(nivel_triaje) &&
          area.pacientes_asignados.length < area.numero_camas &&
          predicado.call(area)
      end
    end

    # Devuelve el estado del servicio en modo texto.
    #
    # Un bloque opcional actúa como predicado y limita los elementos
    # (áreas, personal, vehículos y pacientes) que aparecen.
    #
    # @yield [elemento] condición que deben cumplir los elementos.
    # @return [String] informe formateado.
    def informe_texto(&predicado)
      predicado ? Informe.generar(self, predicado) : Informe.generar(self)
    end

    # Escribe el estado del servicio en una salida.
    #
    # @param salida [IO] destino del texto; por defecto la salida estándar.
    # @yield [elemento] condición opcional, como en informe_texto.
    # @return [nil]
    def mostrar_estado(salida = $stdout, &predicado)
      salida.puts(informe_texto(&predicado))
    end

    # Selecciona los recursos que cumplen un predicado.
    #
    # @param tipo [Class] clase de recurso que se desea filtrar.
    # @yield [recurso] condición que deben cumplir los recursos.
    # @return [Array<Recursos::Recurso>] recursos que la cumplen.
    # @raise [ArgumentError] si el tipo no es una clase de recurso o no
    #   se proporciona el bloque.
    def recursos_que(tipo = Recursos::Recurso, &predicado)
      raise ArgumentError, 'Se necesita un bloque como predicado' unless predicado

      unless tipo.is_a?(Class) && tipo <= Recursos::Recurso
        raise ArgumentError, 'El tipo indicado no es una clase de recurso'
      end

      select { |recurso| recurso.is_a?(tipo) && predicado.call(recurso) }
    end

    # Registra un paciente con su nivel de triaje y hora de clasificación.
    #
    # @param paciente [Paciente] paciente que se desea registrar.
    # @param hora_clasificacion [Time] momento de clasificación.
    # @return [Hash] información del paciente registrado.
    # @raise [ArgumentError] si los argumentos no son válidos.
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

    # Asigna un paciente registrado a un área registrada del servicio.
    #
    # Comprueba que el paciente y el área pertenecen al servicio, que el
    # nivel de triaje es compatible con el área y que el paciente no está
    # ya asignado a otra área.
    #
    # @param paciente [Paciente] paciente que se desea asignar.
    # @param area [Recursos::AreaAtencion] área de destino.
    # @return [Paciente] paciente asignado.
    # @raise [ArgumentError] si el paciente o el área no están registrados,
    #   si el nivel no es compatible, si el paciente ya tiene otra área
    #   o si el área no tiene camas libres.
    def asignar_paciente(paciente, area)
      unless each_paciente.include?(paciente)
        raise ArgumentError, 'El paciente no está registrado en el servicio'
      end

      unless @areas.include?(area)
        raise ArgumentError, 'El área no está registrada en el servicio'
      end

      unless area.compatible_con?(paciente.nivel_triaje)
        raise ArgumentError, 'El área no es compatible con el nivel de triaje'
      end

      if @areas.any? { |otra| !otra.equal?(area) && otra.pacientes_asignados.include?(paciente) }
        raise ArgumentError, 'El paciente ya está asignado a otra área'
      end

      area.asignar_paciente(paciente)
    end

    # Admite un paciente y lo asigna a un área de atención disponible.
    #
    # Registra al paciente y busca un área libre, con camas y compatible
    # con su nivel de triaje. Si la encuentra, el paciente pasa a contar
    # como paciente con área asignada, que es lo que mide la presión
    # asistencial. Si no hay área, queda registrado y en espera.
    #
    # @param paciente [Paciente] paciente que se desea admitir.
    # @param hora_clasificacion [Time] momento de clasificación.
    # @return [Recursos::AreaAtencion, nil] área asignada o nil si no hay.
    # @raise [ArgumentError] si el paciente no es válido o ya está registrado.
    def admitir_paciente(paciente, hora_clasificacion: Time.now)
      registrar_paciente(paciente, hora_clasificacion: hora_clasificacion)

      area = buscar_area_disponible(paciente.nivel_triaje)
      asignar_paciente(paciente, area) if area
      area
    end

    # Devuelve el número de áreas de atención registradas.
    #
    # @return [Integer] cantidad de áreas.
    def numero_areas
      @areas.length
    end

    # Devuelve el número de miembros del personal registrados.
    #
    # @return [Integer] cantidad de profesionales.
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

    # Calcula los indicadores de capacidad del servicio para un turno.
    #
    # Reúne el personal asistencial por cama, la cobertura de vehículos
    # y la presión asistencial en un único informe.
    #
    # @param turno [Symbol] turno que se desea consultar.
    # @param ponderacion [Proc] función que da el peso de cada cama.
    # @return [Hash<Symbol, Float>] valor de cada indicador.
    # @raise [ArgumentError] si el turno o la ponderación no son válidos.
    def informe_capacidad(turno: :manana, ponderacion: ->(_area) { 1.0 })
      {
        personal_por_cama: indicador_personal_por_cama(
          turno: turno, ponderacion: ponderacion
        ),
        cobertura_vehiculos: cobertura_vehiculos(turno: turno),
        presion_asistencial: indicador_presion_asistencial
      }
    end

    # Determina qué alertas de capacidad están activas en un turno.
    #
    # Compone dos funciones: la que obtiene el informe de capacidad del
    # turno y la que lo evalúa con las reglas de REGLAS_ALERTA. Ambas
    # son clausuras que capturan la ponderación y los umbrales.
    #
    # @param turno [Symbol] turno que se desea consultar.
    # @param ponderacion [Proc] función que da el peso de cada cama.
    # @param umbrales [Hash<Symbol, Float>] umbrales de cada indicador.
    # @return [Array<Symbol>] alertas activas; vacío si no hay ninguna.
    # @raise [ArgumentError] si el turno o la ponderación no son válidos.
    def alertas_capacidad(turno: :manana, ponderacion: ->(_area) { 1.0 },
                          umbrales: UMBRALES_CAPACIDAD)
      consultar = lambda do |turno_consultado|
        informe_capacidad(turno: turno_consultado, ponderacion: ponderacion)
      end

      evaluar = lambda do |informe|
        REGLAS_ALERTA.select { |_alerta, regla| regla.call(informe, umbrales) }
                     .keys
      end

      componer(evaluar, consultar).call(turno)
    end

    # Indica si la capacidad del servicio es adecuada en un turno.
    #
    # @param opciones [Hash] mismas opciones que alertas_capacidad.
    # @return [Boolean] true si no hay ninguna alerta activa.
    def capacidad_adecuada?(**opciones)
      alertas_capacidad(**opciones).empty?
    end

    # Registra un miembro del personal como tripulante de un vehículo.
    #
    # @param vehiculo [Recursos::VehiculoEmergencia] vehículo de destino.
    # @param miembro [Recursos::Personal] profesional que se incorpora.
    # @return [Recursos::Personal] miembro añadido.
    # @raise [ArgumentError] si no están registrados en el servicio.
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
        "Pacientes: #{numero_pacientes}, Áreas: #{numero_areas}, " \
        "Personal: #{numero_personal}, Vehículos: #{numero_vehiculos}"
    end

    # Devuelve el número total de recursos de un tipo en varios servicios.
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
    # @return [Array<Recursos::Recurso>] recursos del servicio.
    def todos_los_recursos
      @areas + @personal + @vehiculos
    end
  end
end
