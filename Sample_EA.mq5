//+------------------------------------------------------------------+
//|                                              Sample_EA.mq5        |
//|                                              MQL5 Development     |
//|                                              https://mql5.com     |
//+------------------------------------------------------------------+
#property copyright   "MQL5 Developer"
#property link        "https://mql5.com"
#property version     "1.00"
#property strict

//+------------------------------------------------------------------+
//| Include files                                                     |
//+------------------------------------------------------------------+
#include <Trade\Trade.mqh>
#include <Trade\SymbolInfo.mqh>
#include <Trade\AccountInfo.mqh>

//+------------------------------------------------------------------+
//| Input parameters                                                  |
//+------------------------------------------------------------------+
//--- Risk Management
input double   LotSize = 0.1;           // Lot Size
input double   RiskPercent = 2.0;        // Risk per trade (%)
input int       MaxPositions = 1;         // Maximum open positions

//--- Moving Average Settings
input int       MA_Period = 50;          // MA Period
input int       MA_Shift = 0;            // MA Shift
input ENUM_MA_METHOD MA_Method = MODE_EMA;
input ENUM_APPLIED_PRICE AppliedPrice = PRICE_CLOSE;

//--- Stop Loss and Take Profit
input int       StopLoss = 50;           // Stop Loss (points)
input int       TakeProfit = 100;        // Take Profit (points)
input bool      UseTrailingStop = true;  // Use Trailing Stop
input int       TrailingStop = 30;       // Trailing Stop (points)

//--- Time Filters
input bool      UseTimeFilter = false;   // Use Time Filter
input int       StartHour = 9;           // Trading Start Hour
input int       StartMinute = 0;
input int       EndHour = 17;             // Trading End Hour
input int       EndMinute = 0;

//--- Other Settings
input int       MagicNumber = 12345;     // EA Magic Number
input string    Comment = "Sample EA";   // Trade Comment

//+------------------------------------------------------------------+
//| Global variables                                                  |
//+------------------------------------------------------------------+
CTrade          trade;
CSymbolInfo     symbolInfo;
CAccountInfo    accountInfo;
int             handleMA = INVALID_HANDLE;
datetime        lastTradeTime = 0;

//+------------------------------------------------------------------+
//| Expert initialization function                                    |
//+------------------------------------------------------------------+
int OnInit()
  {
   //--- Set EA magic number
   trade.SetExpertMagicNumber(MagicNumber);
   
   //--- Set default deviation
   trade.SetDeviationInPoints(10);
   
   //--- Create MA indicator handle
   handleMA = iMA(_Symbol, PERIOD_CURRENT, MA_Period, MA_Shift, MA_Method, AppliedPrice);
   if(handleMA == INVALID_HANDLE)
     {
      Print("Failed to create MA handle!");
      return(INIT_FAILED);
     }
   
   //--- Allow trade
   trade.SetTypeFilling(ORDER_FILLING_FOK);
   
   Print("EA initialized successfully");
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Expert deinitialization function                                  |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   //--- Release indicator handle
   if(handleMA != INVALID_HANDLE)
      IndicatorRelease(handleMA);
   
   Print("EA deinitialized, reason: ", reason);
  }
//+------------------------------------------------------------------+
//| Expert tick function                                              |
//+------------------------------------------------------------------+
void OnTick()
  {
   //--- Check for new bar
   static datetime lastBarTime = 0;
   datetime currentBarTime = iTime(_Symbol, PERIOD_CURRENT, 0);
   
   if(currentBarTime == lastBarTime)
      return;
   
   lastBarTime = currentBarTime;
   
   //--- Check trading conditions
   if(!CanTrade())
      return;
   
   //--- Check for signals
   CheckForSignals();
   
   //--- Manage existing positions
   ManagePositions();
  }
//+------------------------------------------------------------------+
//| Check for trading signals                                         |
//+------------------------------------------------------------------+
void CheckForSignals()
  {
   double maCurrent = 0;
   double maPrevious = 0;
   double closeCurrent = 0;
   double closePrevious = 0;
   
   //--- Get MA values
   double maBuffer[];
   ArraySetAsSeries(maBuffer, true);
   
   if(CopyBuffer(handleMA, 0, 0, 2, maBuffer) < 2)
      return;
   
   maCurrent = maBuffer[0];
   maPrevious = maBuffer[1];
   
   //--- Get close prices
   closeCurrent = iClose(_Symbol, PERIOD_CURRENT, 0);
   closePrevious = iClose(_Symbol, PERIOD_CURRENT, 1);
   
   //--- Count open positions
   int positionsCount = CountPositions();
   
   //--- Buy signal: price crosses above MA
   if(closePrevious < maPrevious && closeCurrent > maCurrent && positionsCount < MaxPositions)
     {
      OpenBuy();
     }
   //--- Sell signal: price crosses below MA
   else if(closePrevious > maPrevious && closeCurrent < maCurrent && positionsCount < MaxPositions)
     {
      OpenSell();
     }
  }
//+------------------------------------------------------------------+
//| Open Buy position                                                |
//+------------------------------------------------------------------+
void OpenBuy()
  {
   double price = SymbolInfoNormalize(SymbolInfoBid());
   double sl = price - StopLoss * _Point;
   double tp = price + TakeProfit * _Point;
   
   double volume = CalculateLotSize(RiskPercent);
   
   if(trade.Buy(volume, _Symbol, price, sl, tp, Comment))
     {
      Print("Buy order placed successfully");
     }
   else
     {
      Print("Failed to place Buy order. Error: ", GetLastError());
     }
  }
//+------------------------------------------------------------------+
//| Open Sell position                                               |
//+------------------------------------------------------------------+
void OpenSell()
  {
   double price = SymbolInfoNormalize(SymbolInfoAsk());
   double sl = price + StopLoss * _Point;
   double tp = price - TakeProfit * _Point;
   
   double volume = CalculateLotSize(RiskPercent);
   
   if(trade.Sell(volume, _Symbol, price, sl, tp, Comment))
     {
      Print("Sell order placed successfully");
     }
   else
     {
      Print("Failed to place Sell order. Error: ", GetLastError());
     }
  }
//+------------------------------------------------------------------+
//| Calculate lot size based on risk                                  |
//+------------------------------------------------------------------+
double CalculateLotSize(double risk)
  {
   if(LotSize > 0)
      return(LotSize);
   
   double balance = accountInfo.TradeBalance();
   double riskAmount = balance * risk / 100.0;
   double tickValue = _Point * SymbolInfoTradeContractSize() * SymbolInfoTickValue();
   
   if(tickValue > 0)
      return(riskAmount / (StopLoss * tickValue));
   
   return(0.1);
  }
//+------------------------------------------------------------------+
//| Count open positions for this EA                                 |
//+------------------------------------------------------------------+
int CountPositions()
  {
   int count = 0;
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      if(PositionGetSymbol(i) == _Symbol && PositionGetInteger(POSITION_MAGIC) == MagicNumber)
         count++;
     }
   return(count);
  }
//+------------------------------------------------------------------+
//| Check if trading is allowed                                       |
//+------------------------------------------------------------------+
bool CanTrade()
  {
   //--- Check if EA can trade
   if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED))
      return(false);
   
   //--- Check if trading is allowed for account
   if(!AccountInfoInteger(ACCOUNT_TRADE_ALLOWED))
      return(false);
   
   //--- Check time filter
   if(UseTimeFilter)
     {
      MqlTradeCalcParams calcParams;
      MqlTradeRequest request;
      datetime currentTime = TimeCurrent();
      MqlDateTime dtStruct;
      TimeToStruct(currentTime, dtStruct);
      
      int currentMinutes = dtStruct.hour * 60 + dtStruct.min;
      int startMinutes = StartHour * 60 + StartMinute;
      int endMinutes = EndHour * 60 + EndMinute;
      
      if(currentMinutes < startMinutes || currentMinutes > endMinutes)
         return(false);
     }
   
   return(true);
  }
//+------------------------------------------------------------------+
//| Manage existing positions (trailing stop)                        |
//+------------------------------------------------------------------+
void ManagePositions()
  {
   if(!UseTrailingStop)
      return;
   
   for(int i = PositionsTotal() - 1; i >= 0; i--)
     {
      if(PositionGetSymbol(i) == _Symbol && PositionGetInteger(POSITION_MAGIC) == MagicNumber)
        {
         double openPrice = PositionGetDouble(POSITION_OPEN_PRICE);
         double currentPrice = PositionGetDouble(POSITION_PRICE_CURRENT);
         double sl = PositionGetDouble(POSITION_SL);
         
         if(PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY)
           {
            double newSL = currentPrice - TrailingStop * _Point;
            if(newSL > sl && sl > 0)
               trade.PositionModify(PositionGetTicket(i), newSL, 0);
           }
         else if(PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_SELL)
           {
            double newSL = currentPrice + TrailingStop * _Point;
            if(newSL < sl || sl == 0)
               trade.PositionModify(PositionGetTicket(i), newSL, 0);
           }
        }
     }
  }
//+------------------------------------------------------------------+