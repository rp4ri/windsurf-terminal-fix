# 🛠️ Windsurf Terminal Fix para Windows

Una solución completa para el problema común de la terminal de Windsurf que no ejecuta comandos en Windows.

## 📋 Tabla de Contenidos

- [Problema](#-problema)
- [Causa Raíz](#-causa-raíz)
- [Solución Rápida](#-solución-rápida)
- [Solución Detallada](#-solución-detallada)
- [Diagnóstico](#-diagnóstico)
- [Comandos Usados](#-comandos-usados)
- [Por Qué Funciona](#-por-qué-funciona)
- [Problemas Comunes](#-problemas-comunes)

## 🚨 Problema

### Síntomas:
- ✅ Los comandos funcionan en terminal del sistema (PowerShell/CMD)
- ❌ Los mismos comandos no funcionan en la terminal integrada de Windsurf
- ❌ Errores como "comando no encontrado" o "no se reconoce el comando"
- ❌ Variables PATH no disponibles en Windsurf

### Herramientas Afectadas:
- `node`, `npm`, `pnpm`
- `git`
- `python`, `pip`, `uv`
- `terraform`, `tofu`
- Cualquier herramienta instalada fuera de `C:\Windows\System32`

## 🔍 Causa Raíz

**Windsurf (basado en Electron) no hereda automáticamente las variables de entorno del sistema Windows.**

### Explicación Técnica:
1. **Aislamiento de Electron**: Windsurf ejecuta en un proceso Electron aislado
2. **PATH no heredado**: No accede al PATH completo del usuario/sistema
3. **Shell Integration**: Los problemas de integración pueden bloquear comandos
4. **Sandboxing**: Windows aplica restricciones adicionales a aplicaciones Electron

## ⚡ Solución Rápida

### 1. Ejecutar script de diagnóstico:
```powershell
.\windsurf_diagnostics.ps1
```

### 2. Aplicar configuración automática:
```powershell
# Copiar settings.json template al directorio de Windsurf
Copy-Item ".\settings-template.json" "$env:APPDATA\Windsurf\User\settings.json"
```

### 3. Reiniciar Windsurf completamente

## 🔧 Solución Detallada

### Paso 1: Diagnosticar el PATH actual
```powershell
# Ver PATH en terminal del sistema
$env:PATH -split ';' | Select-Object -First 10

# Verificar herramientas disponibles
Get-Command git, node, npm, python -ErrorAction SilentlyContinue
```

### Paso 2: Localizar configuración de Windsurf
```powershell
# Verificar si existe el archivo de configuración
Test-Path "$env:APPDATA\Windsurf\User\settings.json"

# Ver contenido actual
Get-Content "$env:APPDATA\Windsurf\User\settings.json"
```

### Paso 3: Limpiar caché de Windsurf
```powershell
# Limpiar caché para forzar recarga
Remove-Item -Path "$env:APPDATA\Windsurf\Cache\*" -Recurse -Force -ErrorAction SilentlyContinue
```

### Paso 4: Configurar PATH explícito
Editar `%APPDATA%\Windsurf\User\settings.json`:

```json
{
    // Terminal configuration - Multiple approaches
    "terminal.integrated.shellIntegration.enabled": false,
    "terminal.integrated.defaultProfile.windows": "PowerShell",
    "terminal.integrated.profiles.windows": {
        "PowerShell": {
            "source": "PowerShell",
            "args": ["-NoProfile", "-NoLogo"],
            "env": {
                "PATH": "C:\\Program Files\\nodejs;C:\\Program Files\\Git\\cmd;C:\\Users\\${env:USERNAME}\\AppData\\Roaming\\npm;C:\\Users\\${env:USERNAME}\\AppData\\Local\\Programs\\Python\\Python313;C:\\Users\\${env:USERNAME}\\AppData\\Local\\Programs\\Python\\Python313\\Scripts;${env:PATH}"
            }
        }
    },
    "terminal.integrated.env.windows": {
        "PATH": "C:\\Program Files\\nodejs;C:\\Program Files\\Git\\cmd;C:\\Users\\${env:USERNAME}\\AppData\\Roaming\\npm;C:\\Users\\${env:USERNAME}\\AppData\\Local\\Programs\\Python\\Python313;C:\\Users\\${env:USERNAME}\\AppData\\Local\\Programs\\Python\\Python313\\Scripts;${env:PATH}"
    }
}
```

### Paso 5: Reiniciar y verificar
```powershell
# Ejecutar diagnóstico en Windsurf
.\windsurf_diagnostics.ps1
```

## 🔬 Diagnóstico

### Script de Diagnóstico Incluido
El script `windsurf_diagnostics.ps1` verifica:

- ✅ Versión de PowerShell
- ✅ Directorio de trabajo
- ✅ Usuario actual
- ✅ Análisis del PATH (conteo y primeras 10 entradas)
- ✅ Disponibilidad de herramientas críticas
- ✅ Versiones de Node.js/npm/pnpm
- ✅ Versiones de Python/uv

### Ejemplo de salida exitosa:
```
=== WINDSURF ENVIRONMENT DIAGNOSIS ===
Shell: 5.1.26100.5074
Working Directory: C:\Users\rodri\piton\windsurf-terminal-fix
User: rodri

=== CRITICAL TOOLS AVAILABILITY ===
✅ git : C:\Program Files\Git\cmd\git.exe
✅ node : C:\Program Files\nodejs\node.exe
✅ npm : C:\Program Files\nodejs\npm.ps1
✅ pnpm : C:\Users\rodri\AppData\Roaming\npm\pnpm.ps1
✅ python : C:\Users\rodri\AppData\Local\Programs\Python\Python313\python.exe
✅ uv : C:\Users\rodri\AppData\Local\Programs\Python\Python313\Scripts\uv.exe
```

## 💻 Comandos Usados

### Comandos de Diagnóstico:
```powershell
# Analizar PATH del sistema
$env:PATH -split ';' | Select-Object -First 10

# Verificar herramientas disponibles
Get-Command pnpm, node, git, python, uv -ErrorAction SilentlyContinue

# Verificar configuración de Windsurf
Test-Path "$env:APPDATA\Windsurf\User\settings.json"
```

### Comandos de Configuración:
```powershell
# Limpiar caché
Remove-Item -Path "$env:APPDATA\Windsurf\Cache\*" -Recurse -Force

# Ejecutar script de diagnóstico
PowerShell -ExecutionPolicy Bypass -File "windsurf_diagnostics.ps1"
```

### Comandos de Verificación:
```powershell
# Probar herramientas en Windsurf
node --version
npm --version
pnpm --version
git --version
python --version
uv --version
```

## 🧠 Por Qué Funciona

### 1. **PATH Explícito**
- **Problema**: Windsurf no hereda PATH automáticamente
- **Solución**: Definimos PATH completo en `settings.json`
- **Resultado**: Todas las herramientas están disponibles

### 2. **Shell Integration Deshabilitado**
- **Problema**: Integration puede interferir con comandos
- **Solución**: `"terminal.integrated.shellIntegration.enabled": false`
- **Resultado**: Comandos ejecutan sin interferencias

### 3. **Perfil PowerShell Limpio**
- **Problema**: Perfiles de usuario pueden causar conflictos
- **Solución**: Argumentos `-NoProfile -NoLogo`
- **Resultado**: Shell inicia sin conflictos

### 4. **Configuración Redundante**
- **Problema**: Diferentes versiones de Windsurf usan diferentes configuraciones
- **Solución**: Definimos PATH en múltiples lugares
- **Resultado**: Funciona independientemente de la versión

### 5. **Caché Limpio**
- **Problema**: Configuraciones corruptas en caché
- **Solución**: Limpiar `%APPDATA%\Windsurf\Cache`
- **Resultado**: Fuerza recarga de configuración

## 🐛 Problemas Comunes

### "Los comandos siguen sin funcionar"
**Solución**: Alternar shell integration:
```json
"terminal.integrated.shellIntegration.enabled": true  // o false
```

### "PATH no se actualiza"
**Solución**: Verificar sintaxis de rutas:
```json
// ✅ Correcto
"PATH": "C:\\Program Files\\nodejs;${env:PATH}"

// ❌ Incorrecto  
"PATH": "C:\Program Files\nodejs;${env:PATH}"
```

### "Permisos denegados"
**Solución**: 
1. Ir a "System Settings → Privacy & Security"
2. Buscar Windsurf y dar permisos
3. Ejecutar Windsurf como administrador (temporal)

### "Script de diagnóstico no ejecuta"
**Solución**:
```powershell
# Cambiar execution policy temporalmente
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process
.\windsurf_diagnostics.ps1
```


