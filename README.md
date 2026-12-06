# Blox Fruits Script + Injector

## Files
- `bloxfruits.lua` — script com GUI (Rayfield), auto farm, ESP, teleport, anti-afk
- `injector.cpp` — DLL injector C++17, aponta pro RobloxPlayerBeta.exe

## Usage
1. Abre Roblox + Blox Fruits
2. Roda `injector.exe hook.dll`
3. Cola `bloxfruits.lua` no console do hook e executa

## Notes
- Paths do jogo mudam por update — re-derive quando quebrar
- Coordenadas TP são First Sea
- Build: `cl /std:c++17 /O2 injector.cpp /link advapi32.lib`
