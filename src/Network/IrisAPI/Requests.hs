{-# LANGUAGE OverloadedStrings #-}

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
  ) where

import Network.IrisAPI.Client (callIrisApi)
import Network.IrisAPI.Types
import Data.Text (Text, pack, unpack)
import Data.Aeson (Value(..), eitherDecode)
import qualified Data.ByteString.Lazy as LBS
import Data.Text.Encoding (encodeUtf8)
import Data.Either (isLeft)


balance :: IrisClient -> IO (Either String Value)
balance client = callIrisApi client "pocket/balance" []


sweetsHistory :: IrisClient -> IO (Either String Value)
sweetsHistory client = callIrisApi client "pocket/sweets/history" []


goldHistory :: IrisClient -> IO (Either String Value)
goldHistory client = callIrisApi client "pocket/gold/history" []


callCommand :: IrisClient -> Text -> [(Text, Text)] -> IO (Either String ())
callCommand client method params = do
  resp <- callIrisApi client method params
  case resp of
    Left err -> return $ Left err
    Right v ->
      case v of
        _ -> do
          let body = encodeUtf8 $ pack $ show v
          case eitherDecode (LBS.fromStrict body) of
            Left err -> return $ Left $ "JSON parse error: " ++ err ++ " ; body: " ++ show v
            Right (String "ok") -> return $ Right ()
            Right _ -> return $ Left $ "Unexpected response: " ++ show v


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