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
import Network.HTTP.Simple (setRequestBodyLBS, setRequestQueryString, addRequestHeader, setRequestResponseTimeout, Response, defaultRequest, parseRequest)
import Network.HTTP.Client.TLS (tlsManagerSettings)
import Network.HTTP.Client (newManager, Manager, responseTimeoutNone, httpLbs, responseBody, Request)
import Data.Either (either)
import Data.Function ((&))


callIrisApi :: IrisClient -> Text -> [(Text, Text)] -> IO (Either String Value)
callIrisApi client method params = do

  manager <- newManager tlsManagerSettings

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


  response <- httpLbs req manager
  let body = responseBody response :: LBS.ByteString


  return $ eitherDecode body
    & either
      (\err -> Left $ "JSON parse error: " ++ err ++ " ; body: " ++ show body)
      Right