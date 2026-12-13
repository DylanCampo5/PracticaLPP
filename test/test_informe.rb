# frozen_string_literal: true

require_relative 'test_helper'

# Pruebas del estado del servicio de urgencias en modo texto.
#
# Comprueba las funciones puras del informe, su formato completo, los
# recuentos, el filtrado con un bloque como predicado y los casos límite.
# El servicio de prueba se construye a mano, sin usar el DSL.
class TestInforme < Minitest::Test
  # Resultado esperado para el servicio de ejemplo.
  ESPERADO = <<~TEXTO.chomp
    ================================================================================
    SERVICIO DE URGENCIAS: Hospital Universitario (ID: #001)
    ================================================================================
    [1] ÁREAS DE ATENCIÓN (1)
    --------------------------------------------------------------------------------
    • [ID: #101] Sala de Triaje A
        Estado : LIBRE
        Tipo   : Triaje
        Camas  : 4
        Triaje : Niveles 1, 2, 3
    [2] PERSONAL SANITARIO (1)
    --------------------------------------------------------------------------------
    • [ID: #201] Dra. Nombre Apellido
        Estado : LIBRE
        Rol    : Médico
        Turno  : Mañana
    [3] VEHÍCULOS Y UNIDADES MÓVILES (0)
    --------------------------------------------------------------------------------
        (ninguno)
    [4] PACIENTES REGISTRADOS (1)
    --------------------------------------------------------------------------------
    • [ID: #401] Nombre Apellido
        Estado clínico : ESTABLE
        Nivel Triaje   : 5
        Hora           : 2026-12-02 12:00:00
    ================================================================================
    RESUMEN OPERATIVO: 1 área (4 camas totales) | 1 profesional | 0 vehículos | 1 paciente
    ================================================================================
  TEXTO

  # Construye a mano el servicio de ejemplo.
  #
  # @return [void]
  def setup
    @servicio = Emergencias::ServicioUrgencias.new(
      nombre: 'Hospital Universitario', identificador: 1
    )
    @servicio.registrar_recurso(
      Emergencias::Recursos::Triaje.new(
        nombre: 'Sala de Triaje A', identificador: 101, numero_camas: 4
      ) { |area| area.niveles_compatibles = [1, 2, 3] }
    )
    @servicio.registrar_recurso(
      Emergencias::Recursos::MedicoUrgencias.new(
        nombre: 'Dra. Nombre Apellido', identificador: 201, turno: :manana
      )
    )
    @servicio.registrar_paciente(
      Emergencias::Paciente.new(
        nombre: 'Nombre Apellido', identificador: 401,
        estado: :estable, nivel_triaje: Emergencias::NIVEL_V
      ),
      hora_clasificacion: Time.new(2026, 12, 2, 12, 0, 0)
    )
  end

  # Funciones puras.

  # Comprueba el formato de los identificadores.
  #
  # @return [void]
  def test_identificador_con_tres_cifras_o_texto
    assert_equal '#001', Emergencias::Informe::IDENTIFICADOR.(1)
    assert_equal '#101', Emergencias::Informe::IDENTIFICADOR.(101)
    assert_equal '#SU-001', Emergencias::Informe::IDENTIFICADOR.('SU-001')
  end

  # Comprueba la conversión de símbolos a mayúsculas.
  #
  # @return [void]
  def test_mayusculas_sin_guiones_bajos
    assert_equal 'LIBRE', Emergencias::Informe::MAYUSCULAS.(:libre)
    assert_equal 'NO DISPONIBLE', Emergencias::Informe::MAYUSCULAS.(:no_disponible)
  end

  # Comprueba las etiquetas por clase y la etiqueta Otro.
  #
  # @return [void]
  def test_etiqueta_por_clase
    tabla = Emergencias::Informe::ETIQUETAS_ROL
    medico = Emergencias::Recursos::MedicoUrgencias.new
    otro = Emergencias::Recursos::Personal.new

    assert_equal 'Médico', Emergencias::Informe::ETIQUETA.(tabla, medico)
    assert_equal 'Otro', Emergencias::Informe::ETIQUETA.(tabla, otro)
  end

  # Comprueba el singular y el plural.
  #
  # @return [void]
  def test_plural
    assert_equal '1 área', Emergencias::Informe::PLURAL.(1, 'área', 'áreas')
    assert_equal '0 áreas', Emergencias::Informe::PLURAL.(0, 'área', 'áreas')
    assert_equal '2 áreas', Emergencias::Informe::PLURAL.(2, 'área', 'áreas')
  end

  # Comprueba los campos que se muestran de cada tipo de recurso.
  #
  # @return [void]
  def test_campos_de_areas_personal_y_vehiculos
    area = @servicio.areas.first
    medico = @servicio.personal.first
    tes = Emergencias::Recursos::TES.new(nombre: 'Ana TES')
    vehiculo = Emergencias::Recursos::AmbulanciaSVB.new(
      base_operaciones: 'Base Norte', tripulacion: [tes]
    )

    assert_equal [%w[Estado LIBRE], ['Tipo', 'Triaje'], ['Camas', 4],
                  ['Triaje', 'Niveles 1, 2, 3']],
                 Emergencias::Informe::CAMPOS_AREA.(area)
    assert_equal [%w[Estado LIBRE], %w[Rol Médico], %w[Turno Mañana]],
                 Emergencias::Informe::CAMPOS_PERSONAL.(medico)
    assert_equal [%w[Estado LIBRE], ['Tipo', 'Soporte Vital Básico'],
                  ['Base', 'Base Norte'], %w[Tripulación Ana\ TES]],
                 Emergencias::Informe::CAMPOS_VEHICULO.(vehiculo)
  end

  # Comprueba que ENTRADA compone los campos con la alineación.
  #
  # @return [void]
  def test_entrada_compone_campos_y_alineacion
    campos = ->(_elemento) { [%w[Estado LIBRE], %w[Camas 4]] }
    elemento = @servicio.areas.first

    lineas = Emergencias::Informe::ENTRADA.(campos).(elemento)

    assert_equal ['• [ID: #101] Sala de Triaje A',
                  '    Estado : LIBRE',
                  '    Camas  : 4'], lineas
  end

  # Comprueba el recuento de una sección vacía.
  #
  # @return [void]
  def test_seccion_vacia_muestra_ninguno
    lineas = Emergencias::Informe::SECCION.(
      3, 'VEHÍCULOS', [], Emergencias::Informe::CAMPOS_VEHICULO
    )

    assert_equal ['[3] VEHÍCULOS (0)', Emergencias::Informe::LINEA_SIMPLE, '    (ninguno)'],
                 lineas
  end

  # Comprueba el resumen operativo con singulares y plurales.
  #
  # @return [void]
  def test_resumen_operativo
    resumen = Emergencias::Informe.resumen_operativo(
      @servicio.areas, @servicio.personal, [], @servicio.each_paciente.to_a
    )

    assert_equal 'RESUMEN OPERATIVO: 1 área (4 camas totales) | 1 profesional | ' \
                 '0 vehículos | 1 paciente', resumen
  end

  # Informe completo.

  # Comprueba que el informe coincide con el formato esperado.
  #
  # @return [void]
  def test_el_informe_tiene_el_formato_esperado
    assert_equal ESPERADO, Emergencias::Informe.generar(@servicio)
  end

  # Comprueba el ancho de los separadores y de las líneas de datos.
  #
  # El resumen operativo es más largo que los separadores, igual que en
  # el ejemplo del enunciado, por lo que se excluye de la comprobación.
  #
  # @return [void]
  def test_ancho_de_separadores_y_lineas_de_datos
    lineas = Emergencias::Informe.generar(@servicio).lines.map(&:chomp)
    datos = lineas.reject { |linea| linea.start_with?('RESUMEN') }

    assert(datos.all? { |linea| linea.length <= Emergencias::Informe::ANCHO })
    assert_equal 4, lineas.count(Emergencias::Informe::DOBLE_LINEA)
    assert_equal 4, lineas.count(Emergencias::Informe::LINEA_SIMPLE)
  end

  # Comprueba el informe con un vehículo y su tripulación.
  #
  # @return [void]
  def test_informe_con_vehiculo_y_tripulacion
    tes = Emergencias::Recursos::TES.new(identificador: 202, nombre: 'Tec. Tripulacion')
    @servicio.registrar_recurso(tes)
    @servicio.registrar_recurso(
      Emergencias::Recursos::AmbulanciaSVB.new(
        identificador: 301, nombre: 'Ambulancia Alfa 1',
        base_operaciones: 'Base Central Norte', tripulacion: [tes]
      )
    )

    texto = Emergencias::Informe.generar(@servicio)

    assert_includes texto, '[3] VEHÍCULOS Y UNIDADES MÓVILES (1)'
    assert_includes texto, 'Tipo        : Soporte Vital Básico'
    assert_includes texto, 'Tripulación : Tec. Tripulacion'
    assert_includes texto, '2 profesionales | 1 vehículo'
  end

  # Comprueba que un predicado filtra los elementos mostrados.
  #
  # @return [void]
  def test_el_predicado_filtra_los_elementos
    solo_pacientes = ->(elemento) { elemento.is_a?(Emergencias::Paciente) }

    texto = Emergencias::Informe.generar(@servicio, solo_pacientes)

    assert_includes texto, '[1] ÁREAS DE ATENCIÓN (0)'
    assert_includes texto, '[4] PACIENTES REGISTRADOS (1)'
    assert_includes texto, 'RESUMEN OPERATIVO: 0 áreas (0 camas totales) | 0 profesionales'
  end

  # Comprueba el informe de un servicio vacío.
  #
  # @return [void]
  def test_servicio_vacio
    texto = Emergencias::Informe.generar(Emergencias::ServicioUrgencias.new)

    assert_includes texto, 'SERVICIO DE URGENCIAS: Servicio de urgencias (ID: #SU-0)'
    assert_equal 4, texto.scan('(ninguno)').length
  end

  # Comprueba el singular de las camas y el rol Otro.
  #
  # @return [void]
  def test_singular_de_camas_y_rol_otro
    servicio = Emergencias::ServicioUrgencias.new
    servicio.registrar_recurso(Emergencias::Recursos::Triaje.new(numero_camas: 1))
    servicio.registrar_recurso(Emergencias::Recursos::Personal.new)

    texto = Emergencias::Informe.generar(servicio)

    assert_includes texto, '(1 cama total)'
    assert_includes texto, 'Rol    : Otro'
  end

  # Comprueba que generar el informe no modifica el servicio.
  #
  # @return [void]
  def test_el_informe_no_modifica_el_servicio
    antes = @servicio.to_s

    Emergencias::Informe.generar(@servicio)

    assert_equal antes, @servicio.to_s
  end
end
