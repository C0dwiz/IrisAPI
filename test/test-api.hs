{-# LANGUAGE OverloadedStrings #-}

import Network.IrisAPI.Types
import Network.IrisAPI.Requests
import Data.Text (pack)

main :: IO ()
main = do

    let client = IrisClient 
            { botId = pack "id_bot"
            , irisToken = pack "iris_token" 
            }
    
    putStrLn "Запрашиваю баланс..."
    balanceResult <- balance client
    case balanceResult of
      Left err -> putStrLn $ "Ошибка: " ++ err
      Right v  -> putStrLn $ "Баланс ответ: " ++ show v