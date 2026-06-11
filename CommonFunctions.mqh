//+------------------------------------------------------------------+
//|                                              CommonFunctions.mqh  |
//|                                              MQL5 Development     |
//|                                              https://mql5.com     |
//+------------------------------------------------------------------+
#property copyright   "MQL5 Developer"
#property strict

//+------------------------------------------------------------------+
//| Constants                                                         |
//+------------------------------------------------------------------+
#define VERSION "1.0.0"
#define AUTHOR  "MQL5 Developer"

//--- Trading hours
#define TRADING_START_HOUR 9
#define TRADING_END_HOUR   17

//--- Risk management
#define MAX_LOT_SIZE       1.0
#define MIN_LOT_SIZE       0.01

//+------------------------------------------------------------------+
//| Helper Functions                                                  |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Normalize price to symbol digits                                  |
//+------------------------------------------------------------------+
double NormalizePrice(double price)
  {
   return NormalizeDouble(price, _Digits);
  }

//+------------------------------------------------------------------+
//| Normalize lot size                                               |
//+------------------------------------------------------------------+
double NormalizeLot(double lot)
  {
   double step = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   double minLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maxLot = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
   
   lot = MathMax(lot, minLot);
   lot = MathMin(lot, maxLot);
   lot = MathRound(lot / step) * step;
   
   return NormalizeDouble(lot, 2);
  }

//+------------------------------------------------------------------+
//| Get pip value in currency                                        |
//+------------------------------------------------------------------+
double GetPipValue()
  {
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double tickSize = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   
   if(tickSize > 0)
      return tickValue / tickSize;
   
   return 1.0;
  }

//+------------------------------------------------------------------+
//| Convert points to price                                          |
//+------------------------------------------------------------------+
double PointsToPrice(int points)
  {
   return points * _Point;
  }

//+------------------------------------------------------------------+
//| Check if trading is allowed                                      |
//+------------------------------------------------------------------+
bool IsTradingAllowed()
  {
   return TerminalInfoInteger(TERMINAL_TRADE_ALLOWED) &&
          AccountInfoInteger(ACCOUNT_TRADE_ALLOWED);
  }

//+------------------------------------------------------------------+
//| Get spread in points                                             |
//+------------------------------------------------------------------+
int GetSpread()
  {
   return (int)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
  }

//+------------------------------------------------------------------+
//| Get account balance                                              |
//+------------------------------------------------------------------+
double GetAccountBalance()
  {
   return AccountInfoDouble(ACCOUNT_BALANCE);
  }

//+------------------------------------------------------------------+
//| Get account equity                                               |
//+------------------------------------------------------------------+
double GetAccountEquity()
  {
   return AccountInfoDouble(ACCOUNT_EQUITY);
  }

//+------------------------------------------------------------------+
//| Get account margin                                               |
//+------------------------------------------------------------------+
double GetAccountMargin()
  {
   return AccountInfoDouble(ACCOUNT_MARGIN);
  }

//+------------------------------------------------------------------+
//| Get free margin                                                  |
//+------------------------------------------------------------------+
double GetFreeMargin()
  {
   return AccountInfoDouble(ACCOUNT_MARGIN_FREE);
  }

//+------------------------------------------------------------------+
//| Calculate margin required for a position                         |
//+------------------------------------------------------------------+
double CalculateMargin(double volume)
  {
   double price = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double marginRequired = volume * price / SymbolInfoInteger(_Symbol, SYMBOL_LEVERAGE);
   return marginRequired;
  }

//+------------------------------------------------------------------+
//| Check if enough margin is available                              |
//+------------------------------------------------------------------+
bool HasEnoughMargin(double volume)
  {
   double requiredMargin = CalculateMargin(volume);
   return requiredMargin <= GetFreeMargin();
  }

//+------------------------------------------------------------------+
//| Get position profit in points                                    |
//+------------------------------------------------------------------+
double GetPositionProfitPoints(string symbol, ulong ticket)
  {
   if(!PositionSelectByTicket(ticket))
      return 0;
   
   double openPrice = PositionGetDouble(POSITION_OPEN_PRICE);
   double currentPrice = PositionGetDouble(POSITION_PRICE_CURRENT);
   double profit = 0;
   
   if(PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY)
      profit = (currentPrice - openPrice) / _Point;
   else
      profit = (openPrice - currentPrice) / _Point;
   
   return profit;
  }

//+------------------------------------------------------------------+
//| Print debug message with timestamp                              |
//+------------------------------------------------------------------+
void DebugPrint(string message)
  {
   datetime now = TimeCurrent();
   Print(StringFormat("[%s] %s", TimeToString(now, TIME_DATE|TIME_MINUTES|TIME_SECONDS), message));
  }

//+------------------------------------------------------------------+
//| Check if current time is within trading hours                    |
//+------------------------------------------------------------------+
bool IsWithinTradingHours(int startHour, int endHour)
  {
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   
   return dt.hour >= startHour && dt.hour <= endHour;
  }

//+------------------------------------------------------------------+
//| Get day of week (0 = Sunday, 6 = Saturday)                      |
//+------------------------------------------------------------------+
int GetDayOfWeek()
  {
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   return dt.day_of_week;
  }

//+------------------------------------------------------------------+
//| Check if it's weekend                                           |
//+------------------------------------------------------------------+
bool IsWeekend()
  {
   int day = GetDayOfWeek();
   return day == 0 || day == 6;
  }

//+------------------------------------------------------------------+
//| Get current bar info                                             |
//+------------------------------------------------------------------+
struct BarInfo
  {
   datetime time;
   double   open;
   double   high;
   double   low;
   double   close;
   long     volume;
  };
  
BarInfo GetBarInfo(int shift = 0)
  {
   BarInfo bar;
   
   bar.time = iTime(_Symbol, PERIOD_CURRENT, shift);
   bar.open = iOpen(_Symbol, PERIOD_CURRENT, shift);
   bar.high = iHigh(_Symbol, PERIOD_CURRENT, shift);
   bar.low = iLow(_Symbol, PERIOD_CURRENT, shift);
   bar.close = iClose(_Symbol, PERIOD_CURRENT, shift);
   bar.volume = iVolume(_Symbol, PERIOD_CURRENT, shift);
   
   return bar;
  }
//+------------------------------------------------------------------+