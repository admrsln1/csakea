#property strict
#property version "1.04"
#include <Trade/Trade.mqh>
CTrade trade;
input ENUM_TIMEFRAMES InpTF=PERIOD_M15;
input double InpLot=0.01;
input int InpBBPeriod=20;
input double InpBBDeviation=2.0;
input int InpMAPeriod=50;
input bool InpUseMA50=true;
input ENUM_MA_METHOD InpMA50Method=MODE_EMA;
input double InpTPLevel=1.618;
input double InpSLLevel=-0.618;
input int InpMaxSpreadPoints=0;
input int InpDeviationPoints=20;
input ulong InpMagic=501618;
enum ENUM_FIBO_ANCHOR { FIBO_HIGH_LOW=0, FIBO_SWING=1, FIBO_BODY=2 };
input ENUM_FIBO_ANCHOR InpFiboAnchor=FIBO_HIGH_LOW;
input int InpSwingLookback=10;
enum ENUM_ENTRY_MODE { ENTRY_BREAKOUT=0, ENTRY_RETEST_MIDBB=1, ENTRY_RETEST_MA510=2, ENTRY_RETEST_FIBO=3 };
input ENUM_ENTRY_MODE InpEntryMode=ENTRY_RETEST_MA510;
input int InpMaxRetestBars=5;
input bool InpRequireRejection=true;
input bool InpDrawFibo=true;
input bool InpUseTrailingStop=true;
input int InpTrailingStart=1000;
input int InpTrailingDistance=200;
int bb=INVALID_HANDLE,h5=INVALID_HANDLE,h10=INVALID_HANDLE,l5=INVALID_HANDLE,l10=INVALID_HANDLE,ma=INVALID_HANDLE;
datetime lastBar=0;
bool pending=false,pendingBuy=false;
int pendingAge=0;
double pendingZero=0,pendingOne=0,pendingSL=0,pendingTP=0;
double levels[9]={-0.618,-0.382,0.0,0.618,2.618,4.618,5.618,6.618,1.618};
string names[9]={"Invalid! %$","Last Layer %$","Layer End %$","Layer Start %$","Break / Reject %$","EOC %$","EOC Lajak %$","Breakout %$","KYP %$"};
string fibName;
int OnInit(){
 if(InpMaxRetestBars<1) return INIT_PARAMETERS_INCORRECT;
 if(InpFiboAnchor==FIBO_SWING && (InpSwingLookback<1 || InpSwingLookback>10000)) return INIT_PARAMETERS_INCORRECT;
 if(InpUseTrailingStop && (InpTrailingStart<=0 || InpTrailingDistance<=0 || InpTrailingDistance>=InpTrailingStart)) return INIT_PARAMETERS_INCORRECT;
 if(InpLot<=0 || InpBBPeriod<2 || InpMAPeriod<1 || InpBBDeviation<=0 || InpTPLevel<=1 || InpSLLevel>=0 || InpDeviationPoints<0 || InpMaxSpreadPoints<0) return INIT_PARAMETERS_INCORRECT;
 bb=iBands(_Symbol,InpTF,InpBBPeriod,0,InpBBDeviation,PRICE_CLOSE);
 h5=iMA(_Symbol,InpTF,5,0,MODE_LWMA,PRICE_HIGH);
 h10=iMA(_Symbol,InpTF,10,0,MODE_LWMA,PRICE_HIGH);
 l5=iMA(_Symbol,InpTF,5,0,MODE_LWMA,PRICE_LOW);
 l10=iMA(_Symbol,InpTF,10,0,MODE_LWMA,PRICE_LOW);
 ma=iMA(_Symbol,InpTF,InpMAPeriod,0,InpMA50Method,PRICE_CLOSE);
 if(bb==INVALID_HANDLE || h5==INVALID_HANDLE || h10==INVALID_HANDLE || l5==INVALID_HANDLE || l10==INVALID_HANDLE || ma==INVALID_HANDLE) return INIT_FAILED;
 trade.SetExpertMagicNumber(InpMagic); trade.SetDeviationInPoints(InpDeviationPoints); trade.SetTypeFillingBySymbol(_Symbol);
 fibName="CSAK_FIB_"+IntegerToString((long)InpMagic);
 lastBar=iTime(_Symbol,InpTF,0); return INIT_SUCCEEDED;
}
void OnDeinit(const int reason){
 int handles[6]={bb,h5,h10,l5,l10,ma};
 for(int i=0;i<6;i++) if(handles[i]!=INVALID_HANDLE) IndicatorRelease(handles[i]);
}
bool Read(int handle,int shift,double &v){ double a[1]; if(CopyBuffer(handle,0,shift,1,a)!=1) return false; v=a[0]; return MathIsValidNumber(v) && v!=EMPTY_VALUE; }
bool HasPosition(){ // Block any position on this symbol, including manual positions.
 for(int i=PositionsTotal()-1;i>=0;i--){ ulong ticket=PositionGetTicket(i); if(ticket!=0 && PositionGetString(POSITION_SYMBOL)==_Symbol) return true; } return false;
}
double RoundPrice(double p,bool up){ double tick=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE); if(tick<=0) tick=_Point; return NormalizeDouble((up?MathCeil(p/tick-1e-9):MathFloor(p/tick+1e-9))*tick,_Digits); }
// Swing mode uses the extreme of the signal candle and N preceding closed candles.
bool GetFiboAnchors(const bool buy,const MqlRates &c,double &zero,double &one,datetime &zeroTime){
 zero=buy?c.low:c.high;
 one=buy?c.high:c.low;
 zeroTime=c.time;
 if(InpFiboAnchor==FIBO_BODY){ zero=c.open; one=c.close; }
 if(InpFiboAnchor==FIBO_SWING){
  MqlRates history[];
  if(CopyRates(_Symbol,InpTF,2,InpSwingLookback,history)!=InpSwingLookback) return false;
  for(int i=0;i<ArraySize(history);i++){
   double p=buy?history[i].low:history[i].high;
   if(buy?p<zero:p>zero){ zero=p; zeroTime=history[i].time; }
  }
 }
 return MathIsValidNumber(zero) && MathIsValidNumber(one) && (buy?one>zero:one<zero);
}
void DrawFibo(datetime oneTime,datetime zeroTime,double one,double zero){
 if(!InpDrawFibo) return;
 ObjectDelete(0,fibName);
 if(!ObjectCreate(0,fibName,OBJ_FIBO,0,oneTime,one,zeroTime,zero)) return;
 ObjectSetInteger(0,fibName,OBJPROP_LEVELS,9);
 for(int i=0;i<9;i++){ ObjectSetDouble(0,fibName,OBJPROP_LEVELVALUE,i,levels[i]); ObjectSetString(0,fibName,OBJPROP_LEVELTEXT,i,names[i]); ObjectSetInteger(0,fibName,OBJPROP_LEVELCOLOR,i,i==0?clrTomato:(i==8?clrLimeGreen:clrSilver)); }
 ObjectSetInteger(0,fibName,OBJPROP_RAY_RIGHT,true); ChartRedraw();
}
// Manage only positions belonging to this EA, on every tick.
void ManageTrailingStop(){
 if(!InpUseTrailingStop) return;
 MqlTick q; if(!SymbolInfoTick(_Symbol,q)) return;
 double tick=SymbolInfoDouble(_Symbol,SYMBOL_TRADE_TICK_SIZE);
 if(tick<=0) tick=_Point;
 double stops=SymbolInfoInteger(_Symbol,SYMBOL_TRADE_STOPS_LEVEL)*_Point;
 double freeze=SymbolInfoInteger(_Symbol,SYMBOL_TRADE_FREEZE_LEVEL)*_Point;
 for(int i=PositionsTotal()-1;i>=0;i--){
  ulong ticket=PositionGetTicket(i);
  if(ticket==0 || PositionGetString(POSITION_SYMBOL)!=_Symbol ||
     (ulong)PositionGetInteger(POSITION_MAGIC)!=InpMagic) continue;
  bool buy=PositionGetInteger(POSITION_TYPE)==POSITION_TYPE_BUY;
  double open=PositionGetDouble(POSITION_PRICE_OPEN);
  double oldSL=PositionGetDouble(POSITION_SL),tp=PositionGetDouble(POSITION_TP);
  double price=buy?q.bid:q.ask;
  double profit=(buy?price-open:open-price)/_Point;
  if(profit+1e-7<InpTrailingStart) continue;
  double sl=RoundPrice(price+(buy?-1:1)*InpTrailingDistance*_Point,!buy);
  double distance=buy?price-sl:sl-price;
  if(distance<stops || distance<=freeze || distance<=0) continue;
  if(oldSL>0 && (buy?price-oldSL:oldSL-price)<=freeze) continue;
  if(oldSL>0 && (buy?sl-oldSL:oldSL-sl)<tick*0.5) continue;
  if(buy?sl<=open:sl>=open) continue;
  if(tp>0 && (buy?sl>=tp:sl<=tp)) continue;
  bool ok=trade.PositionModify(ticket,sl,tp);
  uint rc=trade.ResultRetcode();
  if(!ok || rc!=TRADE_RETCODE_DONE)
   Print("Trailing modify failed: ",ticket," ",rc," ",trade.ResultRetcodeDescription());
 }
}
void SubmitEntry(bool buy,double sl,double tp){
 MqlTick q; if(!SymbolInfoTick(_Symbol,q)) return;
 if(InpMaxSpreadPoints>0 && (q.ask-q.bid)/_Point>InpMaxSpreadPoints) return;
 double minDist=SymbolInfoInteger(_Symbol,SYMBOL_TRADE_STOPS_LEVEL)*_Point;
 if(buy ? (sl>=q.bid || tp<=q.ask || q.bid-sl<minDist || tp-q.bid<minDist) : (sl<=q.ask || tp>=q.bid || sl-q.ask<minDist || q.ask-tp<minDist)){ Print("Skipped: invalid SL/TP or gap"); return; }
 double step=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_STEP),vmin=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MIN),vmax=SymbolInfoDouble(_Symbol,SYMBOL_VOLUME_MAX);
 if(step<=0 || InpLot<vmin || InpLot>vmax || MathAbs(InpLot/step-MathRound(InpLot/step))>1e-7){ Print("Skipped: invalid lot size"); return; }
 bool ok=buy?trade.Buy(InpLot,_Symbol,0,sl,tp,"CSAK BUY"):trade.Sell(InpLot,_Symbol,0,sl,tp,"CSAK SELL");
 uint rc=trade.ResultRetcode();
 if(!ok || (rc!=TRADE_RETCODE_DONE && rc!=TRADE_RETCODE_DONE_PARTIAL && rc!=TRADE_RETCODE_PLACED)) Print("Trade failed: ",rc," ",trade.ResultRetcodeDescription());
 else Print("CSAK request accepted: ",rc," SL=",sl," TP=",tp);
}

void CancelSetup(string reason){
 if(pending) Print("Retest cancelled: ",reason);
 pending=false;
}
// Check executable quote every tick; a target reached before entry invalidates the setup.
void CheckPendingPrice(){
 if(!pending) return;
 MqlTick q; if(!SymbolInfoTick(_Symbol,q)) return;
 if(pendingBuy?(q.bid<=pendingSL || q.bid>=pendingTP):(q.ask>=pendingSL || q.ask<=pendingTP))
  CancelSetup("SL/TP reached before entry");
}
void OnTick(){
 ManageTrailingStop();
 CheckPendingPrice();
 if(HasPosition()) CancelSetup("position exists");
 datetime now=iTime(_Symbol,InpTF,0); if(now==0 || now==lastBar) return;
 MqlRates r[]; ArraySetAsSeries(r,true); if(CopyRates(_Symbol,InpTF,0,2,r)!=2) return;
 double b1,h51,h101,l51,l101,m1;
 if(!Read(bb,1,b1)||!Read(h5,1,h51)||!Read(h10,1,h101)||!Read(l5,1,l51)||!Read(l10,1,l101)||!Read(ma,1,m1)) return;
 lastBar=now;
 if(HasPosition()) return;
 bool buyRaw=r[1].open<b1 && r[1].close>b1 && r[1].close>h51 && r[1].close>h101;
 bool sellRaw=r[1].open>b1 && r[1].close<b1 && r[1].close<l51 && r[1].close<l101;
 bool buy=buyRaw && (!InpUseMA50 || r[1].close>m1);
 bool sell=sellRaw && (!InpUseMA50 || r[1].close<m1);
 if(pending){
  pendingAge++;
  if((pendingBuy?sellRaw:buyRaw) ||
     (pendingBuy?(r[1].low<=pendingSL || r[1].high>=pendingTP):(r[1].high>=pendingSL || r[1].low<=pendingTP)))
   CancelSetup("opposite CSAK or SL/TP touched");
  else if(pendingAge>InpMaxRetestBars) CancelSetup("expired");
  else {
   double lo=0,hi=0;
   if(InpEntryMode==ENTRY_RETEST_MIDBB){ lo=b1; hi=b1; }
   else if(InpEntryMode==ENTRY_RETEST_MA510){
    double a=pendingBuy?l51:h51,b=pendingBuy?l101:h101;
    lo=MathMin(a,b); hi=MathMax(a,b);
   } else {
    double a=pendingZero+(pendingOne-pendingZero)*0.382;
    double b=pendingZero+(pendingOne-pendingZero)*0.618;
    lo=MathMin(a,b); hi=MathMax(a,b);
   }
   bool touched=r[1].low<=hi && r[1].high>=lo;
   bool rejected=pendingBuy?(r[1].close>hi && r[1].close>r[1].open):(r[1].close<lo && r[1].close<r[1].open);
   bool filterOK=!InpUseMA50 || (pendingBuy?r[1].close>m1:r[1].close<m1);
   if(touched && (!InpRequireRejection || rejected) && filterOK){
    bool direction=pendingBuy; double sl=pendingSL,tp=pendingTP;
    pending=false;
    SubmitEntry(direction,sl,tp);
    return;
   }
   if(pendingAge>=InpMaxRetestBars) CancelSetup("expired");
  }
 }
 // Keep an existing same-direction setup and its original anchors.
 if(pending || (!buy && !sell)) return;
 double zero,one; datetime zeroTime;
 if(!GetFiboAnchors(buy,r[1],zero,one,zeroTime)){ Print("Skipped: invalid Fibo anchors or insufficient swing history"); return; }
 DrawFibo(r[1].time,zeroTime,one,zero);
 double range=one-zero;
 double sl=RoundPrice(zero+range*InpSLLevel,!buy),tp=RoundPrice(zero+range*InpTPLevel,buy);
 if(InpEntryMode==ENTRY_BREAKOUT){ SubmitEntry(buy,sl,tp); return; }
 pending=true; pendingBuy=buy; pendingAge=0;
 pendingZero=zero; pendingOne=one; pendingSL=sl; pendingTP=tp;
 Print("Retest armed: ",buy?"BUY":"SELL"," SL=",sl," TP=",tp);
 CheckPendingPrice();
}
