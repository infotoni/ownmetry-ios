# Ownmetry SDK — iOS (Swift)

Librería nativa para enviar eventos a [Ownmetry](https://ownmetry.com) desde
una app iOS. Solo usa `Foundation` y `UIKit` (sin dependencias externas).

## Instalación

### Swift Package Manager

En Xcode: **File → Add Packages** → pega:

```
https://github.com/infotoni/ownmetry-ios
```

Elige la regla de versión `0.1.0`.

### CocoaPods

```ruby
pod 'Ownmetry', '~> 0.1.0'
```

## Uso

```swift
// 1. Configura (una vez, p. ej. en el arranque de la app)
Ownmetry.shared.configure(OwnmetryConfig(
    base: "https://tudominio.com/ownmetry/",
    siteId: "sitio_publico",
    token: "tok_xxx"   // Ajustes → "Fuentes API y móvil"
))

// 2. Consiente cuando el usuario acepta tu aviso de privacidad
Ownmetry.shared.consent(true)

// 3. Registra pantallas y eventos
Ownmetry.shared.screen("/checkout")
Ownmetry.shared.track("compra", properties: ["plan": "pro"])
```

## Privacidad

- No se usa IDFA/ATT (Ownmetry no envía advertising ID).
- Sin `consent(true)` no se envía nada; `consent(false)` borra la cola.
- `visitor_id`/`session_id` son aleatorios, persistidos en `UserDefaults`.

## Documentación y soporte

- Producto: https://ownmetry.com

## Licencia

MIT. Ver `LICENSE`.
