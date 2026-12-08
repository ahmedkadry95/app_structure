import 'package:equatable/equatable.dart';

import '../../../../core/network/failures.dart';
import '../../domain/entities/company.dart';

sealed class CompanyState extends Equatable {
  const CompanyState();

  @override
  List<Object?> get props => const [];
}

class CompanyInitial extends CompanyState {
  const CompanyInitial();
}

class CompanyChecking extends CompanyState {
  const CompanyChecking();
}

class CompanySaved extends CompanyState {
  final Company company;
  const CompanySaved(this.company);

  @override
  List<Object?> get props => [company];
}

class CompanyError extends CompanyState {
  final Failure failure;
  const CompanyError(this.failure);

  @override
  List<Object?> get props => [failure];
}
