# Godot Shader Linker (GSL)

**Godot Shader Linker** переносит процедурные материалы из Blender в Godot **без запекания текстур**. Плагин считывает граф материала из Shader Editor и по связям между поддерживаемыми нодами генерирует шейдер для Godot.

[О проекте](ABOUT.md) · [English](../../README.md)

## Видеодемонстрации

- [Сравнение Silver Frost в Blender и Godot](https://github.com/Djorkin/godot-shader-linker/releases/download/v1.0.0-alpha/Silver-Frost-Blender-Godot.mp4) (10 с)
- [Импорт материала и настройка инея в инспекторе](https://github.com/Djorkin/godot-shader-linker/releases/download/v1.0.0-alpha/GSL-Silver-Frost-Workflow.mp4) (48 с)
- [Перенос пяти материалов, включая два отдельных колпачка](https://github.com/Djorkin/godot-shader-linker/releases/download/v1.0.0-alpha/GSL-Five-Materials.mp4) (51 с)

[Скачать плагин для Godot](https://github.com/Djorkin/godot-shader-linker/releases/download/v1.0.0-alpha/GSL-Godot.zip) · [Скачать аддон для Blender](https://github.com/Djorkin/godot-shader-linker/releases/download/v1.0.0-alpha/GSL_blender_exp.zip)

## Как это работает

При обычном экспорте модели из Blender в Godot можно перенести геометрию, текстуры и базовые параметры материала. Если рисунок поверхности создаётся процедурно, его часто приходится запекать в текстуру или воссоздавать вручную в движке.

GSL переносит сами вычисления. Аддон для Blender передаёт граф активного материала через локальный сервер. Плагин для Godot преобразует его в шейдер и позволяет сохранить результат как файл шейдера (`.gdshader`) или готовый материал (`.tres`).

В Godot рисунок поверхности вычисляется на GPU в реальном времени. Параметры шейдера можно менять в инспекторе и анимировать через GDScript или `AnimationPlayer`. Например, если яркостью материала в Blender управляет один параметр, после импорта можно анимировать его прямо в Godot.

## Основные возможности

- Импорт графов материалов Blender в один клик.
- Генерация шейдеров (.gdshader) и материалов (.tres).
- Сохранение процедурной логики без запекания текстур.
- Автоматический импорт используемых текстур.
- Редактирование параметров материала через Inspector.
- Анимация параметров через GDScript и AnimationPlayer.
- Генерация доступного для редактирования шейдерного кода.

## Установка 

> Для GSL v1.0.0-alpha требуются Godot 4.5+ и Blender 5.3.
> Из-за изменений в архитектуре и библиотеках совместимость с материалами предыдущих версий не гарантируется.

1. Скопируйте директорию `addons/godot_shader_linker_(gsl)` в проект Godot.  
2. В **Project → Plugins** активируйте «Godot Shader Linker (GSL)».  
3. В нижней панели редактора (**Bottom Panel**) появится вкладка **Shader Linker**.

## Установка Blender-аддона

Способ 1 - через zip (рекомендуется)

1. В Blender откройте Edit → Preferences → Add-ons → Install…
2. Выберите архив `GSL_blender_exp.zip`.
3. В списке аддонов включите GSL Exporter.
4. Перейдите в Godot - в панели Shader Linker статус станет `Status: Connected to Blender`.

Способ 2 - через Scripts Directories (удобно для разработки)

1. В Blender откройте Edit → Preferences → File Paths → Scripts Directories → Add.
2. Укажите путь к папке `Blender_side`, внутри которой находится `addons/GSL_blender_exp`.
3. Перезапустите Blender и активируйте GSL Exporter (Add-ons).
4. Перейдите в Godot - в панели Shader Linker статус станет `Status: Connected to Blender`.

## Быстрый старт
1. В Blender выберите материал в **Shader Editor**.  
2. В Godot откройте панель **Shader Linker** и нажмите **Create Shader** или **Create Material**.
3. Выберите, куда сохранить шейдер (`.gdshader`) или материал (`.tres`).
4. Если вы сохранили только шейдер, назначьте его новому `ShaderMaterial`. Примените материал к `MeshInstance3D` и проверьте результат.


# Поддерживаемые ноды

- Координаты
  - Texture Coordinate
  - Mapping

- Текстуры
  - Image Texture (проекции: Flat, Box, Sphere, Tube; интерполяции: Linear, Closest; extension: Repeat, Extend)
  - Noise Texture
  - White Noise Texture
  - Fractal Noise

- Цвет
  - Mix
  - Color Ramp (Linear, Constant)

- Преобразования
  - Map Range
  - Combine Color
  - Separate Color
  - Combine XYZ
  - Separate XYZ

- Математика
  - Math (подмножество режимов: Add, Subtract, Multiply, Divide, Power, Modulo, Floor, Ceil, Truncate, PingPong, Atan2, Compare и др.)
  - Vector Math (подмножество: Add, Subtract, Multiply, Divide, Dot Product, Cross Product, Normalize, Length, Distance, Scale, Project, Reflect, Refract, Wrap, Snap)

- Нормали и микрорельеф
  - Normal Map (Tangent Space)
  - Bump (Не полное сходство, может выдавать ошибки в некоторых случаях)

- Шейдинг
  - Principled BSDF (базовый набор, упрощённый coat)

- Выход
  - Material Output


## Известные проблемы

> GSL воспроизводит вычислительную логику поддерживаемых нод. Из-за различий между рендерерами Blender и Godot итоговый внешний вид материалов может отличаться, особенно при использовании сложного освещения, прозрачности, Transmission и Bump.

* Для материалов с `Transmission > 0` выставьте `transparency > 0`, иначе объект будет чёрным.
* Закрывайте шейдер в Shader Editor при перезаписи материала/шейдера, иначе будет версия, созданная ранее.
* Если используете `Generated` координаты на материале, перед просмотром результата выполните **Bake AABB**.
* В отдельных сочетаниях узлов итоговый сигнал может оставаться нефильтрованным, что приводит к заметному алиасингу.

## Рекомендации по визуальному соответствию с Blender
* Совместите перспективу камеры в Godot и Blender.  
* Добавьте `WorldEnvironment`, загрузите ту же HDRI (`Sky`) и поверните на 90°.  
* Во вкладке **Tonemap** выберите **Linear**.  

## Лицензия
Проект распространяется на условиях лицензии GPL-3.0-or-later.

## Атрибуции
Части реализации адаптированы из исходников Blender для достижения совпадения поведения 1 в 1 (Blender исходники распространяется по GPL-2.0-or-later):

- GPU Vector Math и утилиты:
  - source/blender/gpu/shaders/common/gpu_shader_math_vector_lib.glsl
  - source/blender/gpu/shaders/common/gpu_shader_math_base_lib.glsl
  - source/blender/gpu/shaders/material/gpu_shader_material_vector_math.glsl
- Color Ramp:
  - source/blender/gpu/shaders/common/gpu_shader_common_color_ramp.glsl
- Principled BSDF и сопутствующие функции:
  - source/blender/gpu/shaders/material/gpu_shader_material_principled.glsl
- Bump:
  - source/blender/gpu/shaders/material/gpu_shader_material_bump.glsl
- Image Texture / проекции и сэмплинг:
  - source/blender/gpu/shaders/material/gpu_shader_material_tex_image.glsl
- Noise / Fractal Noise:
  - source/blender/gpu/shaders/material/gpu_shader_material_noise.glsl
- Хэши/шума:
  - source/blender/gpu/shaders/common/gpu_shader_common_hash.glsl
- Цветовые преобразования (Cycles):
  - intern/cycles/kernel/svm/node_color.h (порт отдельных утилит)

Ссылки на конкретные участки и формулы также продублированы в шапках соответствующих `.gdshaderinc` файлов (комментарий «Portions adapted from Blender…»).


