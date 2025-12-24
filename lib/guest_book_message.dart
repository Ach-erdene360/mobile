// GuestBookMessage class - Зочдын дэвтэрийн мессеж model
class GuestBookMessage {
  // Constructor
  // [name] - Мессеж бичсэн хүний нэр (required)
  // [message] - Мессежийн текст (required)
  GuestBookMessage({required this.name, required this.message});

  // Хүний нэр (final = утга нэг л удаа өгөгдөнө)
  final String name;
  // Мессежийн текст (final = утга нэг л удаа өгөгдөнө)
  final String message;
}
