# Карта галактики

Файлы в этой папке генерирует [garrythedude/sierra-galaxy-map](https://github.com/garrythedude/sierra-galaxy-map). Руками их не править: следующее обновление затрёт изменения. Правки карты и лора вносятся в том же репозитории: через [редактор](https://garrythedude.github.io/sierra-galaxy-map/?edit), когда он принимает заявки, или обычным ПР.

- `starmap.html`, `starmap.css`, `starmap_core.js`, `starmap_shell.js` — код карты, [GNU AGPL v3](https://github.com/garrythedude/sierra-galaxy-map/blob/main/LICENSE). Версия указана в комментарии в начале `starmap.html`.
- `starmap_data.js` — данные и тексты карты, [CC BY-SA 3.0](https://github.com/garrythedude/sierra-galaxy-map/blob/main/LICENSE-DATA.md).

Какие родные миры в какой системе находятся, записано не здесь, а в `../homeworlds.json`: ключи — id систем из `starmap_data.js`. Систему, на которую он ссылается, нельзя удалить с карты, это проверяет юнит-тест.
