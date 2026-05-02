import 'package:co_dika/data/repository/furniture_repository.dart';
import 'package:co_dika/dto/furniture_dto.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import '../../data/network/server_error.dart';
import '../api_resp_state.dart';

class FurnitureCubit extends Cubit<ResponseState> {
  final FurnitureRepository furnitureRepository;

  FurnitureCubit(this.furnitureRepository) : super(ResponseStateInitial());

  Future<void> getFurnitureList() async {
    emit(ResponseStateLoading());
    try {
      final list = await furnitureRepository.getFurnitureList();
      emit(ResponseStateSuccess<List<FurnitureDto>>(list));
    } on DioException catch (error) {
      emit(ServerError.mapDioErrorToState(error));
    } catch (e) {
      emit(ResponseStateError(e.toString()));
    }
  }
}