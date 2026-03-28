# ppap

Лендинг услуг системного администратора (статический сайт).

## Локальный запуск

```bash
python -m http.server 8080
```

Откройте: `http://localhost:8080`.

## Автоматический деплой на ваш Windows-ПК после `git push`

Ниже самый простой и рабочий вариант: **git push -> post-receive hook -> файлы сразу обновляются в папке сайта**.

### 1) Что будет в итоге

- Вы пушите изменения в репозиторий на Windows-ПК.
- Git-хук автоматически выкатывает свежую версию в `C:\Sites\ppap`.
- Веб-сервер (например Caddy/Nginx/IIS) раздаёт сайт из этой папки.

---

### 2) Подготовьте папки на Windows

Откройте PowerShell **от администратора** и выполните:

```powershell
mkdir C:\git
mkdir C:\Sites\ppap
cd C:\git
git init --bare ppap.git
```

---

### 3) Настройте авто-выкатку (post-receive hook)

Скопируйте файл `deploy/windows/post-receive.sample` в:

`C:\git\ppap.git\hooks\post-receive`

(без расширения, права на выполнение даёт Git Bash).

Хук будет делать checkout в `C:/Sites/ppap` после каждого push в `main`.

---

### 4) Добавьте remote на вашей рабочей машине

Если пушите по SSH прямо на Windows-ПК:

```bash
git remote add win ssh://<user>@<WINDOWS_IP>/C:/git/ppap.git
git push win main
```

После push сайт уже обновится в `C:\Sites\ppap`.

---

### 5) Поднимите веб-сервер (рекомендуется Caddy)

Установите Caddy и создайте `C:\Caddy\Caddyfile`:

```caddy
:80 {
    root * C:/Sites/ppap
    file_server
}
```

Запуск:

```powershell
caddy run --config C:\Caddy\Caddyfile
```

Теперь сайт доступен по `http://<WINDOWS_IP>`.

---

## HTTPS и домен (по желанию)

Если нужен доступ из интернета и HTTPS:

1. Настройте домен на ваш внешний IP.
2. Пробросьте порты 80/443 на роутере.
3. В Caddyfile укажите домен вместо `:80`, Caddy сам выпустит сертификат.

---

## Альтернатива: GitHub + автодеплой на Windows

Если хотите хранить код на GitHub, можно использовать self-hosted GitHub Runner на вашем ПК:

- push в `main` на GitHub;
- GitHub Actions запускает deploy-скрипт на Windows;
- файлы копируются в `C:\Sites\ppap` автоматически.

Скрипт-заготовка: `deploy/windows/deploy-site.ps1`.

## Почему у вас в удалённом репозитории «пусто»

Скорее всего, изменения есть только локально и ещё не отправлены в удалённый Git-сервер.

Проверьте по шагам:

```bash
git branch --show-current
git log --oneline -n 5
git remote -v
```

Если `git remote -v` ничего не показывает — удалённый репозиторий не подключён.
Подключите и отправьте текущую ветку:

```bash
git remote add origin <URL_ВАШЕГО_РЕПО>
git push -u origin main
```

Если вы работаете в ветке `work` (как в этом контейнере), отправляйте так:

```bash
git push -u origin work
```

Или сделайте push в `main`:

```bash
git push -u origin work:main
```

После этого обновите страницу репозитория в браузере.

## Быстрая публикация в GitHub (чтобы в репозитории не было пусто)

На скриншоте видно, что в GitHub в ветке `main` только `Initial commit`.
Это значит, что ваши новые коммиты пока не ушли в `main` удалённого репозитория.

Самый быстрый вариант:

```bash
scripts/publish-to-github.sh https://github.com/<user>/<repo>.git
```

Скрипт:
- подключает/обновляет `origin`;
- пушит текущую ветку в удалённую `main`;
- пушит теги (включая `v1.0.0`).

Ручной вариант без скрипта:

```bash
git remote add origin https://github.com/<user>/<repo>.git   # или set-url, если origin уже есть
git push -u origin work:main
git push origin --tags
```

## Куда сохраняются файлы

В этом окружении файлы сохраняются локально в папке репозитория:

- путь проекта: `/workspace/ppap`
- `.git` и вся история коммитов: `/workspace/ppap/.git`

То есть изменения **сначала попадают только сюда локально**.
В GitHub они появляются только после явного `git push` в ваш удалённый репозиторий.

## Где писать команды `git push`

Команды нужно выполнять **в терминале, в папке проекта**.

### Вариант 1: на вашем Windows-ПК
1. Откройте PowerShell или Git Bash.
2. Перейдите в папку репозитория:
   ```bash
   cd C:/путь/к/вашему/ppap
   ```
3. Выполните push:
   ```bash
   git push -u origin work:main
   git push origin --tags
   ```

### Вариант 2: в VS Code
- Откройте проект `ppap`.
- Откройте встроенный терминал: **Terminal -> New Terminal**.
- Выполните те же команды `git push`.

Проверка перед отправкой:

```bash
git status
git remote -v
git branch --show-current
```
