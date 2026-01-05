class ApiConstants {
  // PENTING: Sesuaikan dengan setup Anda!
  // Untuk Android Emulator: http://10.0.2.2:3000
  // Untuk iOS Simulator: http://localhost:3000
  // Untuk device fisik: http://192.168.100.10:3000 (IP komputer Anda)
  // Untuk web: http://localhost:3000
  static const String baseUrl = 'http://10.0.2.2:3000';
  
  // API Endpoints
  static const String register = '/api/users/register';
  static const String login = '/api/users/login';
  static const String profile = '/api/users/profile';
  static const String healthRecords = '/api/health';
  static const String healthCharts = '/api/health/charts';
  static const String healthAdvice = '/api/advice';
}



