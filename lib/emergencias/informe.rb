# frozen_string_literal: true

# Módulo principal de la gema.
module Emergencias
  # Genera el estado de un servicio de urgencias en modo texto.
  #
  # Todas las funciones son puras: reciben los datos y devuelven líneas
  # de texto sin modificar el servicio. Se construyen como lambdas que se
  # combinan con composición de funciones (Proc#>>).
  module Informe
    # Ancho de las líneas del informe.
    ANCHO = 80

    # Línea doble que delimita el informe.
    DOBLE_LINEA = ('=' * ANCHO).freeze

    # Línea simple que separa el título de cada sección.
    LINEA_SIMPLE = ('-' * ANCHO).freeze

    # Etiqueta de cada tipo de área de atención.
    ETIQUETAS_AREA = {
      Recursos::Triaje => 'Triaje',
      Recursos::Reanimacion => 'Reanimación',
      Recursos::BoxAtencionAguda => 'Atención aguda',
      Recursos::ConsultaRapida => 'Consulta rápida',
      Recursos::Observacion => 'Observación'
    }.freeze

    # Etiqueta de cada rol del personal.
    ETIQUETAS_ROL = {
      Recursos::MedicoUrgencias => 'Médico',
      Recursos::Enfermero => 'Enfermero',
      Recursos::TCAE => 'TCAE',
      Recursos::TES => 'TES',
      Recursos::MedicoCoordinador => 'Coordinador',
      Recursos::Celador => 'Celador',
      Recursos::Administrativo => 'Administrativo',
      Recursos::Residente => 'Residente',
      Recursos::Estudiante => 'Estudiante',
      Recursos::Piloto => 'Piloto'
    }.freeze

    # Etiqueta de cada tipo de vehículo.
    ETIQUETAS_VEHICULO = {
      Recursos::AmbulanciaSVB => 'Soporte Vital Básico',
      Recursos::AmbulanciaSVA => 'Soporte Vital Avanzado',
      Recursos::VehiculoIntervencionRapida => 'Intervención Rápida',
      Recursos::HelicopteroMedicalizado => 'Helicóptero Medicalizado'
    }.freeze

    # Etiqueta de cada turno.
    ETIQUETAS_TURNO = { manana: 'Mañana', tarde: 'Tarde', noche: 'Noche' }.freeze

    # Identificador con almohadilla; los numéricos llevan tres cifras.
    IDENTIFICADOR = lambda do |identificador|
      identificador.is_a?(Integer) ? format('#%03d', identificador) : "##{identificador}"
    end

    # Símbolo en mayúsculas y sin guiones bajos.
    MAYUSCULAS = ->(simbolo) { simbolo.to_s.tr('_', ' ').upcase }

    # Etiqueta de un objeto según su clase; "Otro" si no está en la tabla.
    ETIQUETA = lambda do |tabla, objeto|
      tabla.find { |clase, _etiqueta| objeto.is_a?(clase) }&.last || 'Otro'
    end

    # Pluraliza un recuento: "1 área", "2 áreas".
    PLURAL = lambda do |cantidad, singular, plural|
      "#{cantidad} #{cantidad == 1 ? singular : plural}"
    end

    # Campos que se muestran de un área de atención.
    CAMPOS_AREA = lambda do |area|
      [['Estado', MAYUSCULAS.(area.estado)],
       ['Tipo', ETIQUETA.(ETIQUETAS_AREA, area)],
       ['Camas', area.numero_camas],
       ['Triaje', "Niveles #{area.niveles_compatibles.join(', ')}"]]
    end

    # Campos que se muestran de un miembro del personal.
    CAMPOS_PERSONAL = lambda do |miembro|
      [['Estado', MAYUSCULAS.(miembro.estado)],
       ['Rol', ETIQUETA.(ETIQUETAS_ROL, miembro)],
       ['Turno', ETIQUETAS_TURNO.fetch(miembro.turno)]]
    end

    # Campos que se muestran de un vehículo.
    CAMPOS_VEHICULO = lambda do |vehiculo|
      [['Estado', MAYUSCULAS.(vehiculo.estado)],
       ['Tipo', ETIQUETA.(ETIQUETAS_VEHICULO, vehiculo)],
       ['Base', vehiculo.base_operaciones],
       ['Tripulación', vehiculo.tripulacion.map(&:nombre).join(', ')]]
    end

    # Alinea los pares etiqueta-valor en líneas con los dos puntos en
    # la misma columna.
    ALINEAR = lambda do |pares|
      ancho = pares.map { |etiqueta, _valor| etiqueta.length }.max

      pares.map { |etiqueta, valor| "    #{etiqueta.ljust(ancho)} : #{valor}" }
    end

    # Cabecera de un elemento: identificador y nombre.
    CABECERA = lambda do |elemento|
      "• [ID: #{IDENTIFICADOR.(elemento.identificador)}] #{elemento.nombre}"
    end

    # Líneas de un elemento: cabecera con identificador y nombre, y sus
    # campos con las etiquetas alineadas.
    #
    # Compone la función de campos con ALINEAR (campos >> ALINEAR): la
    # salida de la primera es la entrada de la segunda.
    #
    # @param campos [Proc] función que devuelve los pares etiqueta-valor.
    # @return [Proc] función de elemento a líneas de texto.
    ENTRADA = lambda do |campos|
      lineas_de_campos = campos >> ALINEAR

      ->(elemento) { [CABECERA.(elemento), *lineas_de_campos.(elemento)] }
    end

    # Líneas de una sección: título con el recuento, separador y entradas.
    #
    # @param numero [Integer] posición de la sección.
    # @param titulo [String] título de la sección.
    # @param elementos [Array] elementos de la sección.
    # @param campos [Proc] función de campos de cada elemento.
    # @return [Array<String>] líneas de la sección.
    SECCION = lambda do |numero, titulo, elementos, campos|
      cuerpo = elementos.flat_map(&ENTRADA.(campos))
      cuerpo = ['    (ninguno)'] if cuerpo.empty?

      ["[#{numero}] #{titulo} (#{elementos.length})", LINEA_SIMPLE, *cuerpo]
    end

    # Genera el informe de estado de un servicio.
    #
    # El predicado filtra qué elementos se muestran; recibe cada área,
    # profesional, vehículo y paciente, y debe devolver true o false.
    #
    # @param servicio [ServicioUrgencias] servicio que se describe.
    # @param predicado [Proc] condición que deben cumplir los elementos.
    # @return [String] informe en texto; los separadores miden ANCHO
    #   columnas.
    def self.generar(servicio, predicado = ->(_elemento) { true })
      horas = servicio.pacientes.to_h do |registro|
        [registro[:paciente], registro[:hora_clasificacion]]
      end

      campos_paciente = lambda do |paciente|
        [['Estado clínico', MAYUSCULAS.(paciente.estado)],
         ['Nivel Triaje', paciente.nivel_triaje],
         ['Hora', horas[paciente].strftime('%Y-%m-%d %H:%M:%S')]]
      end

      areas, personal, vehiculos, pacientes = [
        servicio.each_area, servicio.each_personal,
        servicio.each_vehiculo, servicio.each_paciente
      ].map { |elementos| elementos.select(&predicado) }

      secciones = [
        ['ÁREAS DE ATENCIÓN', areas, CAMPOS_AREA],
        ['PERSONAL SANITARIO', personal, CAMPOS_PERSONAL],
        ['VEHÍCULOS Y UNIDADES MÓVILES', vehiculos, CAMPOS_VEHICULO],
        ['PACIENTES REGISTRADOS', pacientes, campos_paciente]
      ]

      resumen = resumen_operativo(areas, personal, vehiculos, pacientes)

      [DOBLE_LINEA,
       "SERVICIO DE URGENCIAS: #{servicio.nombre} " \
       "(ID: #{IDENTIFICADOR.(servicio.identificador)})",
       DOBLE_LINEA,
       *secciones.each_with_index.flat_map { |datos, indice| SECCION.(indice + 1, *datos) },
       DOBLE_LINEA,
       resumen,
       DOBLE_LINEA].join("\n")
    end

    # Línea final con el recuento de cada tipo de elemento.
    #
    # @param areas [Array<Recursos::AreaAtencion>] áreas mostradas.
    # @param personal [Array<Recursos::Personal>] profesionales mostrados.
    # @param vehiculos [Array<Recursos::VehiculoEmergencia>] vehículos.
    # @param pacientes [Array<Paciente>] pacientes mostrados.
    # @return [String] resumen operativo.
    def self.resumen_operativo(areas, personal, vehiculos, pacientes)
      camas = areas.sum(&:numero_camas)

      'RESUMEN OPERATIVO: ' + [
        "#{PLURAL.(areas.length, 'área', 'áreas')} " \
        "(#{PLURAL.(camas, 'cama total', 'camas totales')})",
        PLURAL.(personal.length, 'profesional', 'profesionales'),
        PLURAL.(vehiculos.length, 'vehículo', 'vehículos'),
        PLURAL.(pacientes.length, 'paciente', 'pacientes')
      ].join(' | ')
    end
  end
end
