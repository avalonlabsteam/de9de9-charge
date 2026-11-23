import 'package:de9de9_scanner/core/error/app_failure.dart';
import 'package:de9de9_scanner/core/error/result.dart';
import 'package:de9de9_scanner/features/auth/domain/entities/agent.dart';
import 'package:de9de9_scanner/features/auth/domain/usecases/logout_use_case.dart';
import 'package:de9de9_scanner/features/home/domain/entities/day_summary.dart';
import 'package:de9de9_scanner/features/home/domain/usecases/agent_day_use_cases.dart';
import 'package:de9de9_scanner/features/profile/domain/usecases/update_profile_photo_use_case.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum ProfileStatus { loading, ready, failure }

final class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.loading,
    this.agent,
    this.summary,
    this.uploading = false,
    this.failure,
    this.photoUpdated = false,
  });

  final ProfileStatus status;
  final Agent? agent;
  final DaySummary? summary;
  final bool uploading;
  final AppFailure? failure;

  /// Set once, right after a successful upload (for the confirmation).
  final bool photoUpdated;

  ProfileState copyWith({
    ProfileStatus? status,
    Agent? agent,
    DaySummary? summary,
    bool? uploading,
    AppFailure? failure,
    bool photoUpdated = false,
  }) => ProfileState(
    status: status ?? this.status,
    agent: agent ?? this.agent,
    summary: summary ?? this.summary,
    uploading: uploading ?? this.uploading,
    failure: failure,
    photoUpdated: photoUpdated,
  );

  @override
  List<Object?> get props => [
    status,
    agent,
    summary,
    uploading,
    failure,
    photoUpdated,
  ];
}

/// "Mon profil": identity and figures (from `GET /me`), the photo (the only
/// field the agent may change here), and signing out.
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({
    required this._getAgentDay,
    required this._updatePhoto,
    required this._logout,
  }) : super(const ProfileState());

  final GetAgentDayUseCase _getAgentDay;
  final UpdateProfilePhotoUseCase _updatePhoto;
  final LogoutUseCase _logout;

  Future<void> load() async {
    final result = await _getAgentDay();
    if (isClosed) return;
    switch (result) {
      case Success(:final data):
        emit(
          state.copyWith(
            status: ProfileStatus.ready,
            agent: data.agent,
            summary: data.today,
          ),
        );
      case Failure(:final failure):
        if (failure.endsSession) return;
        emit(
          state.copyWith(
            status: state.agent == null
                ? ProfileStatus.failure
                : ProfileStatus.ready,
            failure: failure,
          ),
        );
    }
  }

  /// Uploads the picture at [filePath] as the agent's photo.
  Future<void> changePhoto(String filePath) async {
    if (state.uploading) return;
    emit(state.copyWith(uploading: true));
    final result = await _updatePhoto(filePath);
    if (isClosed) return;
    switch (result) {
      case Success(:final data):
        emit(state.copyWith(uploading: false, agent: data, photoUpdated: true));
      case Failure(:final failure):
        emit(state.copyWith(uploading: false, failure: failure));
    }
  }

  Future<void> logout() => _logout();
}
