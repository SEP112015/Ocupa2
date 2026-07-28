import 'dart:convert';
import 'package:ocupa2_app/core/constants/api_constants.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:ocupa2_app/core/network/api_client.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isLoading = false;
  String _result = 'Presiona el botón para probar la conexión.';

  Future<void> _testApiConnection() async {
    setState(() {
      _isLoading = true;
      _result = 'Conectando con Ocupa2...';
    });

    try {
      final response = await ApiClient.instance.dio.get(ApiConstants.apiRoot);

      final formattedResponse = const JsonEncoder.withIndent(
        '  ',
      ).convert(response.data);

      if (!mounted) return;

      setState(() {
        _result = formattedResponse;
      });
    } on DioException catch (error) {
      if (!mounted) return;

      final responseData = error.response?.data;
      final message =
          responseData?.toString() ??
          error.message ??
          'No se pudo conectar con la API.';

      setState(() {
        _result = 'Error de conexión:\n$message';
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _result = 'Error inesperado:\n$error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Ocupa2')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Icon(
              Icons.work_outline_rounded,
              size: 80,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 20),
            Text(
              'Trabajos temporales cerca de ti',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'Publica trabajos, encuentra oportunidades y conecta '
              'con otros estudiantes.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _testApiConnection,
              icon: _isLoading
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_done_outlined),
              label: Text(_isLoading ? 'Conectando...' : 'Probar conexión API'),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: SelectableText(
                _result,
                style: const TextStyle(fontFamily: 'monospace'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
