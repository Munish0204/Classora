class FeeModel {
  const FeeModel({required this.title, required this.amount, this.status = 'pending'});

  final String title;
  final double amount;
  final String status;
}