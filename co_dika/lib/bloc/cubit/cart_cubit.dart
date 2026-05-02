import 'package:co_dika/dto/furniture_dto.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartState {
  final List<FurnitureDto> items;
  final String? lastAddedName;

  CartState({required this.items, this.lastAddedName});

  CartState copyWith({List<FurnitureDto>? items, String? lastAddedName}) {
    return CartState(
      items: items ?? this.items,
      lastAddedName: lastAddedName,
    );
  }
}

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartState(items: []));

  void addToCart(FurnitureDto product) {
    final updated = List<FurnitureDto>.from(state.items)..add(product);
    emit(CartState(items: updated, lastAddedName: product.name));
    // Clear message after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (!isClosed) {
        emit(CartState(items: state.items, lastAddedName: null));
      }
    });
  }

  int get count => state.items.length;
}