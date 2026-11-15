# Освещение замка

Проект использует Godot 4.7 и режим Compatibility. Настенный фонарь теперь отдельная сцена с `PointLight2D`. Скрипт меняет энергию и положение света по времени, а геометрия площадок создаёт тени через `LightOccluder2D`. Мягкий спад задаёт текстура источника света. Общий фон задаёт `CanvasModulate`.

[2D lights and shadows](https://docs.godotengine.org/en/stable/tutorials/2d/2d_lights_and_shadows.html) · [LightOccluder2D](https://docs.godotengine.org/en/stable/classes/class_lightoccluder2d.html)
