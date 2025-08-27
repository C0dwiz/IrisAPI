{-# LANGUAGE OverloadedStrings #-}

module Network.IrisAPI.Client
  ( callIrisApi
  , callTradeApi
  ) where

import Network.IrisAPI.Types
import Data.Text (Text)
import qualified Data.Text as T
import Data.Aeson (Value)
import Network.IrisAPI.Internal.HTTP (callApi)

callIrisApi :: IrisClient -> Text -> [(Text, Text)] -> IO (Either String Value)
callIrisApi client method params = do
  let authPart = botId client <> "_" <> irisToken client
      versionPart = if T.null (apiVersion client) then "" else "/v" <> apiVersion client
      path = T.concat ["/api/", authPart, versionPart, "/", method]
      url  = "https://iris-tg.ru" <> path
  callApi url params

callTradeApi :: Text -> [(Text, Text)] -> IO (Either String Value)
callTradeApi method params = do
    let url = "https://iris-tg.ru" <> method
    callApi url params