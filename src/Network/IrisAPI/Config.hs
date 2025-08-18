{-# LANGUAGE OverloadedStrings #-}

module Network.IrisAPI.Config
  ( loadConfigFromFile
  ) where

import Data.Text (Text)
import qualified Data.Text as T
import Data.Aeson (eitherDecode)
import qualified Data.ByteString.Lazy as LBS
import Data.Yaml (decodeEither)
import System.Directory (doesFileExist)
import System.IO.Error (catchIOError, isDoesNotExistError)
import Data.Char (ord, toEnum)
import Network.IrisAPI.Types (ClientConfig(..))
import System.Environment (lookupEnv)
import Data.Maybe (fromMaybe)


loadConfigFromFile :: FilePath -> IO (Either String ClientConfig)
loadConfigFromFile filePath = do
  fileExists <- doesFileExist filePath
  if not fileExists
    then return $ Left $ "File not found: " ++ filePath
    else do
      result <- catchIOError (readFile filePath) $ \e ->
        if isDoesNotExistError e
          then return $ Left $ "File not found: " ++ filePath
          else return $ Left $ "Error reading file: " ++ show e
      case result of
        Left err -> return $ Left err
        Right content -> case fileExtension filePath of
          ".json" -> decodeJson content
          ".yaml" -> decodeYaml content
          ".yml" -> decodeYaml content
          ".env" -> decodeEnv content
          _ -> return $ Left "Unsupported file format"


decodeJson :: String -> IO (Either String ClientConfig)
decodeJson content = case eitherDecode (LBS.pack $ map toEnum $ map ord content) of
  Left err -> return $ Left $ "JSON parse error: " ++ err
  Right config -> return $ Right config


decodeYaml :: String -> IO (Either String ClientConfig)
decodeYaml content = return $ case decodeEither (LBS.fromStrict $ encodeUtf8 $ T.pack content) of
  Left err -> Left $ "YAML parse error: " ++ show err
  Right config -> Right config


decodeEnv :: String -> IO (Either String ClientConfig)
decodeEnv content = do
  let envVars = map (break (== '=')) $ lines content
      botId = lookup "BOT_ID" envVars
      irisToken = lookup "IRIS_TOKEN" envVars
  case (botId, irisToken) of
    (Just b, Just t) -> return $ Right $ ClientConfig (T.pack b) (T.pack t)
    _ -> do
      botIdEnv <- lookupEnv "BOT_ID"
      irisTokenEnv <- lookupEnv "IRIS_TOKEN"
      case (botIdEnv, irisTokenEnv) of
        (Just b, Just t) -> return $ Right $ ClientConfig (T.pack b) (T.pack t)
        _ -> return $ Left "Missing BOT_ID or IRIS_TOKEN in .env file"


fileExtension :: FilePath -> String
fileExtension filePath = reverse $ takeWhile (/= '.') $ reverse filePath