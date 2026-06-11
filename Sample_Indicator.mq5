//+------------------------------------------------------------------+
//|                                            Sample_Indicator.mq5    |
//|                                            MQL5 Development      |
//|                                            https://mql5.com       |
//+------------------------------------------------------------------+
#property copyright   "MQL5 Developer"
#property link        "https://mql5.com"
#property version     "1.00"
#property indicator_chart_window
#property indicator_buffers 3
#property indicator_plots   1

//--- Plot settings
#property indicator_label1  "Signal"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrRoyalBlue
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- Indicator buffers
double BufferMA[];
double BufferSignal[];
double BufferTrend[];

//--- Input parameters
input int      MA_Period = 21;           // Moving Average Period
input ENUM_MA_METHOD MA_Method = MODE_EMA; // MA Method
input ENUM_APPLIED_PRICE AppliedPrice = PRICE_CLOSE; // Applied Price
input int      Signal_Period = 9;        // Signal Line Period

int handleMA = INVALID_HANDLE;
int handleSignal = INVALID_HANDLE;

//+------------------------------------------------------------------+
//| Custom indicator initialization function                         |
//+------------------------------------------------------------------+
int OnInit()
  {
   //--- Set indicator buffers mapping
   SetIndexBuffer(0, BufferMA, INDICATOR_DATA);
   SetIndexBuffer(1, BufferSignal, INDICATOR_DATA);
   SetIndexBuffer(2, BufferTrend, INDICATOR_CALCULATIONS);
   
   //--- Set plot index
   PlotIndexSetInteger(0, PLOT_DRAW_BEGIN, MA_Period);
   
   //--- Set indicator name
   string short_name = "MA(" + IntegerToString(MA_Period) + ")";
   IndicatorSetString(INDICATOR_SHORTNAME, short_name);
   
   //--- Set precision
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);
   
   //--- Create MA handle
   handleMA = iMA(_Symbol, PERIOD_CURRENT, MA_Period, 0, MA_Method, AppliedPrice);
   if(handleMA == INVALID_HANDLE)
     {
      Print("Failed to create MA handle");
      return(INIT_FAILED);
     }
   
   //--- Create Signal MA handle
   handleSignal = iMA(_Symbol, PERIOD_CURRENT, Signal_Period, 0, MA_Method, AppliedPrice);
   if(handleSignal == INVALID_HANDLE)
     {
      Print("Failed to create Signal MA handle");
      return(INIT_FAILED);
     }
   
   return(INIT_SUCCEEDED);
  }
//+------------------------------------------------------------------+
//| Custom indicator deinitialization function                       |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   //--- Release indicator handles
   if(handleMA != INVALID_HANDLE)
      IndicatorRelease(handleMA);
   if(handleSignal != INVALID_HANDLE)
      IndicatorRelease(handleSignal);
  }
//+------------------------------------------------------------------+
//| Custom indicator iteration function                              |
//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
  {
   //--- Check for errors
   if(rates_total < MA_Period)
      return(0);
   
   //--- Prepare start position
   int start;
   if(prev_calculated > 0)
      start = prev_calculated - 1;
   else
      start = 0;
   
   //--- Copy indicator values
   double MABuffer[];
   double SignalBuffer[];
   
   if(CopyBuffer(handleMA, 0, 0, rates_total, MABuffer) <= 0)
      return(0);
   if(CopyBuffer(handleSignal, 0, 0, rates_total, SignalBuffer) <= 0)
      return(0);
   
   //--- Calculate indicator
   for(int i = start; i < rates_total && !IsStopped(); i++)
     {
      BufferMA[i] = MABuffer[i];
      BufferSignal[i] = SignalBuffer[i];
      
      //--- Trend detection
      if(BufferMA[i] > BufferSignal[i])
         BufferTrend[i] = 1;    // Uptrend
      else if(BufferMA[i] < BufferSignal[i])
         BufferTrend[i] = -1;   // Downtrend
      else
         BufferTrend[i] = 0;    // Neutral
     }
   
   //--- Return last calculated bar count
   return(rates_total);
  }
//+------------------------------------------------------------------+