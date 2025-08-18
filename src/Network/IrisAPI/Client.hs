{-# LANGUAGE OverloadedStrings #-}

module Network.IrisAPI.Client
  ( callIrisApi
  ) where

import Network.IrisAPI.Types
import Data.Text (Text)
import Data.Text.Encoding (encodeUtf8)
import qualified Data.Text as T
import Data.Aeson (Value, eitherDecode)
import qualified Data.ByteString.Lazy as LBS
import Network.HTTP.Simple (setRequestBodyLBS, setRequestQueryString, addRequestHeader, setRequestResponseTimeout, Response, defaultRequest, parseRequest, httpLbs)
import Network.HTTP.Client.TLS (tlsManagerSettings)
import Network.HTTP.Client (newManager, Manager, responseTimeoutNone, responseBody, Request, HttpException)
import Data.Either (either)
import Data.Function ((&))
import Control.Exception (try, SomeException)


callIrisApi :: IrisClient -> Text -> [(Text, Text)] -> IO (Either String Value)
callIrisApi client method params = do
  managerResult <- try $ newManager tlsManagerSettings :: IO (Either SomeException Manager)
  case managerResult of
    Left ex -> return $ Left $ "Failed to create TLS manager: " ++ show ex
    Right manager -> do
      let authPart = botId client <> "_" <> irisToken client
          path = T.concat ["/api/", authPart, "/", method]
          url  = T.unpack $ "https://iris-tg.ru" <> path

      initialRequest <- parseRequest url

      let request = setRequestResponseTimeout responseTimeoutNone initialRequest
          qs = map (\(k, v) -> (encodeUtf8 k, Just (encodeUtf8 v))) params
          req = setRequestQueryString qs
                $ addRequestHeader "User-Agent" "IrisAPI-Haskell/0.1"
                $ addRequestHeader "Accept" "application/json"
                initialRequest

      responseResult <- try $ httpLbs req manager :: IO (Either SomeException (Response LBS.ByteString))
      case responseResult of
        Left ex -> return $ Left $ "HTTP exception: " ++ show ex
        Right response -> do
          let body = responseBody response

          return $ eitherDecode body
            & either
              (\err -> Left $ "JSON parse error: " ++ err ++ " ; body: " ++ show body)
              Right