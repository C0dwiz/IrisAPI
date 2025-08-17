{-# LANGUAGE OverloadedStrings #-}

module Network.IrisAPI.Types
  ( IrisClient(..)
  ) where

import Data.Text (Text)

data IrisClient = IrisClient
  { botId     :: Text
  , irisToken :: Text
  } deriving (Show, Eq)