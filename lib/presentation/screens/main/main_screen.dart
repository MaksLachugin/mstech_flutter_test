import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/subscription/subscription_bloc.dart';
import '../../bloc/subscription/subscription_event.dart';
import '../../bloc/subscription/subscription_state.dart';
import '../../widgets/subscription_card.dart';
import '../../widgets/custom_button.dart';
import '../paywall/paywall_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Главная'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              // Можно добавить экран настроек в будущем
            },
          ),
        ],
      ),
      body: BlocBuilder<SubscriptionBloc, SubscriptionState>(
        builder: (context, state) {
          if (state is SubscriptionLoaded) {
            return RefreshIndicator(
              onRefresh: () async {
                context.read<SubscriptionBloc>().add(const LoadSubscriptionStatus());
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SubscriptionCard(subscription: state.subscription),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: CustomButton(
                        text: state.subscription.isActive
                            ? 'Изменить подписку'
                            : 'Оформить подписку',
                        onPressed: () async {
                          final result = await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const PaywallScreen(),
                            ),
                          );
                          if (result == true) {
                            context.read<SubscriptionBloc>().add(
                                  const LoadSubscriptionStatus(),
                                );
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Контент',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildContentCard(
                      context,
                      Icons.article,
                      'Статья 1',
                      'Интересная статья о технологиях и инновациях',
                      Colors.blue,
                    ),
                    _buildContentCard(
                      context,
                      Icons.video_library,
                      'Видео 1',
                      'Познавательное видео о разработке приложений',
                      Colors.purple,
                    ),
                    _buildContentCard(
                      context,
                      Icons.podcasts,
                      'Подкаст 1',
                      'Увлекательный подкаст о программировании',
                      Colors.orange,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          } else if (state is SubscriptionInitial) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          } else {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Ошибка загрузки',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  if (state is SubscriptionError)
                    Text(
                      state.message,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      context.read<SubscriptionBloc>().add(
                            const LoadSubscriptionStatus(),
                          );
                    },
                    child: const Text('Повторить'),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildContentCard(
    BuildContext context,
    IconData icon,
    String title,
    String description,
    Color color,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: color,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(description),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          // Можно добавить навигацию к деталям контента
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Открыть $title'),
            ),
          );
        },
      ),
    );
  }
}
