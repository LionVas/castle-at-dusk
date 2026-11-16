# Погони, патрули и звуки

16 ноября 2026 г. Обнаружение учитывает высоту и видимость отдельно от радиуса попадания. Враги проверяют площадку под ногами и пробуют траекторию прыжка своей коллизией. Для звуков использованы Kenney Impact Sounds, Jump Landing Sound и Dungeon Ambience из локальной подборки.

[PhysicsBody2D](https://docs.godotengine.org/en/stable/classes/class_physicsbody2d.html) · [AudioStreamPlayer2D](https://docs.godotengine.org/en/stable/classes/class_audiostreamplayer2d.html)

Для боевых прыжков `PhysicsServer2D.body_test_motion()` проверяет траекторию по камню через `exclude_bodies`. При исполнении прыжка персонажи сталкиваются друг с другом. Удар рыцаря использует Ground Explosion из Legacy Collection, а отдельная голосовая реакция вампира взята из CC0-записи thebardofblasphemy.

[PhysicsTestMotionParameters2D](https://docs.godotengine.org/en/stable/classes/class_physicstestmotionparameters2d.html) · [Grunts of Male Death and Pain](https://lpc.opengameart.org/node/4089)
