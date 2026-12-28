#### Список PRов:

- https://github.com/SierraBay/SierraBay12/pull/4734
- https://github.com/SierraBay/SierraBay12/pull/#####

## Карта галактики на вкладке Background

ID мода: STARMAP_BACKGROUND

### Описание мода

Добавляет в настройки персонажа интерактивную карту галактики: на ней читают лор и выбирают родной мир. Вместе с миром подбираются подходящие культура и фракция. Те же настройки меняются и списками на вкладке Background, без карты. 

Карту показывает окно настроек персонажа на TGUI (`StarMapModal.tsx`): это отдельная страница в изолированном `<iframe>`, с окном она обменивается сообщениями. Файлы карты отправляются игроку, когда он её открывает. Правила обмена — в разделе «Game package» [README карты](https://github.com/garrythedude/sierra-galaxy-map#game-package).

- `map/` — сама карта. Её файлы генерирует [sierra-galaxy-map](https://github.com/garrythedude/sierra-galaxy-map), руками их не править, подробнее в [map/README.md](map/README.md).
- `homeworlds.json` — какие родные миры в какой системе находятся. Ключи — id систем карты, значения — названия родных миров из кода игры. Мир, которого здесь нет, выбирается только списком.
- `code/unit_tests.dm` — проверяет, что системы и миры из `homeworlds.json` существуют, что странице карты отправляются все её файлы и что карта открывает только адреса вики.

### Изменения *кор кода*

- `.github/workflow-config/preflight-filters.yml`: папка мода добавлена в фильтр `dm`, чтобы тесты запускались и тогда, когда меняются только данные карты.
- `code/modules/client/preference_setup/tgui_character_setup.dm`, `tgui_character_setup_data.dm`, `tgui_character_setup_actions.dm`: данные для карты (`tgui_build_starmap_data`), действия `open_starmap`, `set_homeworld`, `open_wiki`
- `tgui/packages/tgui/interfaces/CharacterSetup`: `modals/StarMapModal.tsx`, `types.ts`; стили — `tgui/packages/tgui/styles/interfaces/CharacterSetup.scss`

### Оверрайды

- `code/starmap.dm`: `/datum/preferences/open_setup_window`, `/datum/preferences/open_load_dialog`, `/datum/category_item/player_setup_item/background/culture/content`, `New` нескольких `/singleton/cultural_info/location`, `var/faction` у `/singleton/cultural_info/culture/human`

### Дефайны

Отсутствуют

### Используемые файлы, не содержащиеся в модпаке

- `mods/faction_background_grouping`: `var/faction` у родных миров и культур
- `code/modules/asset_cache`: `/datum/asset/simple`
- `code/modules/client/preference_setup/tgui_character_setup*.dm`: окно настроек персонажа

### Авторы:

Lexanx, illerk (первая карта), garrythedude
