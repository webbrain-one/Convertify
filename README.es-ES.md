

![Convertify-Logo-Header](https://user-images.githubusercontent.com/20470485/44062049-b0e8792c-9f0f-11e8-81b0-73d65235c958.png)

# Convertify

<a href="https://itunes.apple.com/us/app/convertify-share-music/id1424728187"><img src="https://user-images.githubusercontent.com/20470485/45723747-a3dd1200-bb67-11e8-9eca-eeec88a833ca.png" height="40px"></img></a>

![Tests](https://github.com/AFRUITPIE/Convertify/workflows/Tests/badge.svg?branch=master&event=push)

Convierte listas de reproducción de Apple Music y Spotify con facilidad, y abre enlaces de un servicio en el otro de manera más sencilla. ¡Solo copia, pega y Convertify!

## Cómo usar

Simplemente copia un enlace a un álbum, artista o canción de Apple Music o Spotify, y abre Convertify. Detectará el enlace automáticamente y te permitirá abrirlo en la aplicación correspondiente. ¡Genial!

## Cómo empezar

Estas instrucciones te ayudarán a obtener una copia del proyecto en funcionamiento en tu máquina local con fines de desarrollo y pruebas. Consulta la sección de despliegue para obtener notas sobre cómo desplegar el proyecto en un sistema en producción.

### Requisitos previos

- [Xcode 11](https://apps.apple.com/us/app/xcode/id497799835?mt=12) o una versión más reciente 
- [Cuenta de Spotify](https://www.spotify.com/) (Premium **no** es necesario, la aplicación tampoco es necesaria. La consola de desarrollador SÍ es necesaria)
- [Cuenta de desarrollador de Apple](https://developer.apple.com)

### Instalación

Gracias a [Swift Package Manager](https://github.com/apple/swift-package-manager) en Xcode 11, todo lo que tienes que hacer es abrir `Convertify.xcodeproj` en Xcode 11.

## Ejecutar las pruebas

Ejecuta las pruebas dentro de Xcode. Las pruebas incluidas deben ejecutarse en un dispositivo/simulador con iOS 11.4 o superior.

## Construido con

- [AlamoFire](https://github.com/Alamofire/Alamofire) - Para las solicitudes HTTP a Apple Music y Spotify
- [SDWebImage](https://github.com/SDWebImage/SDWebImage) - Para cargar la portada de los álbumes en la vista de la lista de reproducción
- [SwiftyJSON](https://github.com/SwiftyJSON/SwiftyJSON) - Para un análisis y manejo de JSON más sencillos
- [CupertinoJWT](https://github.com/ethanhuang13/CupertinoJWT) - Para generar los tokens de Apple Music de forma segura
- [Pastel](https://github.com/cruisediary/Pastel) – Para la pantalla de conversión estética
- [SpotifyLogin](https://github.com/spotify/SpotifyLogin) – Para la gestión de credenciales de Spotify

## Autores

- **Hayden Hong** - _Desarrollador principal_ - [Sitio web personal](haydenhong.com)
