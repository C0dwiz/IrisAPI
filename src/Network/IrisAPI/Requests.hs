#{-# LANGUAGE OverloadedStrings #-}

module Network.IrisAPI.Requests
  ( balance
  , giveSweets
  , sweetsHistory
  , giveGold
  , goldHistory
  , pocketEnable
  , pocketDisable
  , pocketDenyAll
  , pocketAllowAll
  , pocketDenyUser
  , pocketAllowUser
  , getUpdates
  , lastVersion
  , getOrderBook
  , getDeals
  ) where

import Network.IrisAPI.Client (callIrisApi, callTradeApi)
import Network.IrisAPI.Types
import Data.Text (Text, pack)
import Data.Aeson (Value(..), FromJSON, eitherDecode, fromJSON, Result(..))
import qualified Data.ByteString.Lazy as LBS
import Data.Text.Encoding (encodeUtf8)
import Data.Either (isLeft)
import qualified Data.HashMap.Strict as HM
import Data.Maybe (maybeToList)


parseFromValue :: FromJSON a => Value -> Either String a
parseFromValue val = case fromJSON val of
    Success a -> Right a
    Error err -> Left ("Failed to parse: " ++ err)

balance :: IrisClient -> IO (Either String Value)
balance client = callIrisApi client "pocket/balance" []


sweetsHistory :: IrisClient -> IO (Either String [Transaction])
sweetsHistory client = do
    result <- callIrisApi client "pocket/sweets/history" []
    case result of
        Left err -> return $ Left err
        Right val -> return $ parseFromValue val

goldHistory :: IrisClient -> IO (Either String [Transaction])
goldHistory client = do
    result <- callIrisApi client "pocket/gold/history" []
    case result of
        Left err -> return $ Left err
        Right val -> return $ parseFromValue val

getUpdates :: IrisClient -> IO (Either String [Update])
getUpdates client = do
    result <- callIrisApi client "getUpdates" []
    case result of
        Left err -> return $ Left err
        Right val -> return $ parseFromValue val

lastVersion :: IrisClient -> IO (Either String Value)
lastVersion client = callIrisApi client "last-version" []


callCommand :: IrisClient -> Text -> [(Text, Text)] -> IO (Either String ())
callCommand client method params = do
  resp <- callIrisApi client method params
  case resp of
    Left err -> return $ Left err
    Right (Object v) ->
      case HM.lookup "result" v of
        Just (Bool True) -> return $ Right ()
        _ -> return $ Left $ "Unexpected response: " ++ show v
    Right other -> return $ Left $ "Unexpected response, not an object: " ++ show other


giveSweets :: IrisClient -> [(Text, Text)] -> IO (Either String ())
giveSweets client params = callCommand client "pocket/sweets/give" params


giveGold :: IrisClient -> [(Text, Text)] -> IO (Either String ())
giveGold client params = callCommand client "pocket/gold/give" params


pocketEnable :: IrisClient -> IO (Either String ())
pocketEnable client = callCommand client "pocket/enable" []


pocketDisable :: IrisClient -> IO (Either String ())
pocketDisable client = callCommand client "pocket/disable" []


pocketDenyAll :: IrisClient -> IO (Either String ())
pocketDenyAll client = callCommand client "pocket/deny_all" []


pocketAllowAll :: IrisClient -> IO (Either String ())
pocketAllowAll client = callCommand client "pocket/allow_all" []


pocketDenyUser :: IrisClient -> Text -> IO (Either String ())
pocketDenyUser client userId =
  if T.null userId
    then return $ Left "User ID cannot be empty"
    else callCommand client "pocket/deny_user" [("user_id", userId)]


pocketAllowUser :: IrisClient -> Text -> IO (Either String ())
pocketAllowUser client userId =
  if T.null userId
    then return $ Left "User ID cannot be empty"
    else callCommand client "pocket/allow_user" [("user_id", userId)]

-- Trade methods

getOrderBook :: IO (Either String TradesOrderBookTypesResponse)
getOrderBook = do
    result <- callTradeApi "/k/trade/order_book" []
    case result of
        Left err -> return $ Left err
        Right val -> return $ parseFromValue val

getDeals :: Maybe Int -> IO (Either String [TradesDealsResponse])
getDeals maybeId = do
    let params = maybeToList $ ("id", pack $ show dealId) <$> maybeId
    result <- callTradeApi "/trade/deals" params
    case result of
        Left err -> return $ Left err
        Right val -> return $ parseFromValue val