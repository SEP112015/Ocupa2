import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ocupa2_app/core/errors/api_exception.dart';
import 'package:ocupa2_app/features/offers/data/models/offer_model.dart';
import 'package:ocupa2_app/features/offers/data/services/offers_service.dart';
import 'package:ocupa2_app/features/offers/presentation/providers/offers_state.dart';

final offersControllerProvider =
    NotifierProvider<OffersController, OffersState>(OffersController.new);

class OffersController extends Notifier<OffersState> {
  late final OffersService _service;

  @override
  OffersState build() {
    _service = OffersService();
    return const OffersState();
  }

  Future<void> load({bool force = false}) async {
    if (state.isLoading || (state.hasLoaded && !force)) return;

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final jobTypesFuture = _service.getJobTypes();
      final offersFuture = _service.getOffers(
        jobTypeKey: state.selectedJobTypeKey,
        contractType: state.selectedContractType,
      );

      final jobTypes = await jobTypesFuture;
      final offers = await offersFuture;

      state = state.copyWith(
        isLoading: false,
        hasLoaded: true,
        jobTypes: jobTypes,
        offers: offers,
        clearError: true,
      );
    } on ApiException catch (error) {
      state = state.copyWith(
        isLoading: false,
        hasLoaded: true,
        errorMessage: error.message,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        hasLoaded: true,
        errorMessage: 'No fue posible cargar las ofertas.',
      );
    }
  }

  Future<void> refreshOffers() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final offers = await _service.getOffers(
        jobTypeKey: state.selectedJobTypeKey,
        contractType: state.selectedContractType,
      );

      state = state.copyWith(
        isLoading: false,
        hasLoaded: true,
        offers: offers,
        clearError: true,
      );
    } on ApiException catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.message);
    }
  }

  Future<void> setJobType(String? key) async {
    state = state.copyWith(selectedJobTypeKey: key, clearJobType: key == null);
    await refreshOffers();
  }

  Future<void> setContractType(String? type) async {
    state = state.copyWith(
      selectedContractType: type,
      clearContractType: type == null,
    );
    await refreshOffers();
  }

  Future<void> clearFilters() async {
    state = state.copyWith(clearJobType: true, clearContractType: true);
    await refreshOffers();
  }

  Future<String?> toggleLike(String offerId) async {
    final offer = findOffer(offerId);
    if (offer == null || state.processingLikeIds.contains(offerId)) {
      return null;
    }

    final processing = {...state.processingLikeIds, offerId};
    state = state.copyWith(processingLikeIds: processing, clearError: true);

    try {
      final result = await _service.setLike(
        offerId: offerId,
        shouldLike: !offer.likedByMe,
      );

      _replaceOffer(
        offer.copyWith(likedByMe: result.liked, likesCount: result.likesCount),
      );

      return null;
    } on ApiException catch (error) {
      return error.message;
    } finally {
      final updated = {...state.processingLikeIds}..remove(offerId);
      state = state.copyWith(processingLikeIds: updated);
    }
  }

  Future<void> refreshOffer(String offerId) async {
    try {
      final offer = await _service.getOffer(offerId);
      _replaceOffer(offer);
    } catch (_) {
      // El listado ya contiene suficientes datos para mostrar el detalle.
    }
  }

  Future<String?> applyToOffer({
    required String offerId,
    required String comment,
    required List<Map<String, dynamic>> answers,
  }) async {
    try {
      await _service.applyToOffer(
        offerId: offerId,
        comment: comment,
        answers: answers,
      );

      final offer = findOffer(offerId);
      if (offer != null) {
        _replaceOffer(
          offer.copyWith(applicantsCount: offer.applicantsCount + 1),
        );
      }

      return null;
    } on ApiException catch (error) {
      return error.message;
    } catch (_) {
      return 'No fue posible enviar tu aplicación.';
    }
  }

  OfferModel? findOffer(String offerId) {
    for (final offer in state.offers) {
      if (offer.id == offerId) return offer;
    }
    return null;
  }

  void _replaceOffer(OfferModel updatedOffer) {
    final offers = [...state.offers];
    final index = offers.indexWhere((item) => item.id == updatedOffer.id);

    if (index >= 0) {
      offers[index] = updatedOffer;
    } else {
      offers.insert(0, updatedOffer);
    }

    state = state.copyWith(offers: List.unmodifiable(offers));
  }
}
