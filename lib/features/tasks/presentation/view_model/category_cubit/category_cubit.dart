import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tasky/core/presentation/view_model/session_cubit/session_cubit.dart';
import 'package:tasky/features/tasks/data/models/category_model.dart';
import 'package:tasky/features/tasks/data/repos/category_repo.dart';

part 'category_state.dart';

class CategoryCubit extends Cubit<CategoryState> {
  final CategoryRepo categoryRepo;
  final SessionCubit sessionCubit;
  StreamSubscription<List<CategoryModel>>? _subscription;

  CategoryCubit(this.categoryRepo, this.sessionCubit)
    : super(CategoryInitial());

  void getCategories() {
    final user = sessionCubit.currentUser;
    if (user == null) return;

    _subscription?.cancel();

    final result = categoryRepo.watchCategories(user.id);

    result.fold((failure) => emit(CategoryError(failure.message)), (stream) {
      _subscription = stream.listen(
        (categories) => emit(CategorySuccess(categories)),
        onError: (e) => emit(CategoryError(e.toString())),
      );
    });
  }

  Future<void> saveCategory(CategoryModel category) async {
    final user = sessionCubit.currentUser;
    if (user == null) {
      emit(const CategoryError("User not authenticated"));
      return;
    }
    final result = await categoryRepo.saveCategory(category, user.id);
    result.fold((failure) => emit(CategoryError(failure.message)), (_) => null);
  }

  Future<void> deleteCategory(int id) async {
    final result = await categoryRepo.deleteCategory(id);
    result.fold((failure) => emit(CategoryError(failure.message)), (_) => null);
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
