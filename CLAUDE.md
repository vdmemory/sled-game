# Sled Game — правила работы в репозитории

Roblox-игра «на санях» (по мотивам мобильной Sled Surfers). Всё делается кодом: Luau в `src/` →
Rojo → GitHub Actions → Open Cloud. Push в `main` = деплой на staging, тег `v*` = production.
Язык общения, кода-комментариев и документации — русский.

## Команда агентов — кого звать

Запрос владельца сначала разбирается на части, каждая часть уходит профильному агенту
(`.claude/agents/`). Если запрос целиком про одну область — один агент. Если про несколько —
несколько параллельно, затем `code-reviewer`, затем `qa-tester`.

| Про что запрос | Агент | Его файлы |
| --- | --- | --- |
| Трассы, треки, участки, повороты, обрывы, дороги/трафик, миры как ландшафт, лобби как место; препятствия — виды, правила и логика размещения, плотность, сложность по уровням, расстановка бонусов | `track-architect` | `shared/Track/`, `shared/Props/`, `shared/Lobby.luau`, `Config` (раздел ТРАССА, THEMES) |
| Деньги и направление: монетизация (что/почём/когда продавать), доход и прогноз, KPI (retention, сессия, конверсия, ARPDAU, Creator Rewards), приоритеты роадмапа по выручке, привлечение игроков (иконка, реклама, Discovery), риски платформы, «стоит ли» | `producer` | `docs/BUSINESS.md`, цифры Creator Hub Analytics (присылает владелец), `Config.PRODUCTS`/геймпассы через `game-designer` |
| Правила игры, прогрессия, внутриигровая экономика (монеты/гемы), цены апгрейдов и тиры, бонусы и их шансы, задания, подарки, сундуки, баланс, «как должно работать»; вписывает в код Robux-товары по ТЗ продюсера | `game-designer` | `Config.luau` (баланс), `server/Rewards.luau`, `server/DataService.luau`, `server/Runs.luau` (`endRun`), `server/Shop.luau`, `server/RunEvents.luau` (правила), `docs/GAME_DESIGN.md` |
| Средства передвижения детально: геометрия, посадка, точки крепления, обвес по тирам, ракеты/моторы, рогатка/катапульта, новый транспорт | `vehicle-engineer` | `shared/SledModels/`, `scripts/gen_sled_meshes.py`, `Config.SLEDS/TIERS`, `server/Sleds.makeSled` |
| Внешний вид: стиль и цвета моделей, пропсы, UI/UX (окна, HUD, кнопки, иконки), эффекты, свет, пейзаж, анимации, звук | `art-director` | `shared/Props/` (вид), `shared/Lobby.luau` (вид лобби), `shared/UIKit.luau`, `client/HUD`, `client/LobbyMenus`, `client/Effects`, `client/Reveal`, `client/Sounds`, `assets/ui` |
| Идеи: «что дальше», «чего не хватает», «что у конкурентов», новые механики/миры/события, анализ игроков и отзывов, тренды Roblox | `idea-scout` | интернет, Creator Hub Analytics (цифры присылает владелец), `docs/IDEAS.md` |
| Звук: эффекты, музыка, микс, громкость, звук на телефоне, загрузка аудио | `sound-designer` | `client/Sounds`, `assets/audio`, `Config.MUSIC_*` |
| Проверить, протестировать, пройти трассу, найти баги, оценить сложность/скорость/плотность препятствий, «почему не работает», FPS на телефоне | `qa-tester` | играет на staging через компьютер владельца; `docs/TESTING.md` |
| Код-ревью, архитектура, структура модулей, деплой, CI, DataStore/ремоуты/безопасность, производительность, «сделай правильно» | `code-reviewer` | всё `src/`, `scripts/`, `default.project.json`, `docs/ARCHITECTURE.md` |

Примеры разбора:
- «Добавь мир с водопадами» → `track-architect` (участки, пропсы) + `art-director` (вид, свет) →
  `game-designer` (куда в прогрессию, награды) → `code-reviewer` → `qa-tester`.
- «Слишком сложно на 8 уровне» → `qa-tester` (замерить) → `game-designer` (решение) →
  `track-architect` (правка генерации).
- «Кнопка вылезает за рамки» → `art-director`.
- «Сделай новое средство передвижения» → `vehicle-engineer` (чертёж, модель, крепления, обвес по
  тирам) + `game-designer` (место в экономике, цена, бонус) + `art-director` (цвета, иконка) →
  `qa-tester`.
- «Добавь препятствия в каньон» → `track-architect` (карточка препятствия: роль, класс,
  читаемость, размещение, прогрессия) + `art-director` (вид) → `qa-tester` (плотность, попытки).
- «Хочу такую же игру на воде» → `docs/PLAYBOOK.md`, затем агенты по разделам плейбука.
- «Как заработать / что продавать / стоит ли делать X / что дальше по деньгам» → `producer`
  (воронка, цифры, ставка) → `game-designer` (вписать) → `art-director` (окно предложения).

Каждый агент заканчивает отчёт разделом «Идеи» (1–3 улучшения своей области с оценкой
польза/цена/риск) и пишет их в `docs/IDEAS.md`; реализуются только после согласия владельца.

Агенты не спорят с решениями владельца из `docs/GAME_DESIGN.md` → «Решения владельца»; если
решение надо изменить — спрашивают.

## Обязательные правила

- **Инженерный стандарт для всех агентов — `docs/ENGINEERING.md`**: Luau-идиомы, сервер-авторитет,
  производительность, где смотреть документацию (create.roblox.com через Context7, а не по памяти).

- **Документация с каждым изменением:** `docs/CHANGELOG.md` всегда; `docs/GAME_DESIGN.md` при
  смене правил/механик; `docs/ARCHITECTURE.md` при смене устройства (модули, ремоуты, данные);
  `docs/PLAYBOOK.md` если меняется то, что нужно знать при создании похожей игры;
  `docs/IDEAS.md` — статус идеи при принятии/реализации/отклонении; `docs/BUSINESS.md` — при
  изменении цен, товаров, предложений и при получении новых цифр; **каждый деплой на production,
  запуск рекламы или ивент — строка в `analytics/events.csv`**; цифры от владельца → строка в
  `analytics/metrics.csv` + `python3 scripts/metrics_report.py`.
- **Все числа — в `src/shared/Config.luau`**, не в коде модулей. Новый параметр баланса сразу
  добавляется в `Config.TUNABLES` (панель владельца «Настройка»).
- **Проверка перед пушем:** `scripts/check.sh` (luau-lsp с типами Roblox, selene, luau-compile;
  инструменты ставит сам) — без ошибок. Её же запускает `publish.sh` перед публикацией.
- **После пуша дождаться деплоя** (`gh run list`, ~2 мин) и проверить в игре, если изменение
  видно глазами. Старые серверы живут ~30–45 с после деплоя.
- **`.github/workflows` не трогать** из сессии (нет scope `workflow`) — правки только через веб
  GitHub руками владельца. Загрузка ассетов делается внутри `scripts/publish.sh`.
- **Секреты:** `ROBLOX_API_KEY` никогда не читать, не печатать, не просить прислать. Владелец сам
  кладёт ключи в GitHub Secrets.
- **Спринты дорожной карты (`docs/BUSINESS.md` §9) запускаются только по команде владельца** — он
  контролирует расход токенов. Без команды: закончить текущий спринт, задеплоить, проверить,
  отчитаться и остановиться. Понедельничный обзор предлагает, но не начинает следующий спринт.
- **Issues закрываются автоматически**: каждый коммит, выполняющий issue, содержит `Closes #N`
  (частично — `Refs #N`); после слияния в `main` проверить, что issue закрыт (`gh api .../issues/N --jq .state`),
  иначе закрыть вручную с комментарием «сделано в <sha>». В эпиках (`epic`) отмечать выполненные пункты
  `- [x]` и закрывать эпик, когда отмечены все.
- **Issues берутся последовательно по одному**: сделать → слить → задеплоить → отчитаться → ждать
  команды владельца на следующий (контроль токенов). Без команды следующий не начинать.
- **Владелец решает:** покупки за Robux, возрастная верификация, трата игровых монет на тестовом
  аккаунте — только с явного согласия. Управление компьютером — только после его разрешения,
  после работы освобождать контроль и блокировку.
- **Владелец в игре:** `player.UserId == game.CreatorId` — панель DEV, `DevAction`, «ТЕСТ МИРА».

## Карта проекта

| Папка | В игре | Что там |
| --- | --- | --- |
| `src/shared` | `ReplicatedStorage.Shared` | `Config` (баланс, TUNABLES), `UIKit` (стиль UI, иконки), `SledModels/` (сани — меши с фолбэком на Part, ракеты, рогатка, обвес тиров: `init` фасад + `Builder`, `Bodies`, `BodyMeshes`, `Mounts`, `Kit`, `Rockets`, `Slingshot`), `Track/` (генерация трассы; общий для сервера и витрины лобби: `init` — класс, `Profile`, `Sections`, `Dress`, `Items`, `Tunnel`, `Valley`, `Border`), `Props/` (модели ландшафта/препятствий: фасад `init` + `Base`, `Vehicles`, `Obstacles`, `Decor`, `Worlds`, `LobbyDecor`), `Lobby` (архитектура лобби и декор по миру), `StudioTrack` (уровень в Studio для просмотра: командная строка `require(game.ReplicatedStorage.Shared.StudioTrack).build(N)`), `UIDecals` (генерируется) |
| `src/server` | `ServerScriptService.Server` | `Main.server` (порядок запуска), `Remotes`, `Runs` (заезды, `endRun`, Heartbeat), `RunEvents` (Launch/Air/Crash/Smash/Trick), `Pickups` (монеты, бонусы), `Sleds` (`makeSled`, ragdoll), `PlayerState` (профиль → атрибуты, вход), `Shop`, `Purchases` (Robux), `DevTools` (DevAction), `Environment` (свет), `AntiCheat`, `DataService` (DataStore), `Rewards` (задания, подарки, сундук), `Tuning` (настройки на лету), `UIImages.server` (декали → картинки) |
| `src/client` | `StarterPlayerScripts.Client` | `SledController` (посадка, кадр физики) + `Sled/` (`State`, `Input`, `Launch`, `Tricks`, `Contacts`), `HUD`, `LobbyMenus`, `DevPanel` (владелец), `Effects`, `Sounds`, `Traffic`, `Reveal`, `LobbyScene` (витрина и декор лобби под свой мир), `ConfigSync` |
| `assets/ui` | Decal-ы в Roblox | 50 иконок Fluent Emoji 3D (MIT), `decals.json` |
| `scripts` | CI | `check.sh` (статическая проверка: luau-lsp + selene + luau-compile; вызывается из `publish.sh`), `publish.sh` (проверка, загрузка иконок, публикация), `upload_ui_assets.py`, `fetch_metrics.py` (Open Cloud Analytics → CSV), `metrics_report.py`, `weekly-metrics.yml.example` |
| `docs` | — | `GAME_DESIGN`, `ARCHITECTURE`, `PLAYBOOK` (как сделать похожую игру), `TEAM` (роли агентов), `TESTING`, `IDEAS` (бэклог идей), `BUSINESS` (монетизация, KPI, гипотезы), `METRICS` (цифры во времени, события в игре), `WEEKLY` (понедельничный авто-обзор), `ENGINEERING` (стандарт кода и доки), `ART_REFERENCES` (референсы владельца и единый стиль), `CHANGELOG` |
| `analytics` | — | `metrics.csv` (снимки метрик по датам), `events.csv` (релизы/реклама/ивенты), `REPORT.md` (генерируется `scripts/metrics_report.py`), `raw/` (экспорты Creator Hub) |

Подробности: `docs/ARCHITECTURE.md`. Как собрать такую же игру на воде или суше: `docs/PLAYBOOK.md`.
