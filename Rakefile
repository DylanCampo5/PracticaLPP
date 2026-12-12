# frozen_string_literal: true

# Cargamos Rake, la herramienta que permite definir tareas automatizadas.
require 'rake'

# Cargamos la biblioteca Rake::TestTask para ejecutar las pruebas con MiniTest.
require 'rake/testtask'

# Definimos la tarea encargada de ejecutar todos los tests del proyecto.
Rake::TestTask.new do |task|
  # Indicamos que la carpeta test contiene los archivos de pruebas.
  task.libs << 'test'

  # Seleccionamos todos los archivos cuyo nombre comienza por test_.
  task.pattern = 'test/**/test_*.rb'

  # Mostramos una salida detallada durante la ejecución de las pruebas.
  task.verbose = true
end

# Definimos una tarea para generar la documentación mediante RDoc.
desc 'Generar la documentación del proyecto con RDoc'
task :doc do
  # Ejecutamos RDoc sobre los archivos de la biblioteca.
  sh 'rdoc --main README.md lib README.md'
end

# Establecemos la tarea de pruebas como tarea predeterminada.
# Así, al ejecutar simplemente "rake", se ejecutarán los tests.
task default: :test
