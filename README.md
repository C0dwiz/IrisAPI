# IrisAPI-Haskell

Библиотека на Haskell для взаимодействия с Iris API.

## Описание

Эта библиотека предоставляет набор функций для взаимодействия с Iris API, включая:

*   Получение баланса
*   Получение истории сладостей
*   Получение истории золота
*   Выполнение команд (например, выдача сладостей/золота, включение/выключение кармана)
*   Управление доступом пользователей к карману

## Зависимости

*   base
*   aeson
*   text
*   bytestring
*   http-client
*   http-client-tls
*   http-conduit
*   network

## Установка

1.  Установите GHC и Cabal.
2.  Клонируйте репозиторий:

    ```bash
    git clone https://github.com/C0dwiz/IrisApi
    ```
3.  Перейдите в директорию проекта:

    ```bash
    cd IrisAPI
    ```
4.  Обновите зависимости:

    ```bash
    cabal update
    ```
5.  Установите зависимости:

    ```bash
    cabal install --only-dependencies
    ```
6.  Соберите проект:

    ```bash
    cabal build
    ```

## Использование

1.  Импортируйте необходимые модули:

    ```haskell
    import Network.IrisAPI.Types
    import Network.IrisAPI.Requests
    ```
2.  Создайте экземпляр `IrisClient`:

    ```haskell
    import Data.Text (pack)

    let client = IrisClient
          { botId = pack "your_bot_id"
          , irisToken = pack "your_iris_token"
          }
    ```
3.  Вызовите нужные функции:

    ```haskell
    balanceResult <- balance client
    case balanceResult of
      Left err -> putStrLn $ "Ошибка: " ++ err
      Right v  -> putStrLn $ "Баланс: " ++ show v
    ```

## Примеры

```haskell
import Network.IrisAPI.Types
import Network.IrisAPI.Requests
import Data.Text (pack)

main :: IO ()
main = do
    let client = IrisClient
          { botId = pack "your_bot_id"
          , irisToken = pack "your_iris_token"
          }

    balanceResult <- balance client
    case balanceResult of
      Left err -> putStrLn $ "Ошибка: " ++ err
      Right v  -> putStrLn $ "Баланс: " ++ show v

    sweetsHistoryResult <- sweetsHistory client
    case sweetsHistoryResult of
      Left err -> putStrLn $ "Ошибка: " ++ err
      Right v  -> putStrLn $ "История сладостей: " ++ show v
```

## Лицензия

[MIT](LICENSE)