import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:remoteward/features/bug_description/presentation/bloc/bug_description_bloc.dart';
import 'package:remoteward/features/feedback_flow/feedback_flow_cubit.dart';
import 'package:remoteward/features/user_details/presentation/bloc/user_details_bloc.dart';

void main() {
  group('UserDetailsBloc', () {
    test('invalid submit shows errors and does not touch the draft', () async {
      final flow = FeedbackFlowCubit();
      final bloc = UserDetailsBloc(flow);
      bloc.add(const UserDetailsSubmitted());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.status, UserDetailsStatus.editing);
      expect(bloc.state.nameError, isNotNull);
      expect(bloc.state.emailError, isNotNull);
      expect(bloc.state.phoneError, isNotNull);
      expect(flow.state.name, isEmpty);
      await bloc.close();
    });

    test('valid submit stores details in the flow', () async {
      final flow = FeedbackFlowCubit();
      final bloc = UserDetailsBloc(flow)
        ..add(const UserDetailsChanged(UserField.name, ' Jane Cooper '))
        ..add(const UserDetailsChanged(UserField.email, 'jane@example.com'))
        ..add(const UserDetailsChanged(UserField.phone, '+1 555 010 0199'))
        ..add(const UserDetailsSubmitted());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.status, UserDetailsStatus.valid);
      expect(flow.state.name, 'Jane Cooper');
      expect(flow.state.email, 'jane@example.com');
      await bloc.close();
    });

    test('restores values from the flow (Back navigation)', () async {
      final flow = FeedbackFlowCubit()
        ..saveUserDetails(name: 'A B', email: 'a@b.co', phone: '1234567');
      final bloc = UserDetailsBloc(flow);
      expect(bloc.state.name, 'A B');
      await bloc.close();
    });
  });

  group('BugDescriptionBloc', () {
    blocTest<BugDescriptionBloc, BugDescriptionState>(
      'empty submit shows an error and does not proceed',
      build: () => BugDescriptionBloc(FeedbackFlowCubit()),
      act: (b) => b.add(const BugDescriptionSubmitted()),
      expect: () => [const BugDescriptionState(showError: true)],
    );

    test('typing persists to the flow; submit proceeds', () async {
      final flow = FeedbackFlowCubit();
      final bloc = BugDescriptionBloc(flow)
        ..add(const BugDescriptionChanged('It broke'))
        ..add(const BugDescriptionSubmitted());
      await Future<void>.delayed(Duration.zero);
      expect(flow.state.bugDescription, 'It broke');
      expect(bloc.state.proceed, isTrue);
      await bloc.close();
    });
  });

  test('flow reset issues a new submission id and clears the draft', () {
    final flow = FeedbackFlowCubit()..saveBugDescription('x');
    final id = flow.state.submissionId;
    flow.reset();
    expect(flow.state.submissionId, isNot(id));
    expect(flow.state.bugDescription, isEmpty);
  });
}
