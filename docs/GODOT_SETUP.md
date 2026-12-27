# Работа с Godot 4.5.1

## Открытие на Windows

Используйте Standard x86_64 из [архива Godot](https://godotengine.org/download/archive/4.5.1-stable/). На рабочем компьютере portable-версия расположена в D:\dvor\engine. Файл _sc_ хранит данные редактора рядом с программой. Для запуска редактора из корня репозитория выполните в PowerShell

```powershell
& ..\engine\Godot_v4.5.1-stable_win64.exe --editor --path . --rendering-driver opengl3_angle
```

Также можно запустить менеджер проектов, нажать Import и выбрать project.godot. Дождитесь импорта. F5 запускает Main. F6 запускает текущую сцену отдельно. Для игры используйте F5, поскольку у двора нет собственной камеры и игрока. Для просмотра двора в редакторе дважды нажмите scenes/environments/yard.tscn и выберите вкладку 3D. Выделите объект в дереве сцены и нажмите F для фокусировки.

## Редактирование

1. Откройте scenes/characters/obrygan.tscn и выберите корень. Inspector показывает Speed, Health, Stamina, Level и Display Name. У Sprite меняются Pixel Size, Offset и Sprite Frames. В нижней панели SpriteFrames выберите walk_se, проверьте порядок изображений и FPS. Для замены PNG с теми же именами используйте [инструкцию](ART_GUIDE.md).
2. В yard.tscn перемещайте корень экземпляра скамейки или машины инструментом W в плоскости XZ. Y основания оставляйте равным нулю. Для новой копии выделите объект и нажмите Ctrl+D или перетащите scenes/objects/tree.tscn из FileSystem в сцену. Для машины меняйте Paint, Facing Back и поворот Y с шагом 90°. Чтобы изменить материал всех копий, откройте сцену объекта и выберите Mesh, затем Material и Albedo. Для индивидуальной замены создайте уникальный ресурс.
3. После перемещения препятствий выделите Yard и нажмите Bake NavigationMesh на панели 3D. Сохраните сцену и resources/maps/yard.tres. Альтернатива после сохранения сцены — команда bake ниже. В меню Debug включите Visible Collision Shapes и Visible Navigation до запуска.
4. Настройте Sun через Rotation, Light Color, Energy и Shadow. У Day откройте Environment и настройте Ambient Light. Для другого времени суток сохраните вариант ресурса и измените угол солнца.
5. Откройте main.tscn, выделите CameraRig. Camera Size задаёт видимую высоту, Pitch и Yaw — наклон и азимут. Follow Speed определяет плавность, Minimum Zoom и Maximum Zoom ограничивают размер. Предпросмотр доступен через Camera в camera_rig.tscn. В игре положение центра следует за героем.

## Проверка и экспорт

Команды PowerShell из корня проекта

```powershell
$godot = '..\engine\Godot_v4.5.1-stable_win64_console.exe'
& $godot --headless --import
& $godot --headless --script tools/bake.gd
& $godot --headless --fixed-fps 60 --script tests/check.gd
& $godot --script tests/check.gd
New-Item -ItemType Directory -Force build/windows
& $godot --headless --export-release "Windows Desktop" build/windows/Dvor.exe
```

Запекайте только при изменении карты. Графическая проверка обновляет три PNG в docs. Для обычной проверки нажмите F5 и пройдите вокруг машин. При первом экспорте на другом компьютере откройте Editor → Manage Export Templates, установите шаблоны именно для 4.5.1.stable из сети или файла .tpz. В Project → Export выберите Windows Desktop, x86_64, снимите Export With Debug и укажите build/windows/Dvor.exe. Для Linux и macOS нужны соответствующие пресеты и проверка на целевой ОС.

## Проверка готовой сборки

После экспорта запустите тест с пакетом ресурсов из готового EXE. Скрипт теста берётся из репозитория по абсолютному пути, а сцены и профили загружаются из сборки.

```powershell
& $godot --headless --fixed-fps 60 --main-pack (Resolve-Path build/windows/Dvor.exe) --script (Resolve-Path tests/check.gd)
```

Проверьте код возврата и строку `PASS Tab selects IT guy on route`. Если тест исходников проходит, а в сборке отсутствует герой, перенесите папку `.godot/exported` за пределы `.godot` в отдельную папку под `build/archive`, повторите экспорт и проверку.

## VS Code и Codex

Откройте каталог, содержащий project.godot. В VS Code установите Godot Tools и укажите путь к Godot 4. Держите проект открытым в редакторе Godot для сервера языка. Для внешнего редактора настройте Editor Settings → Text Editor → External. Перед передачей работы Codex сохраните сцены и укажите изменяемые пути. После внешней правки выберите перезагрузку сцены, если нет несохранённых правок. Не редактируйте одну сцену параллельно в двух редакторах. Сверяйте git diff и запускайте проверки выше.
