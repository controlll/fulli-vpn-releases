# Fulli VPN Releases

## Установка на Gentoo Linux

Графический клиент Fulli VPN доступен в Portage как `net-vpn/fulli-vpn-bin`. Для Intel и AMD (amd64) нужна glibc 2.39 или новее, для 64-битного ARM (arm64) — glibc 2.36 или новее. Для подключения нужны рабочий стол с агентом polkit и поддержка TUN в ядре (`CONFIG_TUN`).

Выполните от root, чтобы один раз подключить репозиторий Fulli.

```sh
emerge --ask app-eselect/eselect-repository dev-vcs/git
eselect repository add fulli git https://github.com/controlll/fulli-vpn-releases.git
emaint sync -r fulli
```

Для первого выпуска включите тестовую версию только для этого пакета. В `/etc/portage/package.accept_keywords` добавьте строку `net-vpn/fulli-vpn-bin`. Если это каталог, поместите строку в файл `fulli` внутри него.

Если у вас включён фильтр свободных лицензий и вы принимаете лицензию клиента, таким же образом добавьте в `/etc/portage/package.license` строку `net-vpn/fulli-vpn-bin all-rights-reserved`.

Если Portage запросит флаг `gtk3` для значка в трее, добавьте строку `dev-libs/libdbusmenu gtk3` в `/etc/portage/package.use` или в файл внутри этого каталога.

```sh
emerge --ask net-vpn/fulli-vpn-bin
```

Откройте **Fulli VPN** в меню приложений от своего обычного пользователя. При первом подключении подтвердите создание туннеля в системном окне. Последующие подключения из активного локального сеанса используют сохранённое разрешение.

### Обновление

Пакет обновляется вместе с системой после синхронизации репозиториев. Чтобы обновить только Fulli, закройте приложение и выполните от root следующие команды.

```sh
emaint sync -r fulli
emerge --ask --update net-vpn/fulli-vpn-bin
```
