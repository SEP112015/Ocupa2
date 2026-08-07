import 'package:ocupa2_app/features/offers/data/models/job_type_model.dart';
import 'package:ocupa2_app/features/offers/data/models/offer_model.dart';

class OffersState {
  const OffersState({
    this.isLoading = false,
    this.hasLoaded = false,
    this.jobTypes = const [],
    this.offers = const [],
    this.selectedJobTypeKey,
    this.selectedContractType,
    this.processingLikeIds = const {},
    this.errorMessage,
  });

  final bool isLoading;
  final bool hasLoaded;
  final List<JobTypeModel> jobTypes;
  final List<OfferModel> offers;
  final String? selectedJobTypeKey;
  final String? selectedContractType;
  final Set<String> processingLikeIds;
  final String? errorMessage;

  bool get hasFilters =>
      selectedJobTypeKey != null || selectedContractType != null;

  OffersState copyWith({
    bool? isLoading,
    bool? hasLoaded,
    List<JobTypeModel>? jobTypes,
    List<OfferModel>? offers,
    String? selectedJobTypeKey,
    String? selectedContractType,
    Set<String>? processingLikeIds,
    String? errorMessage,
    bool clearJobType = false,
    bool clearContractType = false,
    bool clearError = false,
  }) {
    return OffersState(
      isLoading: isLoading ?? this.isLoading,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      jobTypes: jobTypes ?? this.jobTypes,
      offers: offers ?? this.offers,
      selectedJobTypeKey: clearJobType
          ? null
          : selectedJobTypeKey ?? this.selectedJobTypeKey,
      selectedContractType: clearContractType
          ? null
          : selectedContractType ?? this.selectedContractType,
      processingLikeIds: processingLikeIds ?? this.processingLikeIds,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}
