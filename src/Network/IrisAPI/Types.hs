{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DeriveGeneric #-}

module Network.IrisAPI.Types
  ( IrisClient(..)
  , ClientConfig(..)
  , IrisError(..)
  , ErrorDetails(..)
  , Update(..)
  , Transaction(..)
  , TransactionDetails(..)
  , TransactionType(..)
  , TradesOrderBookResponse(..)
  , TradesOrderBookTypesResponse(..)
  , TradesDealsResponse(..)
  ) where

import Data.Text (Text)
import Data.Aeson
import GHC.Generics
import Data.Int (Int64)

data IrisClient = IrisClient
  { botId     :: Text
  , irisToken :: Text
  , apiVersion :: Text
  } deriving (Show, Eq)

data ClientConfig = ClientConfig
  { configBotId :: Text
  , configIrisToken :: Text
  , configApiVersion :: Maybe Text
  } deriving (Show, Eq, Generic)

instance FromJSON ClientConfig where
  parseJSON = withObject "ClientConfig" $  -> ClientConfig
    <$> v .: "bot_id"
    <*> v .: "iris_token"
    <*> v .:? "api_version"

data ErrorDetails = ErrorDetails
  { errorDescription :: Text
  , errorCode :: Int
  } deriving (Show, Eq, Generic)

instance FromJSON ErrorDetails where
  parseJSON = withObject "ErrorDetails" $  -> ErrorDetails
    <$> v .: "description"
    <*> v .: "code"

newtype IrisError = IrisError { error :: ErrorDetails }
  deriving (Show, Eq, Generic)

instance FromJSON IrisError

data Update = Update
  { updateId :: Int
  , updateType :: Text
  , updateDate :: Int
  , updateObject :: Value
  } deriving (Show, Eq, Generic)

instance FromJSON Update where
    parseJSON = withObject "Update" $  -> Update
        <$> v .: "id"
        <*> v .: "type"
        <*> v .: "date"
        <*> v .: "object"

data TransactionDetails = TransactionDetails
  { total :: Int
  , amount :: Int
  , donateScore :: Maybe Int
  , fee :: Maybe Float
  } deriving (Show, Eq, Generic)

instance FromJSON TransactionDetails where
    parseJSON = withObject "TransactionDetails" $  -> TransactionDetails
        <$> v .: "total"
        <*> v .: "amount"
        <*> v .:? "donate_score"
        <*> v .:? "fee"

data TransactionType = Send | Receive deriving (Show, Eq, Generic)

instance FromJSON TransactionType where
    parseJSON = withText "TransactionType" $ 	 ->
        case t of
            "send" -> pure Send
            "receive" -> pure Receive
            _ -> fail "Invalid transaction type"

data Transaction = Transaction
  { transactionId :: Int
  , transactionType :: TransactionType
  , transactionDate :: Int
  , transactionAmount :: Int
  , transactionBalance :: Int
  , transactionPeerId :: Int
  , transactionDetails :: TransactionDetails
  , transactionComment :: Text
  , transactionMetadata :: Value
  } deriving (Show, Eq, Generic)

instance FromJSON Transaction where
    parseJSON = withObject "Transaction" $  -> Transaction
        <$> v .: "id"
        <*> v .: "type"
        <*> v .: "date"
        <*> v .: "amount"
        <*> v .: "balance"
        <*> v .: "peer_id"
        <*> v .: "details"
        <*> v .: "comment"
        <*> v .: "metadata"


data TradesOrderBookResponse = TradesOrderBookResponse
  { volume :: Int
  , price  :: Double
  } deriving (Show, Eq, Generic)

instance FromJSON TradesOrderBookResponse

data TradesOrderBookTypesResponse = TradesOrderBookTypesResponse
  { buy  :: [TradesOrderBookResponse]
  , sell :: [TradesOrderBookResponse]
  } deriving (Show, Eq, Generic)

instance FromJSON TradesOrderBookTypesResponse

data TradesDealsResponse = TradesDealsResponse
  { dealId      :: Int64
  , dealGroupId :: Int64
  , dealDate    :: Double
  , dealVolume  :: Int
  , dealType'   :: Text
  } deriving (Show, Eq, Generic)

instance FromJSON TradesDealsResponse where
  parseJSON = withObject "TradesDealsResponse" $  -> TradesDealsResponse
    <$> v .: "id"
    <*> v .: "group_id"
    <*> v .: "date"
    <*> v .: "volume"
    <*> v .: "type"