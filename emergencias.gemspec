# frozen_string_literal: true

# Cargamos el archivo que contiene la versión de nuestra gema.
# Así evitamos escribir la versión manualmente en dos lugares distintos.
require_relative 'lib/emergencias/version'

# Gem::Specification permite definir los metadatos y la configuración
# necesarios para construir y distribuir una gema Ruby.
Gem::Specification.new do |spec|

  # Nombre con el que se identificará nuestra gema.
  spec.name = 'emergencias'

  # Versión de la gema, obtenida de la constante definida en version.rb.
  spec.version = Emergencias::VERSION

  # Información del autor o autores del proyecto.
  spec.authors = ['Dylan Campo']

  # Dirección de correo electrónico de contacto del autor.
  spec.email = ['alu0101657189@ull.edu.es']

  # Descripción breve de la funcionalidad de la gema.
  # Debe resumir su propósito en una sola frase.
  spec.summary = 'DSL para la gestión de recursos de emergencias'

  # Descripción más detallada del proyecto.
  # Explica qué permite hacer nuestra biblioteca.
  spec.description = 'Gema Ruby que permite gestionar recursos de un servicio de urgencias mediante un lenguaje de dominio específico.'

  # Dirección del repositorio donde se encuentra el código fuente.
  spec.homepage = 'https://github.com/ULL-ESIT-LPP-2627/ull-esit-lpp-26-27-07-dsl-dylancampo5'

  # Licencia bajo la que se distribuye el proyecto.
  spec.license = 'MIT'

  # Versión mínima de Ruby necesaria para utilizar la gema.
  spec.required_ruby_version = '>= 3.3.0'

  # Lista de archivos que se incluirán al construir la gema.
  # Dir.chdir(__dir__) ejecuta la búsqueda desde el directorio
  # donde se encuentra este archivo gemspec.
  # Dir[...] selecciona los archivos Ruby de lib/, el README y la licencia.
  spec.files = Dir.chdir(__dir__) do
    Dir['lib/**/*.rb', 'README.md', 'LICENSE.txt']
  end

  # Indica a RubyGems qué directorio debe utilizar para buscar
  # los archivos de la biblioteca cuando se cargue la gema.
  spec.require_paths = ['lib']
end
