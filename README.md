# GridCraft

**Godot 4 · GDScript · 0.1.0 preview**  
[Русская версия](#русская-версия)

> This repository currently contains documentation only. The instructions below apply to the standalone 0.1.0 archive.

GridCraft pairs a 6 × 4 backpack with a 3 × 3 crafting grid. Both grids are configurable. Items can span multiple cells, and recipes match ingredient quantities in any arrangement. If the result won't fit, the ingredients stay on the bench. Tested with Godot 4.8 in headless mode. No external dependencies. The Russian sample UI lives outside the addon.

## Try it
Unpack the archive, import `project.godot` and press F5. Click a stack and then a free cell. Hold Shift on the second click to transfer one unit. Click the same item to cancel. A vertical line marks the second cell of a tall item. Move branch, flint and feather to the right grid, then press Создать to make three arrows. Herb and cloth produce a bandage. Очистить returns the materials. Сначала resets the demo.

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

Set positive bag_size and bench_size before inserting items. Leave dimensions unchanged while in use. configure accepts an empty board, a catalog and an ordered recipe list. Use nonempty string IDs and positive integer limits, sizes and counts. items() returns an independent snapshot keyed by stack ID. Each entry has id, count, bench and pos. Refresh keys after changed, as returned stacks can merge.

move(key, bench, pos, amount = -1) targets an unoccupied rectangle at a zero-based top-left coordinate. True selects the workbench. Omit amount for the whole stack. preview() returns the first exact match by aggregate counts in any layout, or {}. craft() consumes the bench and inserts output into the bag. clear_bench() returns all ingredients. add, move, craft and clear_bench return false without changing inventory on failure. Insertion fills stacks then scans rows, without rearranging existing items. Some layouts require manual repacking. No rotation or persistence in this preview.

## Verify
Run `godot --headless -s tests/run.gd` from the project root. Exit 0 means success. For reports include Godot version, grid sizes, input sequence and expected result.

---

## Русская версия

GridCraft объединяет рюкзак 6 × 4 и верстак 3 × 3. Размеры обеих сеток можно менять. Предметы занимают одну или несколько клеток. Если результат не помещается в рюкзак, ингредиенты остаются на верстаке.

> Пока в репозитории только документация. Для запуска понадобится отдельный архив GridCraft 0.1.0.

Модуль для Godot 4 на GDScript. Проверен в Godot 4.8 без графического окна. Демосцена отделена от логики инвентаря.

### Первый запуск
Распакуйте архив, импортируйте project.godot в Godot и нажмите F5.

1. Нажмите на ветку в рюкзаке и на верхнюю левую клетку верстака. Ветка занимает две клетки по вертикали.
2. Перенесите рядом кремень и перо. Порядок свободный.
3. Нажмите «Создать». В рюкзаке появятся три стрелы.
4. Перенесите на верстак траву и ткань, чтобы сделать бинт.

Повторный щелчок по выбранному предмету отменяет выбор. Shift при размещении переносит одну штуку. «Очистить» возвращает материалы, «Сначала» сбрасывает демосцену.

### Подключение
Скопируйте addons/gridcraft в свой проект. В настройках проекта включите GridCraft на вкладке плагинов и добавьте узел GridCraftBoard. Можно также загрузить скрипт через preload, как в [примере выше](#integrate). Интерфейс из demo подключается отдельно.

- Задайте положительные размеры bag_size и bench_size до добавления предметов. Не меняйте их при заполненной сетке.
- Вызовите configure на пустом узле. Каталог связывает строковый код предмета с размером size и пределом стопки limit. Рецепт содержит словарь ингредиентов needs, код результата out и количество count. Пример есть в demo/workshop.gd.
- add добавляет предметы в рюкзак. По сигналу changed обновляйте интерфейс из копии items(). Ключ обозначает стопку, её поля id, count, bench и pos описывают содержимое и положение. После объединения ключи могут измениться.
- move(key, bench, pos, amount) размещает стопку в свободных клетках. Для верстака передайте true. Координаты левого верхнего угла начинаются с нуля. Без amount переносится вся стопка.
- preview() возвращает первый рецепт с точным совпадением количества каждого ингредиента или пустой словарь. craft() создаёт результат в рюкзаке. clear_bench() возвращает все материалы.

При ошибке операция возвращает false и сохраняет исходное состояние. Сначала заполняются неполные стопки, затем свободные клетки по строкам. Иногда нужно вручную переложить предметы. Поворот и сохранение на диск в эту версию не входят.

### Проверка
Из корня проекта выполните `godot --headless -s tests/run.gd`. Код выхода 0 означает успех. Для сообщения об ошибке укажите версию Godot, размеры сеток, последовательность действий и ожидаемый результат.
