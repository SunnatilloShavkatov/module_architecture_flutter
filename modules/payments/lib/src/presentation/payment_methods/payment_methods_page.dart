import 'package:components/components.dart';
import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:navigation/navigation.dart';
import 'package:payments/src/domain/entities/payment_method_entity.dart';
import 'package:payments/src/presentation/payment_methods/bloc/payment_methods_bloc.dart';

class PaymentMethodsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => BlocConsumer<PaymentMethodsBloc, PaymentMethodsState>(
    buildWhen: (prev, curr) => prev != curr,
    listenWhen: (prev, curr) => curr is DeletePaymentMethodSuccessState || curr is PaymentMethodsFailureState,
    listener: (context, state) {
      if (state is PaymentMethodsFailureState) {
        showErrorMessage(context, message: state.message);
      } else if (state is DeletePaymentMethodSuccessState) {
        showSuccessMessage(context, message: context.l10n.cardDeletedSuccess);
      }
    },
    builder: (context, state) => Scaffold(
      appBar: AppBar(title: Text(context.l10n.paymentMethodsTitle)),
      body: SafeAreaWithMinimum(
        minimum: Dimensions.kPaddingAll16,
        child: switch (state) {
          PaymentMethodsInitialState() ||
          PaymentMethodsLoadingState() => const Center(child: CircularProgressIndicator.adaptive()),
          PaymentMethodsFailureState() => _PaymentsFailureView(message: state.message),
          PaymentMethodsLoadedState(:final paymentMethods) ||
          AddPaymentMethodSuccessState(:final paymentMethods) ||
          DeletePaymentMethodSuccessState(
            :final paymentMethods,
          ) => _PaymentsContentView(paymentMethods: paymentMethods),
        },
      ),
      bottomNavigationBar: SafeAreaWithMinimum(
        minimum: Dimensions.kPaddingAll16,
        child: CustomLoadingButton(
          onPressed: () async {
            final result = await context.pushNamed(Routes.addCard);
            if (result is bool && result && context.mounted) {
              context.read<PaymentMethodsBloc>().add(const GetPaymentMethodsEvent());
            }
          },
          child: Text(context.l10n.addNewCard),
        ),
      ),
    ),
  );
}

final class _PaymentsFailureView extends StatelessWidget {
  const new({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      message,
      style: context.textTheme.bodyMedium?.copyWith(color: context.colorScheme.error),
      textAlign: TextAlign.center,
    ),
  );
}

final class _PaymentsContentView extends StatelessWidget {
  const new({required this.paymentMethods});

  final List<PaymentMethodEntity> paymentMethods;

  @override
  Widget build(BuildContext context) {
    if (paymentMethods.isEmpty) {
      return Center(child: Text(context.l10n.noPaymentMethods));
    }
    return ListView.separated(
      itemCount: paymentMethods.length,
      separatorBuilder: (_, _) => Dimensions.kGap12,
      itemBuilder: (_, index) {
        final method = paymentMethods[index];
        return Container(
          padding: Dimensions.kPaddingAll12,
          decoration: BoxDecoration(
            borderRadius: Dimensions.kBorderRadius12,
            border: Border.all(color: context.color.primary.withValues(alpha: 0.15)),
          ),
          child: Row(
            children: [
              const Icon(Icons.credit_card),
              Dimensions.kGap12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${method.cardBrand} ending in ${method.cardLast4}',
                      style: context.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text('${context.l10n.expiresLabel} ${method.expiryDate}', style: context.textTheme.bodySmall),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  context.read<PaymentMethodsBloc>().add(DeletePaymentMethodEvent(id: method.id));
                },
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        );
      },
    );
  }
}
