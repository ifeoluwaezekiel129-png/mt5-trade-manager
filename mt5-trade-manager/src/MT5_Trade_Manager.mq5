//+------------------------------------------------------------------+
//|                                          MT5_Trade_Manager.mq5   |
//|                       Comprehensive Trade Manager & Risk Tool     |
//|                                                                  |
//|  FEATURES:                                                       |
//|   - Auto Lot Size Calculator (% Risk per Trade)                  |
//|   - Break-Even Button (move SL to entry + buffer)                |
//|   - Partial Close (configurable % of position)                   |
//|   - Trailing Stop Manager (Fixed Pips / ATR-Based)               |
//|   - Daily Max Loss Protection (auto-halt & close all)            |
//+------------------------------------------------------------------+
#property copyright   "TradeManager EA"
#property link        ""
#property version     "2.01"
#property description "Comprehensive Trade Manager with Risk Controls"

// NOTE: #property strict is MQL4-only; removed for MQL5 compatibility.
// NOTE: #property indicator_chart_window is not valid in an EA; removed.

#include <Trade\Trade.mqh>
#include <Trade\PositionInfo.mqh>
#include <Trade\AccountInfo.mqh>

//═══════════════════════════════════════════════════════════════════
//  ENUM  – must be declared BEFORE input parameters that use it
//═══════════════════════════════════════════════════════════════════
enum ENUM_TRAIL_MODE
  {
   TRAIL_FIXED = 0,   // Fixed Pips
   TRAIL_ATR   = 1    // ATR-Based
  };

//═══════════════════════════════════════════════════════════════════
//  INPUT PARAMETERS
//═══════════════════════════════════════════════════════════════════

// ── Risk Settings ────────────────────────────────────────────────
input group "=== RISK MANAGEMENT ==="
input double  RiskPercent          = 1.0;     // Risk % per trade
input double  DailyMaxLossPercent  = 3.0;     // Daily Max Loss %
input double  DailyMaxLossDollars  = 0.0;     // Daily Max Loss $ (0 = use %)
input bool    StopTradingOnMaxLoss = true;     // Halt & close all on max loss

// ── Lot Calculator ───────────────────────────────────────────────
input group "=== LOT CALCULATOR ==="
input double  ManualStopLossPips   = 20.0;    // SL in pips for lot calc
input double  MinLotSize           = 0.01;    // Minimum lot size
input double  MaxLotSize           = 100.0;   // Maximum lot size

// ── Break-Even Settings ──────────────────────────────────────────
input group "=== BREAK-EVEN ==="
input double  BreakEvenTriggerPips = 15.0;    // Pips profit to trigger auto-BE
input double  BreakEvenBufferPips  = 2.0;     // Buffer pips beyond entry
input bool    AutoBreakEven        = false;   // Enable automatic break-even

// ── Partial Close Settings ───────────────────────────────────────
input group "=== PARTIAL CLOSE ==="
input double  PartialClosePercent  = 50.0;    // % of position to close

// ── Trailing Stop Settings ───────────────────────────────────────
input group "=== TRAILING STOP ==="
input bool           UseTrailingStop  = false;       // Enable trailing on init
input ENUM_TRAIL_MODE TrailingMode    = TRAIL_FIXED; // Trail mode
input double  TrailingStopPips        = 20.0;        // Fixed trail distance (pips)
input double  TrailingStepPips        = 5.0;         // Minimum move step (pips)
input int     ATR_Period              = 14;           // ATR period (ATR mode)
input double  ATR_Multiplier          = 1.5;          // ATR multiplier (ATR mode)

// ── Panel Settings ───────────────────────────────────────────────
input group "=== PANEL ==="
input int     PanelX      = 20;                   // Panel X position
input int     PanelY      = 50;                   // Panel Y position
input color   PanelBG     = C'18,22,34';          // Panel background
input color   PanelBorder = C'42,54,82';          // Panel border
input color   TextColor   = C'200,210,230';       // Normal text
input color   GreenColor  = C'0,200,130';         // Profit / OK
input color   RedColor    = C'220,60,80';         // Loss / danger
input color   AccentColor = C'80,140,255';        // Accent / buttons
input color   WarnColor   = C'255,180,0';         // Warning

//═══════════════════════════════════════════════════════════════════
//  GLOBAL VARIABLES
//═══════════════════════════════════════════════════════════════════
CTrade        trade;
CPositionInfo posInfo;
CAccountInfo  accInfo;

#define PFX "TM_"   // chart object name prefix

double   g_DayStartBalance = 0.0;
double   g_DayStartEquity  = 0.0;
datetime g_LastDayBar      = 0;
bool     g_TradingHalted   = false;
bool     g_TrailingActive  = false;

// Button-click flags (set in OnChartEvent, consumed in OnTick)
bool     g_ClickBE         = false;
bool     g_ClickPartial    = false;

int      g_ATR_Handle      = INVALID_HANDLE;

//═══════════════════════════════════════════════════════════════════
//  PANEL LAYOUT CONSTANTS
//═══════════════════════════════════════════════════════════════════
#define PANEL_W  270
#define PANEL_H  510    // fixed: was 480 – not tall enough for all content
#define ROW_H    22
#define BTN_H    28
#define PAD      10
#define COL1     14
#define COL2     150

//═══════════════════════════════════════════════════════════════════
//  INIT
//═══════════════════════════════════════════════════════════════════
int OnInit()
  {
   trade.SetExpertMagicNumber(202400);
   trade.SetDeviationInPoints(30);
   trade.SetTypeFilling(ORDER_FILLING_FOK);

   // ATR indicator handle – only required when ATR trailing is selected
   if(UseTrailingStop && TrailingMode == TRAIL_ATR)
     {
      g_ATR_Handle = iATR(_Symbol, PERIOD_CURRENT, ATR_Period);
      if(g_ATR_Handle == INVALID_HANDLE)
        {
         Print("ERROR: Cannot create ATR indicator handle.");
         return INIT_FAILED;
        }
     }

   g_TrailingActive = UseTrailingStop;

   CaptureDayStart();
   BuildPanel();
   UpdatePanel();
   EventSetTimer(1);  // refresh panel every second

   Print("TradeManager EA v2.01 initialised. Risk: ", RiskPercent,
         "%  |  Daily Max Loss: ", DailyMaxLossPercent, "%");
   return INIT_SUCCEEDED;
  }

//═══════════════════════════════════════════════════════════════════
//  DEINIT
//═══════════════════════════════════════════════════════════════════
void OnDeinit(const int reason)
  {
   EventKillTimer();
   DeletePanel();
   if(g_ATR_Handle != INVALID_HANDLE)
      IndicatorRelease(g_ATR_Handle);
  }

//═══════════════════════════════════════════════════════════════════
//  TICK
//═══════════════════════════════════════════════════════════════════
void OnTick()
  {
   CheckDayReset();
   CheckDailyMaxLoss();

   if(!g_TradingHalted)
     {
      if(AutoBreakEven)   RunAutoBreakEven();
      if(g_TrailingActive) RunTrailingStop();
     }

   // Consume button-click flags set by OnChartEvent
   if(g_ClickBE)      { RunBreakEven();    g_ClickBE     = false; }
   if(g_ClickPartial) { RunPartialClose(); g_ClickPartial = false; }
  }

//═══════════════════════════════════════════════════════════════════
//  TIMER – refresh panel every second
//═══════════════════════════════════════════════════════════════════
void OnTimer()
  {
   UpdatePanel();
  }

//═══════════════════════════════════════════════════════════════════
//  CHART EVENT – button clicks
//═══════════════════════════════════════════════════════════════════
void OnChartEvent(const int id,
                  const long   &lparam,
                  const double &dparam,
                  const string &sparam)
  {
   if(id == CHARTEVENT_OBJECT_CLICK)
     {
      if(sparam == PFX+"BTN_BE")
         g_ClickBE = true;

      if(sparam == PFX+"BTN_PARTIAL")
         g_ClickPartial = true;

      if(sparam == PFX+"BTN_TRAIL")
        {
         g_TrailingActive = !g_TrailingActive;
         // Create ATR handle on demand if not yet created
         if(g_TrailingActive && TrailingMode == TRAIL_ATR &&
            g_ATR_Handle == INVALID_HANDLE)
           {
            g_ATR_Handle = iATR(_Symbol, PERIOD_CURRENT, ATR_Period);
            if(g_ATR_Handle == INVALID_HANDLE)
              {
               Print("WARNING: ATR handle creation failed – trailing disabled.");
               g_TrailingActive = false;
              }
           }
         UpdatePanel();
        }

      if(sparam == PFX+"BTN_HALT")
        {
         g_TradingHalted = !g_TradingHalted;
         Print("Trading ", g_TradingHalted ? "HALTED" : "RESUMED", " by user.");
         UpdatePanel();
        }

      // Release button visual state
      ObjectSetInteger(0, sparam, OBJPROP_STATE, false);
      ChartRedraw();
     }
  }

//═══════════════════════════════════════════════════════════════════
//  ── CORE LOGIC ──────────────────────────────────────────────────
//═══════════════════════════════════════════════════════════════════

//--------------------------------------------------------------------
// AUTO LOT SIZE CALCULATOR
// Formula: Lots = (Balance × Risk%) / (SL_pips × PipValue_per_lot)
//--------------------------------------------------------------------
double CalculateLotSize(double slPips = 0.0)
  {
   if(slPips <= 0.0) slPips = ManualStopLossPips;

   double balance   = accInfo.Balance();
   double riskAmt   = balance * (RiskPercent / 100.0);

   double tickSize  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);
   double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double lotStep   = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   double point     = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   int    digits    = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);

   if(tickSize <= 0.0 || tickValue <= 0.0 || point <= 0.0)
      return MinLotSize;

   // One pip = 10 points for 5-digit FX pairs (digits 4→5) and
   // 3-digit pairs (e.g. JPY 2→3). For all other instruments
   // (indices, metals quoted in points) one pip = one point.
   double pipFactor = 1.0;
   if(digits == 5 || digits == 3)
      pipFactor = 10.0;

   // Value of one pip for one standard lot
   double pipValue = (tickValue / tickSize) * point * pipFactor;

   if(pipValue <= 0.0) return MinLotSize;

   double lots = riskAmt / (slPips * pipValue);

   // Round down to nearest lot step, then clamp
   lots = MathFloor(lots / lotStep) * lotStep;
   lots = MathMax(MinLotSize, MathMin(MaxLotSize, lots));

   return NormalizeDouble(lots, 2);
  }

//--------------------------------------------------------------------
// BREAK-EVEN  (move SL of all chart-symbol positions to entry ± buf)
//--------------------------------------------------------------------
void RunBreakEven()
  {
   double point  = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   int    digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   int    pipFactor = (digits == 5 || digits == 3) ? 10 : 1;
   double buf    = BreakEvenBufferPips * point * pipFactor;

   for(int i = PositionsTotal()-1; i >= 0; i--)
     {
      if(!posInfo.SelectByIndex(i)) continue;
      if(posInfo.Symbol() != _Symbol) continue;

      double openPrice = posInfo.PriceOpen();
      double curSL     = posInfo.StopLoss();
      double curTP     = posInfo.TakeProfit();
      ulong  ticket    = posInfo.Ticket();
      double newSL;

      if(posInfo.PositionType() == POSITION_TYPE_BUY)
        {
         newSL = NormalizeDouble(openPrice + buf, digits);
         if(curSL >= newSL) continue;  // already at/beyond BE
        }
      else
        {
         newSL = NormalizeDouble(openPrice - buf, digits);
         if(curSL > 0.0 && curSL <= newSL) continue;
        }

      if(trade.PositionModify(ticket, newSL, curTP))
         Print("BE applied | Ticket:", ticket, "  NewSL:", newSL);
      else
         Print("BE failed  | Ticket:", ticket, "  Error:", GetLastError());
     }
  }

//--------------------------------------------------------------------
// AUTO BREAK-EVEN (called every tick when AutoBreakEven = true)
//--------------------------------------------------------------------
void RunAutoBreakEven()
  {
   double point     = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   int    digits    = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   int    pipFactor = (digits == 5 || digits == 3) ? 10 : 1;
   double trigger   = BreakEvenTriggerPips * point * pipFactor;
   double buf       = BreakEvenBufferPips  * point * pipFactor;
   double bid       = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double ask       = SymbolInfoDouble(_Symbol, SYMBOL_ASK);

   for(int i = PositionsTotal()-1; i >= 0; i--)
     {
      if(!posInfo.SelectByIndex(i)) continue;
      if(posInfo.Symbol() != _Symbol) continue;

      double openPrice = posInfo.PriceOpen();
      double curSL     = posInfo.StopLoss();
      double curTP     = posInfo.TakeProfit();
      ulong  ticket    = posInfo.Ticket();

      if(posInfo.PositionType() == POSITION_TYPE_BUY)
        {
         if(bid - openPrice >= trigger)
           {
            double newSL = NormalizeDouble(openPrice + buf, digits);
            if(curSL < newSL)
               trade.PositionModify(ticket, newSL, curTP);
           }
        }
      else
        {
         if(openPrice - ask >= trigger)
           {
            double newSL = NormalizeDouble(openPrice - buf, digits);
            if(curSL <= 0.0 || curSL > newSL)
               trade.PositionModify(ticket, newSL, curTP);
           }
        }
     }
  }

//--------------------------------------------------------------------
// PARTIAL CLOSE  (button-triggered, closes PartialClosePercent of each pos)
//--------------------------------------------------------------------
void RunPartialClose()
  {
   double lotStep  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   double minVol   = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);

   for(int i = PositionsTotal()-1; i >= 0; i--)
     {
      if(!posInfo.SelectByIndex(i)) continue;
      if(posInfo.Symbol() != _Symbol) continue;

      double vol      = posInfo.Volume();
      double closeVol = MathFloor((vol * PartialClosePercent / 100.0) / lotStep) * lotStep;

      // Must close at least the minimum volume
      closeVol = MathMax(minVol, closeVol);

      // Must leave at least minVol open after partial close
      if(closeVol >= vol)
         closeVol = vol - minVol;

      // Safety: nothing left to partially close
      if(closeVol < minVol) continue;

      ulong ticket = posInfo.Ticket();
      if(trade.PositionClosePartial(ticket, closeVol))
         Print("Partial close OK | Ticket:", ticket, "  ClosedVol:", closeVol);
      else
         Print("Partial close FAILED | Ticket:", ticket, "  Error:", GetLastError());
     }
  }

//--------------------------------------------------------------------
// TRAILING STOP  (called every tick when g_TrailingActive = true)
//--------------------------------------------------------------------
void RunTrailingStop()
  {
   double point     = SymbolInfoDouble(_Symbol, SYMBOL_POINT);
   int    digits    = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   int    pipFactor = (digits == 5 || digits == 3) ? 10 : 1;

   double trailDist, stepDist;

   if(TrailingMode == TRAIL_ATR)
     {
      if(g_ATR_Handle == INVALID_HANDLE) return;
      double atrBuf[1];
      if(CopyBuffer(g_ATR_Handle, 0, 0, 1, atrBuf) < 1) return;
      trailDist = atrBuf[0] * ATR_Multiplier;
      stepDist  = atrBuf[0] * 0.25;
     }
   else
     {
      trailDist = TrailingStopPips * point * pipFactor;
      stepDist  = TrailingStepPips * point * pipFactor;
     }

   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);

   for(int i = PositionsTotal()-1; i >= 0; i--)
     {
      if(!posInfo.SelectByIndex(i)) continue;
      if(posInfo.Symbol() != _Symbol) continue;

      ulong  ticket = posInfo.Ticket();
      double curSL  = posInfo.StopLoss();
      double curTP  = posInfo.TakeProfit();

      if(posInfo.PositionType() == POSITION_TYPE_BUY)
        {
         double newSL = NormalizeDouble(bid - trailDist, digits);
         // Move SL only if position is in profit and SL improves by stepDist
         if(newSL > posInfo.PriceOpen() &&
            (curSL <= 0.0 || newSL > curSL + stepDist))
            trade.PositionModify(ticket, newSL, curTP);
        }
      else
        {
         double newSL = NormalizeDouble(ask + trailDist, digits);
         if(newSL < posInfo.PriceOpen() &&
            (curSL <= 0.0 || newSL < curSL - stepDist))
            trade.PositionModify(ticket, newSL, curTP);
        }
     }
  }

//--------------------------------------------------------------------
// DAILY MAX LOSS PROTECTION
//--------------------------------------------------------------------
void CheckDailyMaxLoss()
  {
   double equity = accInfo.Equity();

   double maxLoss = (DailyMaxLossDollars > 0.0)
                    ? DailyMaxLossDollars
                    : g_DayStartBalance * (DailyMaxLossPercent / 100.0);

   double todaysLoss = g_DayStartEquity - equity;

   if(todaysLoss >= maxLoss && !g_TradingHalted)
     {
      g_TradingHalted = true;
      Print("⛔ DAILY MAX LOSS HIT: $", DoubleToString(todaysLoss, 2),
            " | Limit: $", DoubleToString(maxLoss, 2), " | Trading HALTED.");
      Alert("TradeManager: Daily max loss reached! Trading halted.");

      if(StopTradingOnMaxLoss)
         CloseAllPositions();
     }
  }

//--------------------------------------------------------------------
// CLOSE ALL SYMBOL POSITIONS
//--------------------------------------------------------------------
void CloseAllPositions()
  {
   for(int i = PositionsTotal()-1; i >= 0; i--)
     {
      if(!posInfo.SelectByIndex(i)) continue;
      if(posInfo.Symbol() != _Symbol) continue;
      if(!trade.PositionClose(posInfo.Ticket()))
         Print("CloseAll error | Ticket:", posInfo.Ticket(),
               "  Error:", GetLastError());
     }
  }

//--------------------------------------------------------------------
// DAY RESET CHECK
//--------------------------------------------------------------------
void CheckDayReset()
  {
   datetime now    = TimeCurrent();
   datetime dayBar = now - (now % 86400);
   if(dayBar != g_LastDayBar)
     {
      g_LastDayBar    = dayBar;
      CaptureDayStart();
      g_TradingHalted = false;   // reset halt at start of new day
      Print("New trading day. Balance: $", DoubleToString(accInfo.Balance(), 2));
     }
  }

void CaptureDayStart()
  {
   g_DayStartBalance = accInfo.Balance();
   g_DayStartEquity  = accInfo.Equity();
   g_LastDayBar      = TimeCurrent() - (TimeCurrent() % 86400);
  }

//═══════════════════════════════════════════════════════════════════
//  ── PANEL SYSTEM ────────────────────────────────────────────────
//═══════════════════════════════════════════════════════════════════

void BuildPanel()
  {
   // ── Background ───────────────────────────────────────────────
   ObjRect(PFX+"BG",  PanelX, PanelY, PANEL_W, PANEL_H, PanelBG, PanelBorder, 1);

   // ── Header ───────────────────────────────────────────────────
   ObjRect(PFX+"HDR", PanelX+1, PanelY+1, PANEL_W-2, 32, C'30,42,70', CLR_NONE, 0);
   ObjLabel(PFX+"HDR_TXT", PanelX+PAD,        PanelY+8,  "⚡ TRADE MANAGER", AccentColor, 11, true);
   ObjLabel(PFX+"HDR_VER", PanelX+PANEL_W-55, PanelY+10, "v2.01",  C'80,100,140', 8, false);

   // ── Account Info ─────────────────────────────────────────────
   int y = PanelY + 40;
   ObjLabel(PFX+"S1_LBL",   PanelX+PAD,  y,     "ACCOUNT",    C'80,100,140', 8, false); y += 16;
   ObjLabel(PFX+"BAL_LBL",  PanelX+COL1, y,     "Balance:",   TextColor,  9, false);
   ObjLabel(PFX+"BAL_VAL",  PanelX+COL2, y,     "---",        GreenColor, 9, true);  y += ROW_H;
   ObjLabel(PFX+"EQU_LBL",  PanelX+COL1, y,     "Equity:",    TextColor,  9, false);
   ObjLabel(PFX+"EQU_VAL",  PanelX+COL2, y,     "---",        GreenColor, 9, true);  y += ROW_H;
   ObjLabel(PFX+"PNL_LBL",  PanelX+COL1, y,     "Open P&L:",  TextColor,  9, false);
   ObjLabel(PFX+"PNL_VAL",  PanelX+COL2, y,     "---",        TextColor,  9, true);  y += ROW_H;
   ObjLabel(PFX+"POS_LBL",  PanelX+COL1, y,     "Positions:", TextColor,  9, false);
   ObjLabel(PFX+"POS_VAL",  PanelX+COL2, y,     "---",        TextColor,  9, true);  y += ROW_H;

   ObjHLine(PFX+"DIV1", PanelX+8, y+4, PANEL_W-16); y += 16;

   // ── Lot Calculator ───────────────────────────────────────────
   ObjLabel(PFX+"S2_LBL",    PanelX+PAD,  y, "LOT CALCULATOR",  C'80,100,140', 8, false); y += 16;
   ObjLabel(PFX+"RISK_LBL",  PanelX+COL1, y, "Risk %:",          TextColor,   9, false);
   ObjLabel(PFX+"RISK_VAL",  PanelX+COL2, y, DoubleToString(RiskPercent,1)+"%", AccentColor, 9, true); y += ROW_H;
   ObjLabel(PFX+"SL_LBL",    PanelX+COL1, y, "SL Pips:",         TextColor,   9, false);
   ObjLabel(PFX+"SL_VAL",    PanelX+COL2, y, DoubleToString(ManualStopLossPips,0)+" pips", TextColor, 9, true); y += ROW_H;
   ObjLabel(PFX+"LOT_LBL",   PanelX+COL1, y, "Rec. Lots:",       TextColor,   9, false);
   ObjLabel(PFX+"LOT_VAL",   PanelX+COL2, y, "---",              AccentColor, 9, true);  y += ROW_H;
   ObjLabel(PFX+"RISKD_LBL", PanelX+COL1, y, "Risk $:",          TextColor,   9, false);
   ObjLabel(PFX+"RISKD_VAL", PanelX+COL2, y, "---",              WarnColor,   9, true);  y += ROW_H;

   ObjHLine(PFX+"DIV2", PanelX+8, y+4, PANEL_W-16); y += 16;

   // ── Daily Loss Monitor ───────────────────────────────────────
   ObjLabel(PFX+"S3_LBL",  PanelX+PAD,  y, "DAILY LOSS MONITOR", C'80,100,140', 8, false); y += 16;
   ObjLabel(PFX+"DL_LBL",  PanelX+COL1, y, "Today's Loss:",       TextColor,  9, false);
   ObjLabel(PFX+"DL_VAL",  PanelX+COL2, y, "---",                 GreenColor, 9, true);  y += ROW_H;
   ObjLabel(PFX+"DLM_LBL", PanelX+COL1, y, "Max Loss:",           TextColor,  9, false);
   ObjLabel(PFX+"DLM_VAL", PanelX+COL2, y, "---",                 RedColor,   9, true);  y += ROW_H;
   ObjLabel(PFX+"DLP_LBL", PanelX+COL1, y, "Remaining:",          TextColor,  9, false);
   ObjLabel(PFX+"DLP_VAL", PanelX+COL2, y, "---",                 GreenColor, 9, true);  y += ROW_H;

   ObjHLine(PFX+"DIV3", PanelX+8, y+4, PANEL_W-16); y += 14;

   // ── Buttons ──────────────────────────────────────────────────
   int bw = (PANEL_W - PAD*2 - 8) / 2;   // two buttons per row

   ObjButton(PFX+"BTN_BE",      PanelX+PAD,      y, bw, BTN_H, "  \xE2\x9F\xB3 Break-Even",    AccentColor);
   ObjButton(PFX+"BTN_PARTIAL", PanelX+PAD+bw+8, y, bw, BTN_H, "  \xC2\xBD Partial Close", C'100,80,200'); y += BTN_H + 8;

   ObjButton(PFX+"BTN_TRAIL",   PanelX+PAD,      y, bw, BTN_H, "  \xE2\x86\x95 Trail Stop",  C'0,160,120');
   ObjButton(PFX+"BTN_HALT",    PanelX+PAD+bw+8, y, bw, BTN_H, "  \xE2\x9B\x94 Halt/Resume",  RedColor);    y += BTN_H + 10;

   // ── Status Bar ───────────────────────────────────────────────
   ObjRect(PFX+"STATUS_BG", PanelX+1, y, PANEL_W-2, 24, C'24,30,50', CLR_NONE, 0);
   ObjLabel(PFX+"STATUS",   PanelX+PAD,    y+6, "● READY",     GreenColor,     8, false);
   ObjLabel(PFX+"TRAIL_ST", PanelX+160,    y+6, "TRAIL: OFF",  C'80,100,140',  8, false);

   ChartRedraw();
  }

//--------------------------------------------------------------------
void UpdatePanel()
  {
   double balance = accInfo.Balance();
   double equity  = accInfo.Equity();
   double openPnL = equity - balance;
   int    numPos  = PositionsTotal();

   // Account info
   ObjSetText(PFX+"BAL_VAL", "$" + DoubleToString(balance, 2));
   ObjSetText(PFX+"EQU_VAL", "$" + DoubleToString(equity,  2));

   ObjSetText(PFX+"PNL_VAL", (openPnL >= 0 ? "+" : "") + DoubleToString(openPnL, 2));
   ObjectSetInteger(0, PFX+"PNL_VAL", OBJPROP_COLOR, openPnL >= 0 ? GreenColor : RedColor);

   ObjSetText(PFX+"POS_VAL", IntegerToString(numPos));

   // Lot calculator
   double recLot     = CalculateLotSize();
   double riskDollar = balance * (RiskPercent / 100.0);
   ObjSetText(PFX+"LOT_VAL",   DoubleToString(recLot, 2) + " lots");
   ObjSetText(PFX+"RISKD_VAL", "$" + DoubleToString(riskDollar, 2));

   // Daily loss
   double maxLoss   = (DailyMaxLossDollars > 0.0) ? DailyMaxLossDollars
                      : g_DayStartBalance * (DailyMaxLossPercent / 100.0);
   double todayLoss = g_DayStartEquity - equity;
   double remaining = maxLoss - todayLoss;

   ObjSetText(PFX+"DL_VAL",  (todayLoss > 0 ? "-" : "") + "$" + DoubleToString(MathAbs(todayLoss), 2));
   ObjectSetInteger(0, PFX+"DL_VAL",  OBJPROP_COLOR, todayLoss > 0 ? RedColor : GreenColor);
   ObjSetText(PFX+"DLM_VAL", "$" + DoubleToString(maxLoss, 2));
   ObjSetText(PFX+"DLP_VAL", "$" + DoubleToString(MathMax(0.0, remaining), 2));
   ObjectSetInteger(0, PFX+"DLP_VAL", OBJPROP_COLOR,
                    remaining < maxLoss * 0.3 ? RedColor : GreenColor);

   // Trailing & halt status
   ObjSetText(PFX+"TRAIL_ST", g_TrailingActive ? "TRAIL: ON" : "TRAIL: OFF");
   ObjectSetInteger(0, PFX+"TRAIL_ST", OBJPROP_COLOR,
                    g_TrailingActive ? GreenColor : C'80,100,140');

   string statusTxt = g_TradingHalted ? "⛔ TRADING HALTED – MAX LOSS" : "● READY";
   ObjSetText(PFX+"STATUS", statusTxt);
   ObjectSetInteger(0, PFX+"STATUS", OBJPROP_COLOR, g_TradingHalted ? RedColor : GreenColor);

   ChartRedraw();
  }

//--------------------------------------------------------------------
// Delete all panel objects on deinit
//--------------------------------------------------------------------
void DeletePanel()
  {
   ObjectsDeleteAll(0, PFX);
   ChartRedraw();
  }

//═══════════════════════════════════════════════════════════════════
//  ── OBJECT FACTORY HELPERS ──────────────────────────────────────
//═══════════════════════════════════════════════════════════════════

void ObjRect(string name, int x, int y, int w, int h,
             color bg, color border, int bw)
  {
   if(ObjectFind(0, name) < 0) ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE,   x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE,   y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE,        w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE,        h);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR,      bg);
   ObjectSetInteger(0, name, OBJPROP_BORDER_COLOR, border);
   ObjectSetInteger(0, name, OBJPROP_BORDER_TYPE,  BORDER_FLAT);
   ObjectSetInteger(0, name, OBJPROP_WIDTH,        bw);
   ObjectSetInteger(0, name, OBJPROP_CORNER,       CORNER_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE,   false);
   ObjectSetInteger(0, name, OBJPROP_BACK,         false);
  }

void ObjLabel(string name, int x, int y, string text,
              color clr, int fs, bool bold)
  {
   if(ObjectFind(0, name) < 0) ObjectCreate(0, name, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE,  x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE,  y);
   ObjectSetInteger(0, name, OBJPROP_CORNER,     CORNER_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_COLOR,      clr);
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE,   fs);
   ObjectSetString (0, name, OBJPROP_FONT,       bold ? "Arial Bold" : "Arial");
   ObjectSetString (0, name, OBJPROP_TEXT,       text);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
   ObjectSetInteger(0, name, OBJPROP_BACK,       false);
  }

void ObjButton(string name, int x, int y, int w, int h,
               string text, color bg)
  {
   if(ObjectFind(0, name) < 0) ObjectCreate(0, name, OBJ_BUTTON, 0, 0, 0);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE,   x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE,   y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE,        w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE,        h);
   ObjectSetString (0, name, OBJPROP_TEXT,         text);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR,      bg);
   ObjectSetInteger(0, name, OBJPROP_COLOR,        clrWhite);
   ObjectSetInteger(0, name, OBJPROP_BORDER_COLOR, C'255,255,255');
   ObjectSetInteger(0, name, OBJPROP_FONTSIZE,     9);
   ObjectSetString (0, name, OBJPROP_FONT,         "Arial Bold");
   ObjectSetInteger(0, name, OBJPROP_CORNER,       CORNER_LEFT_UPPER);
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE,   false);
   ObjectSetInteger(0, name, OBJPROP_STATE,        false);
  }

void ObjHLine(string name, int x, int y, int w)
  {
   if(ObjectFind(0, name) < 0) ObjectCreate(0, name, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(0, name, OBJPROP_XDISTANCE, x);
   ObjectSetInteger(0, name, OBJPROP_YDISTANCE, y);
   ObjectSetInteger(0, name, OBJPROP_XSIZE,      w);
   ObjectSetInteger(0, name, OBJPROP_YSIZE,      1);
   ObjectSetInteger(0, name, OBJPROP_BGCOLOR,    C'42,54,82');
   ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
  }

void ObjSetText(string name, string text)
  {
   ObjectSetString(0, name, OBJPROP_TEXT, text);
  }

//+------------------------------------------------------------------+
//  END OF FILE
//+------------------------------------------------------------------+