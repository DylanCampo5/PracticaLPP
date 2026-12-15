
# frozen_string_literal: true

require 'stringio'
require_relative 'test_helper'
require_relative '../lib/emergencias/servicio_urgencias'

# Pruebas de la clase ServicioUrgencias.
#
# Comprueba el registro de recursos y pacientes, las consultas de
# disponibilidad, la búsqueda de áreas, la gestión de tripulaciones,
# el recuento de recursos, el polimorfismo y la fusión de servicios.
class TestServicioUrgencias < Minitest::Test
  def setup
    @servicio = Emergencias::ServicioUrgencias.new(
      nombre: 'Urgencias Hospital General',
      identificador: 'SU-001'
    )

    @area = Emergencias::Recursos::Reanimacion.new(
      identificador: 'REA-001',
      numero_camas: 2
    )

    @medico = Emergencias::Recursos::MedicoUrgencias.new(
      identificador: 'MED-001'
    )

    @vehiculo = Emergencias::Recursos::AmbulanciaSVB.new(
      identificador: 'SVB-001'
    )

    @paciente = Emergencias::Paciente.new(
      nombre: 'Juan Pérez',
      identificador: 'P-001',
      nivel_triaje: Emergencias::NIVEL_I
    )
  end

  # Comprueba la inicialización del servicio y sus colecciones.
  def test_inicializacion
    assert_equal 'Urgencias Hospital General', @servicio.nombre
    assert_equal 'SU-001', @servicio.identificador
    assert_empty @servicio.pacientes
    assert_empty @servicio.areas
    assert_empty @servicio.personal
    assert_empty @servicio.vehiculos
  end

  # Comprueba que se rechaza un nombre vacío.
  def test_rechaza_nombre_vacio
    assert_raises(ArgumentError) do
      Emergencias::ServicioUrgencias.new(nombre: ' ')
    end
  end

  # Comprueba que se rechaza un identificador vacío.
  def test_rechaza_identificador_vacio
    assert_raises(ArgumentError) do
      Emergencias::ServicioUrgencias.new(identificador: '')
    end
  end

  # Comprueba el registro de un área de atención.
  def test_registrar_area
    resultado = @servicio.registrar_recurso(@area)

    assert_same @area, resultado
    assert_includes @servicio.areas, @area
    assert_empty @servicio.personal
    assert_empty @servicio.vehiculos
  end

  # Comprueba el registro de un miembro del personal.
  def test_registrar_personal
    resultado = @servicio.registrar_recurso(@medico)

    assert_same @medico, resultado
    assert_includes @servicio.personal, @medico
    assert_empty @servicio.areas
    assert_empty @servicio.vehiculos
  end

  # Comprueba el registro de un vehículo.
  def test_registrar_vehiculo
    resultado = @servicio.registrar_recurso(@vehiculo)

    assert_same @vehiculo, resultado
    assert_includes @servicio.vehiculos, @vehiculo
    assert_empty @servicio.areas
    assert_empty @servicio.personal
  end

  # Comprueba que no se registra dos veces el mismo recurso.
  def test_evitar_recursos_duplicados
    @servicio.registrar_recurso(@area)
    @servicio.registrar_recurso(@area)

    assert_equal 1, @servicio.areas.length
  end

  # Comprueba que se rechazan objetos que no son recursos admitidos.
  def test_rechaza_objeto_que_no_es_un_recurso
    assert_raises(ArgumentError) do
      @servicio.registrar_recurso(@paciente)
    end
  end

  # Comprueba la búsqueda polimórfica de recursos disponibles.
  def test_recursos_disponibles_de_tipo_base
    area_adicional = Emergencias::Recursos::Triaje.new(
      identificador: 'TR-001'
    )

    @servicio.registrar_recurso(@area)
    @servicio.registrar_recurso(area_adicional)

    disponibles = @servicio.recursos_disponibles(
      Emergencias::Recursos::AreaAtencion
    )

    assert_equal 2, disponibles.length
    assert_includes disponibles, @area
    assert_includes disponibles, area_adicional
  end

  # Comprueba que la búsqueda filtra por estado.
  def test_recursos_disponibles_excluye_recursos_ocupados
    recurso_ocupado = Emergencias::Recursos::Reanimacion.new(
      identificador: 'REA-002',
      estado: :ocupado
    )

    @servicio.registrar_recurso(@area)
    @servicio.registrar_recurso(recurso_ocupado)

    disponibles = @servicio.recursos_disponibles(
      Emergencias::Recursos::AreaAtencion
    )

    assert_equal [@area], disponibles
    refute_includes disponibles, recurso_ocupado
  end

  # Comprueba que se pueden buscar recursos de una subclase concreta.
  def test_recursos_disponibles_de_subclase
    otra_area = Emergencias::Recursos::Triaje.new(
      identificador: 'TR-002'
    )

    @servicio.registrar_recurso(@area)
    @servicio.registrar_recurso(otra_area)

    disponibles = @servicio.recursos_disponibles(
      Emergencias::Recursos::Reanimacion
    )

    assert_equal [@area], disponibles
  end

  # Comprueba que se rechaza un tipo de recurso incorrecto.
  def test_recursos_disponibles_rechaza_tipo_no_valido
    assert_raises(ArgumentError) do
      @servicio.recursos_disponibles(String)
    end
  end

  # Comprueba que la búsqueda por la clase base Recurso incluye
  # áreas, personal y vehículos.
  def test_recursos_disponibles_admite_clase_recurso
    @servicio.registrar_recurso(@area)
    @servicio.registrar_recurso(@medico)
    @servicio.registrar_recurso(@vehiculo)

    disponibles = @servicio.recursos_disponibles(
      Emergencias::Recursos::Recurso
    )

    assert_equal 3, disponibles.length
    assert_includes disponibles, @area
    assert_includes disponibles, @medico
    assert_includes disponibles, @vehiculo
  end

  # Comprueba el polimorfismo al consultar todas las clases de personal.
  def test_recursos_disponibles_de_personal_por_clase_base
    tes = Emergencias::Recursos::TES.new(
      identificador: 'TES-001'
    )

    @servicio.registrar_recurso(@medico)
    @servicio.registrar_recurso(tes)

    disponibles = @servicio.recursos_disponibles(
      Emergencias::Recursos::Personal
    )

    assert_equal 2, disponibles.length
    assert_includes disponibles, @medico
    assert_includes disponibles, tes
  end

  # Comprueba el polimorfismo al consultar todas las clases de vehículos.
  def test_recursos_disponibles_de_vehiculos_por_clase_base
    otro_vehiculo = Emergencias::Recursos::VehiculoIntervencionRapida.new(
      identificador: 'VIR-001'
    )

    @servicio.registrar_recurso(@vehiculo)
    @servicio.registrar_recurso(otro_vehiculo)

    disponibles = @servicio.recursos_disponibles(
      Emergencias::Recursos::VehiculoEmergencia
    )

    assert_equal 2, disponibles.length
    assert_includes disponibles, @vehiculo
    assert_includes disponibles, otro_vehiculo
  end

  # Comprueba el recuento de recursos disponibles.
  def test_cantidad_recursos_disponibles
    recurso_ocupado = Emergencias::Recursos::Reanimacion.new(
      identificador: 'REA-003',
      estado: :ocupado
    )

    @servicio.registrar_recurso(@area)
    @servicio.registrar_recurso(recurso_ocupado)

    assert_equal 1, @servicio.cantidad_recursos_disponibles(
      Emergencias::Recursos::AreaAtencion
    )
  end

  # Comprueba la búsqueda de un área compatible con el nivel I.
  def test_buscar_area_disponible_compatible
    @servicio.registrar_recurso(@area)

    assert_same @area,
                @servicio.buscar_area_disponible(Emergencias::NIVEL_I)
  end

  # Comprueba que no se selecciona un área incompatible.
  def test_buscar_area_disponible_rechaza_nivel_incompatible
    @servicio.registrar_recurso(@area)

    assert_nil @servicio.buscar_area_disponible(Emergencias::NIVEL_V)
  end

  # Comprueba que no se selecciona un área ocupada.
  def test_buscar_area_disponible_excluye_area_ocupada
    area_ocupada = Emergencias::Recursos::Reanimacion.new(
      identificador: 'REA-004',
      estado: :ocupado
    )

    @servicio.registrar_recurso(area_ocupada)

    assert_nil @servicio.buscar_area_disponible(Emergencias::NIVEL_I)
  end

  # Comprueba que no se selecciona un área sin camas libres.
  def test_buscar_area_disponible_excluye_area_sin_capacidad
    area_llena = Emergencias::Recursos::Reanimacion.new(
      identificador: 'REA-005',
      numero_camas: 1
    )

    area_llena.asignar_paciente(@paciente)
    @servicio.registrar_recurso(area_llena)

    assert_nil @servicio.buscar_area_disponible(Emergencias::NIVEL_I)
  end

  # Comprueba el registro de un paciente y su hora de clasificación.
  def test_registrar_paciente
    hora = Time.new(2026, 11, 20, 10, 30, 0)

    registro = @servicio.registrar_paciente(
      @paciente,
      hora_clasificacion: hora
    )

    assert_equal 1, @servicio.pacientes.length
    assert_same @paciente, registro[:paciente]
    assert_equal Emergencias::NIVEL_I, registro[:nivel_triaje]
    assert_equal hora, registro[:hora_clasificacion]
  end

  # Comprueba que se utiliza una hora de clasificación automática.
  def test_registrar_paciente_con_hora_automatica
    registro = @servicio.registrar_paciente(@paciente)

    assert_instance_of Time, registro[:hora_clasificacion]
  end

  # Comprueba que no se puede registrar un objeto que no sea paciente.
  def test_registrar_paciente_rechaza_tipo_incorrecto
    assert_raises(ArgumentError) do
      @servicio.registrar_paciente(@medico)
    end
  end

  # Comprueba que la hora de clasificación debe ser un objeto Time.
  def test_registrar_paciente_rechaza_hora_incorrecta
    assert_raises(ArgumentError) do
      @servicio.registrar_paciente(
        @paciente,
        hora_clasificacion: '10:30'
      )
    end
  end

  # Comprueba que no se registra dos veces el mismo paciente.
  def test_registrar_paciente_rechaza_duplicados
    @servicio.registrar_paciente(@paciente)

    assert_raises(ArgumentError) do
      @servicio.registrar_paciente(@paciente)
    end

    assert_equal 1, @servicio.pacientes.length
  end

  # Comprueba el registro de un profesional como tripulante.
  def test_registrar_tripulante
    tes = Emergencias::Recursos::TES.new(
      identificador: 'TES-002'
    )

    @servicio.registrar_recurso(@vehiculo)
    @servicio.registrar_recurso(tes)

    resultado = @servicio.registrar_tripulante(@vehiculo, tes)

    assert_same tes, resultado
    assert_includes @vehiculo.tripulacion, tes
  end

  # Comprueba que se exige registrar previamente el vehículo.
  def test_registrar_tripulante_rechaza_vehiculo_no_registrado
    tes = Emergencias::Recursos::TES.new(
      identificador: 'TES-003'
    )

    @servicio.registrar_recurso(tes)

    assert_raises(ArgumentError) do
      @servicio.registrar_tripulante(@vehiculo, tes)
    end
  end

  # Comprueba que se exige registrar previamente al profesional.
  def test_registrar_tripulante_rechaza_personal_no_registrado
    @servicio.registrar_recurso(@vehiculo)

    assert_raises(ArgumentError) do
      @servicio.registrar_tripulante(
        @vehiculo,
        Emergencias::Recursos::TES.new(identificador: 'TES-004')
      )
    end
  end

  # Comprueba la representación textual del servicio.
  def test_representacion_textual
    @servicio.registrar_recurso(@area)
    @servicio.registrar_recurso(@medico)
    @servicio.registrar_recurso(@vehiculo)
    @servicio.registrar_paciente(@paciente)

    texto = @servicio.to_s

    assert_includes texto, 'Urgencias Hospital General'
    assert_includes texto, 'SU-001'
    assert_includes texto, 'Pacientes: 1'
    assert_includes texto, 'Áreas: 1'
    assert_includes texto, 'Personal: 1'
    assert_includes texto, 'Vehículos: 1'
  end

  # Comprueba el recuento total de recursos de varios servicios.
  def test_total_recursos_de_varios_servicios
    segundo_servicio = Emergencias::ServicioUrgencias.new(
      nombre: 'Urgencias Centro',
      identificador: 'SU-002'
    )

    area_ocupada = Emergencias::Recursos::Reanimacion.new(
      identificador: 'REA-006',
      estado: :ocupado
    )

    @servicio.registrar_recurso(@area)
    segundo_servicio.registrar_recurso(area_ocupada)

    total = Emergencias::ServicioUrgencias.total_recursos(
      [@servicio, segundo_servicio],
      Emergencias::Recursos::AreaAtencion
    )

    assert_equal 2, total
  end

  # Comprueba que el recuento total acepta clases base y subclases.
  def test_total_recursos_admite_clases_base
    otra_area = Emergencias::Recursos::Triaje.new(
      identificador: 'TR-003'
    )

    @servicio.registrar_recurso(@area)
    @servicio.registrar_recurso(otra_area)

    total = Emergencias::ServicioUrgencias.total_recursos(
      [@servicio],
      Emergencias::Recursos::AreaAtencion
    )

    assert_equal 2, total
  end

  # Comprueba que el recuento total de Recurso incluye todas las categorías.
  def test_total_recursos_admite_clase_recurso
    @servicio.registrar_recurso(@area)
    @servicio.registrar_recurso(@medico)
    @servicio.registrar_recurso(@vehiculo)

    total = Emergencias::ServicioUrgencias.total_recursos(
      [@servicio],
      Emergencias::Recursos::Recurso
    )

    assert_equal 3, total
  end

  # Comprueba que el recuento rechaza una colección incorrecta.
  def test_total_recursos_rechaza_servicios_no_validos
    assert_raises(ArgumentError) do
      Emergencias::ServicioUrgencias.total_recursos(
        [@servicio, 'No es un servicio'],
        Emergencias::Recursos::AreaAtencion
      )
    end
  end

  # Comprueba que el recuento rechaza un tipo incorrecto.
  def test_total_recursos_rechaza_tipo_no_valido
    assert_raises(ArgumentError) do
      Emergencias::ServicioUrgencias.total_recursos(
        [@servicio],
        String
      )
    end
  end

  # Comprueba la fusión de las colecciones de dos servicios.
  def test_fusionar_servicios
    segundo_servicio = Emergencias::ServicioUrgencias.new(
      nombre: 'Urgencias Centro',
      identificador: 'SU-002'
    )

    otra_area = Emergencias::Recursos::Triaje.new(
      identificador: 'TR-004'
    )

    otro_medico = Emergencias::Recursos::MedicoUrgencias.new(
      identificador: 'MED-002'
    )

    otro_vehiculo = Emergencias::Recursos::AmbulanciaSVB.new(
      identificador: 'SVB-002'
    )

    otro_paciente = Emergencias::Paciente.new(
      nombre: 'María López',
      identificador: 'P-002',
      nivel_triaje: Emergencias::NIVEL_III
    )

    @servicio.registrar_recurso(@area)
    @servicio.registrar_recurso(@medico)
    @servicio.registrar_recurso(@vehiculo)
    @servicio.registrar_paciente(@paciente)

    segundo_servicio.registrar_recurso(otra_area)
    segundo_servicio.registrar_recurso(otro_medico)
    segundo_servicio.registrar_recurso(otro_vehiculo)
    segundo_servicio.registrar_paciente(otro_paciente)

    fusion = Emergencias::ServicioUrgencias.fusionar(
      @servicio,
      segundo_servicio
    )

    assert_instance_of Emergencias::ServicioUrgencias, fusion
    assert_equal 2, fusion.areas.length
    assert_equal 2, fusion.personal.length
    assert_equal 2, fusion.vehiculos.length
    assert_equal 2, fusion.pacientes.length
  end

  # Comprueba que la fusión no duplica recursos ni pacientes iguales.
  def test_fusionar_servicios_evitar_duplicados
    segundo_servicio = Emergencias::ServicioUrgencias.new(
      identificador: 'SU-002'
    )

    @servicio.registrar_recurso(@area)
    segundo_servicio.registrar_recurso(@area)

    @servicio.registrar_paciente(@paciente)
    segundo_servicio.registrar_paciente(@paciente)

    fusion = Emergencias::ServicioUrgencias.fusionar(
      @servicio,
      segundo_servicio
    )

    assert_equal 1, fusion.areas.length
    assert_equal 1, fusion.pacientes.length
  end

  # Comprueba que la fusión conserva la hora de clasificación.
  def test_fusionar_servicios_conserva_hora_de_clasificacion
    segundo_servicio = Emergencias::ServicioUrgencias.new(
      identificador: 'SU-002'
    )

    hora = Time.new(2026, 11, 20, 11, 45, 0)

    @servicio.registrar_paciente(
      @paciente,
      hora_clasificacion: hora
    )

    fusion = Emergencias::ServicioUrgencias.fusionar(
      @servicio,
      segundo_servicio
    )

    assert_equal hora, fusion.pacientes.first[:hora_clasificacion]
  end

  # Comprueba que la fusión exige dos servicios válidos.
  def test_fusionar_rechaza_argumentos_no_validos
    assert_raises(ArgumentError) do
      Emergencias::ServicioUrgencias.fusionar(
        @servicio,
        'No es un servicio'
      )
    end
  end

  # Comprueba que recursos_que filtra con un bloque como predicado.
  def test_recursos_que_filtra_con_un_predicado
    enfermero = Emergencias::Recursos::Enfermero.new(identificador: 'ENF-9', turno: :tarde)
    medico = Emergencias::Recursos::MedicoUrgencias.new(identificador: 'MED-9')
    @servicio.registrar_recurso(enfermero)
    @servicio.registrar_recurso(medico)

    de_tarde = @servicio.recursos_que(Emergencias::Recursos::Personal) { |p| p.turno == :tarde }
    libres = @servicio.recursos_que { |recurso| recurso.estado == :libre }

    assert_equal [enfermero], de_tarde
    assert_includes libres, medico
  end

  # Comprueba los errores de recursos_que.
  def test_recursos_que_valida_sus_argumentos
    assert_raises(ArgumentError) { @servicio.recursos_que }
    assert_raises(ArgumentError) { @servicio.recursos_que(String) { true } }
  end

  # Comprueba que buscar_area_disponible acepta un predicado adicional.
  def test_buscar_area_disponible_con_predicado_adicional
    triaje = Emergencias::Recursos::Triaje.new(identificador: 'TRI-9')
    observacion = Emergencias::Recursos::Observacion.new(identificador: 'OBS-9')
    @servicio.registrar_recurso(triaje)
    @servicio.registrar_recurso(observacion)

    sin_bloque = @servicio.buscar_area_disponible(Emergencias::NIVEL_III)
    con_bloque = @servicio.buscar_area_disponible(Emergencias::NIVEL_III) do |area|
      area.is_a?(Emergencias::Recursos::Observacion)
    end

    assert_same triaje, sin_bloque
    assert_same observacion, con_bloque
  end

  # Comprueba que informe_texto devuelve el estado del servicio.
  def test_informe_texto_describe_el_servicio
    @servicio.registrar_recurso(
      Emergencias::Recursos::Triaje.new(identificador: 101, nombre: 'Triaje A')
    )

    texto = @servicio.informe_texto

    assert_equal Emergencias::Informe.generar(@servicio), texto
    assert_includes texto, 'SERVICIO DE URGENCIAS: Urgencias Hospital General (ID: #SU-001)'
    assert_includes texto, '• [ID: #101] Triaje A'
  end

  # Comprueba que el bloque de informe_texto actúa como predicado.
  def test_informe_texto_con_predicado
    @servicio.registrar_recurso(Emergencias::Recursos::Triaje.new(identificador: 101))
    @servicio.registrar_recurso(
      Emergencias::Recursos::Observacion.new(identificador: 102, estado: :no_disponible)
    )

    texto = @servicio.informe_texto { |elemento| elemento.estado == :libre }

    assert_includes texto, '[1] ÁREAS DE ATENCIÓN (1)'
    refute_includes texto, '#102'
  end

  # Comprueba que mostrar_estado escribe el informe en una salida.
  def test_mostrar_estado_escribe_en_la_salida
    salida = StringIO.new

    @servicio.mostrar_estado(salida)

    assert_equal "#{@servicio.informe_texto}\n", salida.string
  end

  # Comprueba que mostrar_estado también admite un predicado.
  def test_mostrar_estado_con_predicado
    @servicio.registrar_recurso(Emergencias::Recursos::Triaje.new(identificador: 101))
    salida = StringIO.new

    @servicio.mostrar_estado(salida) { |elemento| elemento.is_a?(Emergencias::Paciente) }

    assert_includes salida.string, '[1] ÁREAS DE ATENCIÓN (0)'
  end

  # Comprueba que la superclase del servicio es Object.
  def test_la_superclase_del_servicio_es_object
    assert_equal Object, Emergencias::ServicioUrgencias.superclass
    assert_instance_of Emergencias::ServicioUrgencias, @servicio
  end

  # Comprueba la herencia múltiple: Enumerable e Indicadores como mixins.
  def test_el_servicio_incluye_enumerable_e_indicadores
    ancestros = Emergencias::ServicioUrgencias.ancestors

    assert_equal [Emergencias::ServicioUrgencias, Emergencias::Indicadores, Enumerable],
                 ancestros.take(3)
    assert_includes ancestros, Object
    refute_includes ancestros, Comparable
  end

  # Comprueba que el servicio es un Enumerable pero no un Comparable.
  def test_el_servicio_es_enumerable
    assert_kind_of Enumerable, @servicio
    assert_kind_of Emergencias::Indicadores, @servicio
    assert Enumerable === @servicio
    refute_kind_of Comparable, @servicio
  end

  # Comprueba que Enumerable es un módulo y no una clase.
  def test_enumerable_es_un_modulo
    assert_instance_of Module, Enumerable
    refute_kind_of Class, Enumerable
    assert_includes Enumerable.instance_methods, :any?
    assert_includes Enumerable.instance_methods, :min
    assert_includes Enumerable.instance_methods, :max
  end

  # Comprueba qué módulo o clase aporta cada método del servicio.
  def test_origen_de_los_metodos_heredados
    assert_equal Emergencias::ServicioUrgencias,
                 Emergencias::ServicioUrgencias.instance_method(:each).owner
    assert_equal Enumerable, Emergencias::ServicioUrgencias.instance_method(:max).owner
    assert_equal Enumerable, Emergencias::ServicioUrgencias.instance_method(:any?).owner
    assert_equal Emergencias::Indicadores,
                 Emergencias::ServicioUrgencias.instance_method(:componer).owner
  end

  # Comprueba que el servicio responde a los métodos de Enumerable.
  def test_el_servicio_responde_a_los_metodos_de_enumerable
    %i[any? all? none? min max minmax min_by max_by sort map select count first].each do |metodo|
      assert_respond_to @servicio, metodo
    end
  end
end
