
# frozen_string_literal: true

# Módulo principal de la gema.
module Emergencias
  # Agrupa los indicadores funcionales de un servicio de urgencias.
  #
  # Los métodos utilizan transformaciones de Enumerable y funciones
  # recibidas como argumentos para calcular indicadores sin modificar
  # las colecciones originales del servicio.
  module Indicadores
    # Calcula el indicador de personal asistencial por cama.
    #
    # Cuenta médicos de urgencias, enfermeros y TCAE del turno indicado.
    # Las camas se ponderan mediante la función recibida como argumento.
    #
    # La ponderación es una clausura que puede capturar valores externos.
    #
    # @param turno [Symbol] turno que se desea consultar.
    # @param ponderacion [Proc] función que recibe un área y devuelve su peso.
    # @return [Float] cociente de personal asistencial por cama ponderada.
    # @raise [ArgumentError] si el turno o la ponderación no son válidos.
    def indicador_personal_por_cama(
      turno: :manana,
      ponderacion: ->(_area) { 1.0 }
    )
      unless Recursos::Personal::TURNOS.include?(turno)
        raise ArgumentError, 'Turno no válido'
      end

      unless ponderacion.respond_to?(:call)
        raise ArgumentError, 'La ponderación debe ser una función'
      end

      tipos_asistenciales = [
        Recursos::MedicoUrgencias,
        Recursos::Enfermero,
        Recursos::TCAE
      ]

      personal_asistencial = each_personal.select do |miembro|
        miembro.turno == turno &&
          tipos_asistenciales.any? { |tipo| miembro.is_a?(tipo) }
      end

      camas_ponderadas = each_area.sum do |area|
        peso = ponderacion.call(area)

        unless peso.is_a?(Numeric) && peso.finite? && peso.positive?
          raise ArgumentError, 'La ponderación debe devolver un número positivo'
        end

        area.numero_camas * peso
      end

      return 0.0 if camas_ponderadas.zero?

      personal_asistencial.count.to_f / camas_ponderadas
    end

    # Calcula la cobertura de vehículos disponibles.
    #
    # Para cada vehículo libre, contabiliza las necesidades de tripulación
    # mínima por rol. Compara esas necesidades con el personal del turno.
    # El resultado es la cobertura más baja entre los roles y nunca supera 1.
    #
    # @param turno [Symbol] turno que se desea consultar.
    # @return [Float] cobertura entre 0.0 y 1.0.
    # @raise [ArgumentError] si el turno no es válido.
    def cobertura_vehiculos(turno: :manana)
      unless Recursos::Personal::TURNOS.include?(turno)
        raise ArgumentError, 'Turno no válido'
      end

      requisitos = {
        Recursos::AmbulanciaSVB => [Recursos::TES],
        Recursos::AmbulanciaSVA => [
          Recursos::MedicoUrgencias,
          Recursos::Enfermero,
          Recursos::TES
        ],
        Recursos::VehiculoIntervencionRapida => [
          Recursos::MedicoUrgencias,
          Recursos::Enfermero
        ],
        Recursos::HelicopteroMedicalizado => [
          Recursos::MedicoUrgencias,
          Recursos::Enfermero,
          Recursos::Piloto
        ]
      }

      demanda = each_vehiculo
                .select { |vehiculo| vehiculo.estado == :libre }
                .flat_map do |vehiculo|
        requisito = requisitos.find do |tipo, _roles|
          vehiculo.is_a?(tipo)
        end

        requisito ? requisito.last : []
      end
                .tally

      return 1.0 if demanda.empty?

      personal_del_turno = each_personal.select do |miembro|
        miembro.turno == turno
      end

      coberturas = demanda.map do |rol, cantidad_necesaria|
        cantidad_disponible = personal_del_turno.count do |miembro|
          miembro.is_a?(rol)
        end

        cantidad_disponible.to_f / cantidad_necesaria
      end

      [coberturas.min, 1.0].min
    end

    # Calcula el indicador de presión asistencial.
    #
    # Relaciona el número de pacientes asignados a las áreas de atención
    # con el número de camas que permanecen libres en dichas áreas.
    #
    # Utiliza transformaciones de Enumerable para calcular ambos valores.
    #
    # @return [Float] cociente entre pacientes asignados y camas libres.
    #   Devuelve 0.0 si no hay pacientes ni camas libres.
    #   Devuelve Float::INFINITY si hay pacientes y ninguna cama libre.
    def indicador_presion_asistencial
      pacientes_asignados = each_area.sum do |area|
        area.pacientes_asignados.length
      end

      camas_libres = each_area.sum do |area|
        [area.numero_camas - area.pacientes_asignados.length, 0].max
      end

      return 0.0 if pacientes_asignados.zero? && camas_libres.zero?
      return Float::INFINITY if camas_libres.zero?

      pacientes_asignados.to_f / camas_libres
    end

    # Crea una función que compone varias funciones en orden.
    #
    # Cada función recibe el resultado de la función anterior.
    # La composición se ejecuta de derecha a izquierda, siguiendo
    # la convención matemática habitual.
    #
    # @param funciones [Array<Proc>] funciones que se desean componer.
    # @return [Proc] función resultante de la composición.
    # @raise [ArgumentError] si alguna función no admite llamadas.
    #
    # @example Componer dos transformaciones
    #   duplicar = ->(numero) { numero * 2 }
    #   incrementar = ->(numero) { numero + 1 }
    #   composicion = servicio.componer(duplicar, incrementar)
    #   composicion.call(3) # => 8
    def componer(*funciones)
      unless funciones.all? { |funcion| funcion.respond_to?(:call) }
        raise ArgumentError, 'Todas las funciones deben ser invocables'
      end

      lambda do |valor|
        funciones.reverse.reduce(valor) do |resultado, funcion|
          funcion.call(resultado)
        end
      end
    end
  end
end
