# GridCraft

**Godot 4 · GDScript · 0.5.0 preview · [MIT](LICENSE)**
[Русская версия](#русская-версия)

GridCraft pairs a 6 × 4 backpack with a 3 × 3 crafting grid. Both grids are configurable. Items can span multiple cells, and recipes match ingredient quantities in any arrangement. If the result won't fit, the ingredients stay on the bench. Tested with Godot 4.8 in headless mode. No external dependencies. The bilingual sample UI lives outside the addon.

![Workshop layout with the arrow recipe ready](docs/workshop-en.svg)

[Build the addon and demo archives](docs/release.md)

## Try it
Press **EN** above the bench to switch from Russian to English. Switching keeps the current layout, selection and recipe.
Clone this repository or extract its ZIP, import `project.godot` and press F5. For a quick start, click either recipe at the bottom, then Craft. The recipe buttons require an empty bench. Press Esc to cancel a selection. Green and red highlights show the placement footprint.

For manual crafting, click a stack and then a free cell. Hold Shift on the second click to transfer one unit. Click the same item to cancel. A single card spans every cell occupied by a long item. Move branch, flint and feather to the right grid, then press Craft to make three arrows. Hold Shift to move one herb and one cloth for a bandage. Clear returns the materials. Reset resets the demo.

Drag from any occupied cell and release over the destination. Hold Shift on release to move one unit. Select a stack and press R or Rotate to rotate around its top-left cell. Try moving the branch to the empty bench before rotating it. Save and Load manually write and restore one slot at `user://gridcraft-demo.json`. Reset leaves the save intact.

To merge stacks, drag one onto another of the same kind or click the source and then the destination. Excess units stay in the source. Hold Shift to transfer one. Try splitting cloth onto the bench and dragging it back onto the remaining cloth.

## Integrate
Copy addons/gridcraft to your project. Enable GridCraft in Project Settings → Plugins to add GridCraftBoard from the node picker, or use this script on a Node without enabling the plugin.

```gdscript
const Board = preload("res://addons/gridcraft/board.gd")

func _ready():
    var board = Board.new()
    add_child(board)
    board.bag_size = Vector2i(8, 4)
    board.configure({
        "fiber": {"size": Vector2i.ONE, "limit": 10},
        "rope": {"size": Vector2i(1, 2), "limit": 3}
    }, [{"needs": {"fiber": 2}, "out": "rope", "count": 1}])
    board.add("fiber", 5)
    var key = board.items().keys()[0]
    board.move(key, true, Vector2i.ZERO, 2)
    if not board.preview().is_empty():
        print(board.craft())
```

Set positive bag_size and bench_size before inserting items. Leave dimensions unchanged while in use. configure accepts an empty board, a catalog and an ordered recipe list. Use nonempty string IDs and positive integer limits, sizes and counts. items() returns an independent snapshot keyed by stack ID. Each entry has id, count, bench, pos and rotated. Refresh keys after changed, as returned stacks can merge.

move(key, bench, pos, amount = -1) targets an unoccupied rectangle at a zero-based top-left coordinate. True selects the workbench. Omit amount for the whole stack. preview() returns the first exact match by aggregate counts in any layout, or {}. craft() consumes the bench and inserts output into the bag. clear_bench() returns all ingredients. add, move, craft and clear_bench return false without changing inventory on failure. Insertion fills stacks then scans rows, without rearranging existing items. Some layouts require manual repacking.

`stage_recipe(index)` transfers the exact quantities for one zero-based recipe index from the bag to an empty bench. Larger rectangles go first. If ingredients or space are missing, the board stays unchanged. Call `craft()` separately to confirm.

Use `can_move(key, bench, pos, amount)` for placement previews, `rotate(key)` for a 90° turn and `footprint(item)` for occupied dimensions. Configure the catalog before calling `load_game(path)`. Both `save_game(path)` and `load_game(path)` return a boolean. JSON stores both grids, counts and orientations. Reload refreshes stack keys. Invalid data leaves the current inventory unchanged.

`merge_count(source, target, amount = -1)` previews how many units can move. `merge(source, target, amount = -1)` fills up to capacity by default. An explicit positive amount must fit completely. Both methods expect stack keys. The target keeps its orientation and position.

## Verify
Run `godot --headless -s tests/run.gd` from the project root. Exit 0 means success. For reports include Godot version, grid sizes, input sequence and expected result.

---

## Русская версия

![Мастерская с рецептом стрел](docs/workshop.svg)

Кнопка **EN** над верстаком включает английский язык. Нажмите **RU**, чтобы вернуться к русскому. Ветка и стрелы занимают цельную карточку. Для переноса захватите любую её клетку.

GridCraft объединяет рюкзак 6 × 4 и верстак 3 × 3. Размеры обеих сеток можно менять. Предметы занимают одну или несколько клеток. Если результат не помещается в рюкзак, ингредиенты остаются на верстаке.

Модуль для Godot 4 на GDScript. Проверен в Godot 4.8 без графического окна. Демосцена отделена от логики инвентаря.

### Первый запуск

**GridCraft-Demo** распакуйте в отдельную папку. В менеджере проектов Godot выберите «Импорт», откройте `project.godot` и нажмите F5. Для быстрой проверки нажмите «3 стрелы», затем «Создать». В рюкзаке появятся три стрелы.

**GridCraft-Addon** распакуйте в корень существующего проекта рядом с `project.godot`. Включите GridCraft в настройках плагинов. Этот архив содержит только модуль без демосцены.


Для подбора ингредиентов нужен пустой верстак. Клавиша Esc отменяет выбор. Зелёная подсветка показывает доступные клетки, красная предупреждает, что предмет не поместится.

Для ручной сборки выполните следующие шаги.

1. Нажмите на ветку в рюкзаке и на верхнюю левую клетку верстака. Ветка занимает две клетки по вертикали.
2. Перенесите рядом кремень и перо. Порядок свободный.
3. Нажмите «Создать». В рюкзаке появятся три стрелы.
4. Удерживая Shift при размещении, перенесите на верстак по одной единице травы и ткани, чтобы сделать бинт.

Повторный щелчок по выбранному предмету отменяет выбор. Shift при размещении переносит одну штуку. «Очистить» возвращает материалы, «Сначала» сбрасывает демосцену.

Можно перетаскивать предмет за любую его клетку. Удерживайте Shift при отпускании для переноса одной штуки. Для поворота выберите предмет и нажмите R или «Повернуть». Верхняя левая клетка останется на месте. Для примера перенесите ветку на пустой верстак и поверните её там.

«Сохранить» и «Загрузить» используют один слот `user://gridcraft-demo.json`. Сохранение ручное. «Сначала» сбрасывает сцену и оставляет файл на диске.

Чтобы объединить стопки, перетащите одну на другую или нажмите сначала на исходную, затем на целевую. Излишек останется на месте. Для проверки перенесите одну ткань на верстак с Shift и перетащите её обратно на оставшуюся ткань.

## Подключение
Скопируйте addons/gridcraft в свой проект. В настройках проекта включите GridCraft на вкладке плагинов и добавьте узел GridCraftBoard. Можно также загрузить скрипт через preload, как в [примере выше](#integrate). Интерфейс из demo подключается отдельно.

- Задайте положительные размеры bag_size и bench_size до добавления предметов. Не меняйте их при заполненной сетке.
- Вызовите configure на пустом узле. Каталог связывает строковый код предмета с размером size и пределом стопки limit. Рецепт содержит словарь ингредиентов needs, код результата out и количество count. Пример есть в demo/workshop.gd.
- add добавляет предметы в рюкзак. По сигналу changed обновляйте интерфейс из копии items(). Ключ обозначает стопку, её поля id, count, bench, pos и rotated описывают содержимое и положение. После объединения ключи могут измениться.
- move(key, bench, pos, amount) размещает стопку в свободных клетках. Для верстака передайте true. Координаты левого верхнего угла начинаются с нуля. Без amount переносится вся стопка.
- stage_recipe(index) подбирает точные количества для пустого верстака. Нумерация рецептов начинается с нуля. Сначала размещаются крупные предметы. Если места или материалов не хватает, состояние не меняется.
- preview() возвращает первый рецепт с точным совпадением количества каждого ингредиента или пустой словарь. craft() создаёт результат в рюкзаке. clear_bench() возвращает все материалы.

При ошибке операция возвращает false и сохраняет исходное состояние. Сначала заполняются неполные стопки, затем свободные клетки по строкам. Иногда нужно вручную переложить предметы.

Метод `can_move` проверяет размещение, `rotate(key)` поворачивает стопку, `footprint(item)` возвращает её размеры. Вызовите `configure` до загрузки. Методы `save_game(path)` и `load_game(path)` возвращают признак успеха. JSON хранит обе сетки, количество и ориентацию предметов. После загрузки обновите ключи стопок. При ошибке чтения инвентарь сохраняет прежнее состояние.

Метод `merge_count(source, target, amount = -1)` показывает, сколько единиц поместится в целевую стопку. Метод `merge` принимает те же ключи стопок и выполняет перенос. По умолчанию он заполняет стопку до лимита. Если указать точное количество, оно должно поместиться целиком.

## Проверка
Из корня проекта выполните `godot --headless -s tests/run.gd`. Код выхода 0 означает успех. Для сообщения об ошибке укажите версию Godot, размеры сеток, последовательность действий и ожидаемый результат.
