# Utilizar la última versión de Ubuntu
FROM debian:latest

# Actualizar los paquetes e instalar Git y Nginx
RUN apt-get update && apt-get install -y git nginx

# Eliminar la página predeterminada de Nginx
RUN rm -f /var/www/html/index.nginx-debian.html

# Clonar el repositorio 2048 en el directorio de Nginx
RUN git clone https://github.com/masonicgit/pacman /var/www/html/

# Eliminar el caché
RUN rm -rf /var/lib/apt/lists/*

# Indicar que se utilizará el puerto 80
EXPOSE 80

# Iniciar Nginx en primer plano
CMD ["apache2ctl", "-D", "FOREGROUND"]