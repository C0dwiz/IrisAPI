{-# LANGUAGE OverloadedStrings #-}

module Network.IrisAPI.Internal.HTTP
  ( callApi
  ) where

import Data.Text (Text)
import Data.Text.Encoding (encodeUtf8)
import qualified Data.Text as T
import Data.Aeson (Value, eitherDecode)
import qualified Data.ByteString.Lazy as LBS
import Network.HTTP.Simple (setRequestQueryString, addRequestHeader, setRequestResponseTimeout, Response, defaultRequest, parseRequest, httpLbs)
import Network.HTTP.Client.TLS (tlsManagerSettings)
import Network.HTTP.Client (newManager, Manager, responseTimeoutNone, responseBody, Request, HttpException)
import Data.Either (either)
import Data.Function ((&))
import Control.Exception (try, SomeException)
import Network.IrisAPI.Types (IrisError(..), ErrorDetails(..))

callApi :: Text -> [(Text, Text)] -> IO (Either String Value)
callApi url params = do
  managerResult <- try $ newManager tlsManagerSettings :: IO (Either SomeException Manager)
  case managerResult of
    Left ex -> return $ Left $ "Failed to create TLS manager: " ++ show ex
    Right manager -> do
      initialRequest <- parseRequest (T.unpack url)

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
          case eitherDecode body :: Either String IrisError of
            Right irisError -> return $ Left $ "Iris API Error: " ++ show (errorDescription $ error irisError) ++ " (Code: " ++ show (errorCode $ error irisError) ++ ")"
            Left _ ->
              return $ eitherDecode body
                & either
                  (\err -> Left $ "JSON parse error: " ++ err ++ " ; body: " ++ show body)
                  Right
