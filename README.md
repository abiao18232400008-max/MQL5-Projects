# MQL5 Projects

A comprehensive MQL5 development environment for MetaTrader 5 trading automation.

## 📁 Project Structure

```
MQL5-Projects/
├── Experts/          # Expert Advisors (EA) - automated trading robots
├── Indicators/       # Custom technical indicators
├── Scripts/          # One-time execution scripts
├── Include/         # Shared header files and libraries
├── Libraries/       # Compiled library files (.mqh)
├── Tests/           # Strategy tester and unit tests
├── Configs/          # EA configuration files (.set)
└── Docs/            # Documentation and notes

```

## 🚀 Quick Start

### For New MQL5 Project

1. Copy your `.mq5` files to appropriate folders:
   - Indicators → `Indicators/`
   - Expert Advisors → `Experts/`
   - Scripts → `Scripts/`
   - Include files → `Include/`

2. Open in MetaTrader 5:
   - Press `Ctrl+O` to open the Navigator
   - Find your files in the appropriate section

### Configuration

EA settings are stored in `.set` files in the `Configs/` folder.
Use MT5 Strategy Tester to optimize parameters.

## 📊 Common Indicators

- Moving Averages (MA)
- RSI (Relative Strength Index)
- MACD
- Bollinger Bands
- Stochastic

## 🤖 Expert Advisors

Build automated trading systems with:
- Order execution
- Risk management
- Position tracking
- Multi-currency support

## 📚 Resources

- [MQL5 Official Documentation](https://www.mql5.com/en/docs)
- [MQL5 Community](https://www.mql5.com/en/forum)
- [MetaQuotes Official Site](https://www.metaquotes.net/)

## 🔧 Development Tools

- MetaEditor (built-in MT5 IDE)
- Strategy Tester
- Economic Calendar
- Market Watch

## 📋 File Naming Conventions

- Indicators: `Indicator_Name.mq5`
- EAs: `EA_StrategyName.mq5`
- Include: `Common_Library.mqh`
- Scripts: `Utility_Script.mq5`

## ⚠️ Risk Warning

**Automated trading involves substantial risk of loss.**
Always test on Demo account before live trading.
No warranty provided - use at your own risk.

---

*Generated for MQL5 development*