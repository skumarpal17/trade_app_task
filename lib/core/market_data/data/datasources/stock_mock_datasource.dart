class StockMockDataSource {
  const StockMockDataSource();

  List<Map<String, dynamic>> fetchStocks() => const [
        {'symbol': 'RELIANCE', 'name': 'Reliance Industries', 'price': 129550, 'prevClose': 128700},
        {'symbol': 'TCS', 'name': 'Tata Consultancy Services', 'price': 412000, 'prevClose': 414535},
        {'symbol': 'INFY', 'name': 'Infosys', 'price': 187540, 'prevClose': 186210},
        {'symbol': 'HDFCBANK', 'name': 'HDFC Bank', 'price': 176825, 'prevClose': 177300},
        {'symbol': 'ICICIBANK', 'name': 'ICICI Bank', 'price': 129410, 'prevClose': 128055},
        {'symbol': 'SBIN', 'name': 'State Bank of India', 'price': 81265, 'prevClose': 81900},
        {'symbol': 'ITC', 'name': 'ITC', 'price': 47630, 'prevClose': 47385},
        {'symbol': 'LT', 'name': 'Larsen & Toubro', 'price': 368900, 'prevClose': 365020},
        {'symbol': 'BHARTIARTL', 'name': 'Bharti Airtel', 'price': 161215, 'prevClose': 161215},
        {'symbol': 'AXISBANK', 'name': 'Axis Bank', 'price': 114780, 'prevClose': 115635},
      ];
}
