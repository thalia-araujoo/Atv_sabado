import 'package:flutter/material.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Regressão Linear',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Regressão Linear'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late Interpreter _interpreter;
  bool _isLoaded = false;

  double _sliderValue = 0.0;
  double? predictResult = 0.0;

  Future<void> loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset(
        'assets/models/linear_regression.tflite',
      );
      _isLoaded = true;
      // print("Modelo carregado com sucesso!");
    } catch (e) {
      // print("Erro ao carregar o modelo: $e");
    }
  }

  Future<double> predict(double inputValue) async {
    if (!_isLoaded) {
      await loadModel();
    }

    try {
      // shape (1,1)
      var input = [
        [inputValue]
      ];
      var output = List.filled(1 * 1, 0.0).reshape([1, 1]);
      _interpreter.run(input, output);
      return output[0][0];
    } catch (e) {
      // print('Erro na predição: $e');
      return 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        title: Text(widget.title),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Escolha um valor para a regressão linear',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Card(
                elevation: 0,
                color: Colors.deepPurple.shade50,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 24,
                    horizontal: 16,
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Input value: ${_sliderValue.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Slider(
                        value: _sliderValue,
                        min: 0,
                        max: 100, // ajuste o range conforme precisar
                        divisions: 100,
                        label: _sliderValue.toStringAsFixed(1),
                        onChanged: (value) {
                          setState(() {
                            _sliderValue = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () async {
                  final result = await predict(_sliderValue);
                  setState(() {
                    predictResult = result;
                  });
                },
                child: const Text('Estimar valor'),
              ),
              const SizedBox(height: 24),
              Card(
                color: Colors.deepPurple.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Resultado da Regressão: '
                        '${predictResult?.toStringAsFixed(2) ?? '--'}',
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
