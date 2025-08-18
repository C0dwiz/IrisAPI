{-# LANGUAGE OverloadedStrings #-}

module Network.IrisAPI.Types
  ( IrisClient(..)
  , ClientConfig(..)
  ) where

import Data.Text (Text)


data IrisClient = IrisClient
  { botId     :: Text
  , irisToken :: Text
  } deriving (Show, Eq)


data ClientConfig = ClientConfig
  { configBotId :: Text
  , configIrisToken :: Text
  } deriving (Show, Eq)