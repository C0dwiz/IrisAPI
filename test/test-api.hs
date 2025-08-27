{-# LANGUAGE OverloadedStrings #-}

import Network.IrisAPI.Types
import Network.IrisAPI.Requests
import Data.Text (pack)

main :: IO ()
main = do

    let client = IrisClient
            { botId = pack "id_bot"
            , irisToken = pack "iris_token"
            , apiVersion = pack "0.1"
            }

    putStrLn "Запрашиваю баланс..."
    balanceResult <- balance client
    case balanceResult of
      Left err -> putStrLn $ "Ошибка: " ++ err
      Right v  -> putStrLn $ "Баланс ответ: " ++ show v

    putStrLn "Запрашиваю историю сладостей..."
    sweetsHistoryResult <- sweetsHistory client
    case sweetsHistoryResult of
      Left err -> putStrLn $ "Ошибка: " ++ err
      Right v  -> putStrLn $ "История сладостей ответ: " ++ show v

    putStrLn "Запрашиваю историю золота..."
    goldHistoryResult <- goldHistory client
    case goldHistoryResult of
      Left err -> putStrLn $ "Ошибка: " ++ err
      Right v  -> putStrLn $ "История золота ответ: " ++ show v

    putStrLn "Запрашиваю обновления..."
    updatesResult <- getUpdates client
    case updatesResult of
      Left err -> putStrLn $ "Ошибка: " ++ err
      Right v  -> putStrLn $ "Обновления ответ: " ++ show v

    putStrLn "Запрашиваю последнюю версию API..."
    versionResult <- lastVersion client
    case versionResult of
      Left err -> putStrLn $ "Ошибка: " ++ err
      Right v  -> putStrLn $ "Последняя версия API: " ++ show v

    putStrLn "Выдаю сладости..."
    giveSweetsResult <- giveSweets client [("sweets", "1"), ("user_id", "user_id")]
    case giveSweetsResult of
      Left err -> putStrLn $ "Ошибка: " ++ err
      Right () -> putStrLn "Сладости выданы"

    putStrLn "Выдаю золото..."
    giveGoldResult <- giveGold client [("gold", "1"), ("user_id", "user_id")]
    case giveGoldResult of
      Left err -> putStrLn $ "Ошибка: " ++ err
      Right () -> putStrLn "Золото выдано"

    putStrLn "Включаю карман..."
    pocketEnableResult <- pocketEnable client
    case pocketEnableResult of
      Left err -> putStrLn $ "Ошибка: " ++ err
      Right () -> putStrLn "Карман включен"

    putStrLn "Выключаю карман..."
    pocketDisableResult <- pocketDisable client
    case pocketDisableResult of
      Left err -> putStrLn $ "Ошибка: " ++ err
      Right () -> putStrLn "Карман выключен"

    putStrLn "Запрещаю всем..."
    pocketDenyAllResult <- pocketDenyAll client
    case pocketDenyAllResult of
      Left err -> putStrLn $ "Ошибка: " ++ err
      Right () -> putStrLn "Всем запрещено"

    putStrLn "Разрешаю всем..."
    pocketAllowAllResult <- pocketAllowAll client
    case pocketAllowAllResult of
      Left err -> putStrLn $ "Ошибка: " ++ err
      Right () -> putStrLn "Всем разрешено"

    putStrLn "Запрещаю пользователю..."
    pocketDenyUserResult <- pocketDenyUser client "user_id"
    case pocketDenyUserResult of
      Left err -> putStrLn $ "Ошибка: " ++ err
      Right () -> putStrLn "Пользователю запрещено"

    putStrLn "Разрешаю пользователю..."
    pocketAllowUserResult <- pocketAllowUser client "user_id"
    case pocketAllowUserResult of
      Left err -> putStrLn $ "Ошибка: " ++ err
      Right () -> putStrLn "Пользователю разрешено"

    putStrLn "Запрашиваю стакан ордеров..."
    orderBookResult <- getOrderBook
    case orderBookResult of
      Left err -> putStrLn $ "Ошибка: " ++ err
      Right v  -> putStrLn $ "Стакан ордеров: " ++ show v

    putStrLn "Запрашиваю сделки..."
    dealsResult <- getDeals Nothing
    case dealsResult of
      Left err -> putStrLn $ "Ошибка: " ++ err
      Right v  -> putStrLn $ "Сделки: " ++ show v

    putStrLn "Запрашиваю сделки с ID..."
    dealsResultWithId <- getDeals (Just 343897)
    case dealsResultWithId of
      Left err -> putStrLn $ "Ошибка: " ++ err
      Right v  -> putStrLn $ "Сделки с ID: " ++ show v