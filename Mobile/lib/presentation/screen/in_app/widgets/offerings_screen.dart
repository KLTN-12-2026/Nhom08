import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/config/themes/app_colors.dart';
import '../../../bloc/in_app/in_app_bloc.dart';
import '../../../bloc/in_app/in_app_state.dart';
import 'features_list.dart';
import 'hero_section.dart';
import 'payment_screen.dart';

class OfferingsScreen extends StatefulWidget {
  final Widget Function(BuildContext, ProPackage) buildPackageCard;
  final Widget Function() buildSubscriptionTerms;
  final Widget footerLinks;

  const OfferingsScreen({
    super.key,
    required this.buildPackageCard,
    required this.buildSubscriptionTerms,
    required this.footerLinks,
  });

  @override
  State<OfferingsScreen> createState() => _OfferingsScreenState();
}

class _OfferingsScreenState extends State<OfferingsScreen> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Hero Section
          const HeroSection(),

          // Main Content
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Features List describing packages
                const FeaturesList(),
                const SizedBox(height: 32),

                // "Nâng cấp ngay" Button transitioning to Checkout
                BlocBuilder<InAppBloc, InAppState>(
                  builder: (context, state) {
                    List<ProPackage> packages = [];
                    if (state is InAppContentLoaded) {
                      packages = state.packages;
                    } else if (state is InAppLoaded) {
                      packages = state.packages;
                    }

                    return Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFB74D), Color(0xFFFF8A65)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF8A65).withOpacity(0.3),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BlocProvider.value(
                                value: context.read<InAppBloc>(),
                                child: PaymentScreen(packages: packages),
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          shadowColor: Colors.transparent,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.workspace_premium_rounded, size: 20),
                            SizedBox(width: 10),
                            Text(
                              'Nâng cấp ngay',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                // Subscription Terms
                widget.buildSubscriptionTerms(),
                const SizedBox(height: 16),

                // Footer Links
                widget.footerLinks,
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
