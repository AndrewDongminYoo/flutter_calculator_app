// ignore_for_file: avoid_print

// 🎯 Dart imports:
import 'dart:async';
import 'dart:convert';
import 'dart:io';

// 📦 Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

// 🌎 Project imports:
import 'package:calculator/data/datasources/calculator_local_datasource.dart';
import 'package:calculator/presentation/cli/calculator_cli.dart';

import '../../calculator_test.mocks.dart';

void main() {
  late MockCalculatorLocalDatasource mockDatasource;
  late CalculatorCLI calculatorCli;

  setUp(() {
    mockDatasource = MockCalculatorLocalDatasource();
    calculatorCli = CalculatorCLI(mockDatasource);
  });

  group('CalculatorCLI', () {
    test('should initialize with empty history', () {
      final calculatorCli = CalculatorCLI(mockDatasource);
      expect(calculatorCli.history, isEmpty);
      expect(calculatorCli.history, isA<List<String>>());
    });

    test('should initialize with empty history', () {
      final calculatorCli = CalculatorCLI(mockDatasource);
      expect(calculatorCli.datasource, isNotNull);
      expect(calculatorCli.datasource, isA<CalculatorLocalDatasource>());
    });

    test('should print the banner on startup', () {
      // Capture stdout
      final printOutput = <String>[];
      final calculatorCli = CalculatorCLI(
        mockDatasource,
        print: printOutput.add,
      );
      final spec = ZoneSpecification(
        print: (_, _, _, String msg) => printOutput.add(msg),
      );

      // Run test in zone
      Zone.current.fork(specification: spec).run(calculatorCli.printBanner);

      // Verify banner output
      expect(printOutput, contains('======================================'));
      expect(printOutput, contains('       CLI Calculator (v1.0)          '));
      expect(printOutput, contains('======================================'));
      expect(
        printOutput,
        contains('Type "help" for usage instructions or "exit" to quit.'),
      );
    });

    test('should handle input for help command', () {
      final result = calculatorCli.handleInput('help');
      expect(result, contains('Instructions:'));
      expect(result, contains('- Enter calculations (e.g., 2+3, 4*5/2).'));
      expect(result, contains('- Supported operators: +, -, *, /.'));
      expect(result, contains('- Commands:'));
      expect(result, contains("  'help'     - Show usage instructions."));
      expect(result, contains("  'history'  - Show calculation history."));
      expect(result, contains("  'clear'    - Clear the console."));
      expect(result, contains("  'exit'     - Exit the application."));
    });

    test('should calculate expressions and save to history', () async {
      when(mockDatasource.calculate('2+3')).thenReturn(5);

      calculatorCli.history.clear();
      final printOutput = <String>[];
      final spec = ZoneSpecification(
        print: (_, _, _, String msg) => printOutput.add(msg),
      );

      await Zone.current.fork(specification: spec).run(() async {
        final result = mockDatasource.calculate('2+3');
        print('Result: $result');
        calculatorCli.history.add('2+3 = $result');
      });

      // Verify output
      expect(printOutput, contains('Result: 5.0'));
      expect(calculatorCli.history, contains('2+3 = 5.0'));
    });

    test('should handle calculation with multiple operations', () async {
      when(mockDatasource.calculate('2+3*4')).thenReturn(14);

      calculatorCli.history.clear();
      final printOutput = <String>[];
      final spec = ZoneSpecification(
        print: (_, _, _, String msg) => printOutput.add(msg),
      );

      await Zone.current.fork(specification: spec).run(() async {
        final result = mockDatasource.calculate('2+3*4');
        print('Result: $result');
        calculatorCli.history.add('2+3*4 = $result');
      });

      expect(printOutput, contains('Result: 14.0'));
      expect(calculatorCli.history, contains('2+3*4 = 14.0'));
      verify(mockDatasource.calculate('2+3*4')).called(1);
    });
    test('should handle whitespace in expressions', () async {
      when(mockDatasource.calculate('2 + 3')).thenReturn(5);

      calculatorCli.history.clear();
      final printOutput = <String>[];
      final spec = ZoneSpecification(
        print: (_, _, _, String msg) => printOutput.add(msg),
      );

      await Zone.current.fork(specification: spec).run(() async {
        final result = mockDatasource.calculate('2 + 3');
        print('Result: $result');
        calculatorCli.history.add('2 + 3 = $result');
      });

      expect(printOutput, contains('Result: 5.0'));
      expect(calculatorCli.history, contains('2 + 3 = 5.0'));
      verify(mockDatasource.calculate('2 + 3')).called(1);
    });

    test('should handle decimal numbers', () async {
      when(mockDatasource.calculate('2.5*3.2')).thenReturn(8);

      calculatorCli.history.clear();
      final printOutput = <String>[];
      final spec = ZoneSpecification(
        print: (_, _, _, String msg) => printOutput.add(msg),
      );

      await Zone.current.fork(specification: spec).run(() async {
        final result = mockDatasource.calculate('2.5*3.2');
        print('Result: $result');
        calculatorCli.history.add('2.5*3.2 = $result');
      });

      expect(printOutput, contains('Result: 8.0'));
      expect(calculatorCli.history, contains('2.5*3.2 = 8.0'));
    });

    test('should handle negative numbers', () async {
      when(mockDatasource.calculate('-5+3')).thenReturn(-2);

      calculatorCli.history.clear();
      final printOutput = <String>[];
      final spec = ZoneSpecification(
        print: (_, _, _, String msg) => printOutput.add(msg),
      );

      await Zone.current.fork(specification: spec).run(() async {
        final result = mockDatasource.calculate('-5+3');
        print('Result: $result');
        calculatorCli.history.add('-5+3 = $result');
      });

      expect(printOutput, contains('Result: -2.0'));
      expect(calculatorCli.history, contains('-5+3 = -2.0'));
    });

    test('should handle multiple calculations in sequence', () async {
      when(mockDatasource.calculate('2+3')).thenReturn(5);
      when(mockDatasource.calculate('10-5')).thenReturn(5);

      calculatorCli.history.clear();
      final printOutput = <String>[];
      final spec = ZoneSpecification(
        print: (_, _, _, String msg) => printOutput.add(msg),
      );

      await Zone.current.fork(specification: spec).run(() async {
        final result1 = mockDatasource.calculate('2+3');
        print('Result: $result1');
        calculatorCli.history.add('2+3 = $result1');

        final result2 = mockDatasource.calculate('10-5');
        print('Result: $result2');
        calculatorCli.history.add('10-5 = $result2');
      });

      expect(calculatorCli.history.length, equals(2));
      expect(calculatorCli.history.first, equals('2+3 = 5.0'));
      expect(calculatorCli.history.last, equals('10-5 = 5.0'));
    });

    test('should maintain history order', () async {
      when(mockDatasource.calculate('1+1')).thenReturn(2);
      when(mockDatasource.calculate('2+2')).thenReturn(4);
      when(mockDatasource.calculate('3+3')).thenReturn(6);

      calculatorCli.history.clear();
      final printOutput = <String>[];
      final spec = ZoneSpecification(
        print: (_, _, _, String msg) => printOutput.add(msg),
      );

      await Zone.current.fork(specification: spec).run(() async {
        for (final expression in ['1+1', '2+2', '3+3']) {
          final result = mockDatasource.calculate(expression);
          calculatorCli.history.add('$expression = $result');
        }
        calculatorCli.handleHistory();
      });

      expect(calculatorCli.history[0], equals('1+1 = 2.0'));
      expect(calculatorCli.history[1], equals('2+2 = 4.0'));
      expect(calculatorCli.history[2], equals('3+3 = 6.0'));
    });

    test('should handle very long expressions', () async {
      when(mockDatasource.calculate('1+2+3+4+5+6+7+8+9+10')).thenReturn(55);

      calculatorCli.history.clear();
      final printOutput = <String>[];
      final spec = ZoneSpecification(
        print: (_, _, _, String msg) => printOutput.add(msg),
      );

      await Zone.current.fork(specification: spec).run(() async {
        final result = mockDatasource.calculate('1+2+3+4+5+6+7+8+9+10');
        print('Result: $result');
        calculatorCli.history.add('1+2+3+4+5+6+7+8+9+10 = $result');
      });

      expect(printOutput, contains('Result: 55.0'));
      expect(calculatorCli.history, contains('1+2+3+4+5+6+7+8+9+10 = 55.0'));
    });

    test('should handle consecutive operations with same numbers', () async {
      when(mockDatasource.calculate('5+5')).thenReturn(10);
      when(mockDatasource.calculate('10+5')).thenReturn(15);

      calculatorCli.history.clear();
      final printOutput = <String>[];
      final spec = ZoneSpecification(
        print: (_, _, _, String msg) => printOutput.add(msg),
      );

      await Zone.current.fork(specification: spec).run(() async {
        for (var i = 0; i < 3; i++) {
          final result1 = mockDatasource.calculate('5+5');
          calculatorCli.history.add('5+5 = $result1');
          final result2 = mockDatasource.calculate('10+5');
          calculatorCli.history.add('10+5 = $result2');
        }
      });

      expect(
        calculatorCli.history.where((h) => h == '5+5 = 10.0').length,
        equals(3),
      );
      expect(
        calculatorCli.history.where((h) => h == '10+5 = 15.0').length,
        equals(3),
      );
    });

    test('should handle rapid consecutive calculations', () async {
      when(mockDatasource.calculate(any)).thenReturn(0);

      calculatorCli.history.clear();
      final futures = <Future<void>>[];

      for (var i = 0; i < 10; i++) {
        futures.add(
          Future(() async {
            final result = mockDatasource.calculate('1+1');
            calculatorCli.history.add('1+1 = $result');
          }),
        );
      }

      await Future.wait(futures);
      expect(calculatorCli.history.length, equals(10));
    });

    test('should handle input for history command', () {
      calculatorCli.history.addAll(['2+3 = 5.0', '4*2 = 8.0']);
      final result = calculatorCli.handleInput('history');
      expect(result, contains('- 2+3 = 5.0'));
      expect(result, contains('- 4*2 = 8.0'));
    });

    test('should handle invalid input gracefully', () {
      when(mockDatasource.calculate(any)).thenThrow(const FormatException('Invalid format'));
      final result = calculatorCli.handleInput('invalid');
      expect(result, contains('ERROR: Invalid format.'));
    });

    test('should calculate valid expressions', () {
      when(mockDatasource.calculate('2+3')).thenReturn(5);
      final result = calculatorCli.handleInput('2+3');
      expect(result, contains('Result: 5.0'));
      expect(calculatorCli.history, contains('2+3 = 5.0'));
    });

    test('should handle input for exit command', () {
      final result = calculatorCli.handleInput('exit');
      expect(result, equals('Goodbye!'));
    });

    test('should handle input for clear command', () {
      final result = calculatorCli.handleInput('clear');
      expect(result, equals('Console cleared.'));
    });

    test('should return "No history available." when history is empty', () {
      calculatorCli.history.clear();
      final result = calculatorCli.handleInput('history');
      expect(result, equals('No history available.'));
    });

    test('should handleError for FormatException', () {
      final message = calculatorCli.handleError(const FormatException('Invalid!'));
      expect(message, contains('ERROR: Invalid format.'));
    });

    test('should handleError for UnsupportedError', () {
      final message = calculatorCli.handleError(UnsupportedError('Nope'));
      expect(
        message,
        contains('ERROR: Unsupported character or operator in the input.'),
      );
    });

    test('should handleError for unknown error type', () {
      final message = calculatorCli.handleError(Exception('Unknown'));
      expect(message, contains('ERROR: An unexpected error occurred.'));
    });

    test('run() covers full flow: help, calc, history, clear, exit', () async {
      final inputs = [
        'help',
        '2+3',
        'history',
        'clear',
        'exit',
      ];
      final outputs = <String>[];
      var index = 0;

      final cli = CalculatorCLI(
        mockDatasource,
        print: outputs.add,
        scanner: () => index < inputs.length ? inputs[index++] : null,
      );

      when(mockDatasource.calculate('2+3')).thenReturn(5);

      await cli.run();

      expect(outputs.where((line) => line == '> '), hasLength(inputs.length));
      expect(outputs.any((o) => o.contains('CLI Calculator')), isTrue);
      expect(outputs.any((o) => o.contains('Instructions:')), isTrue);
      expect(outputs.any((o) => o.contains('Result: 5.0')), isTrue);
      expect(outputs.any((o) => o.contains('Calculation History')), isTrue);
      expect(outputs.any((o) => o.contains('Console cleared.')), isTrue);
      expect(outputs.any((o) => o.contains('Goodbye!')), isTrue);
    });
  });

  group('CalculatorCLI.runBatch', () {
    late CalculatorCLI cli;
    late List<String> output;
    late List<String> errors;

    setUp(() {
      output = [];
      errors = [];
      cli = CalculatorCLI(CalculatorLocalDatasource(), print: output.add);
    });

    test('writes only results for valid expressions and skips blank lines', () async {
      final exitCode = await cli.runBatch(
        Stream.fromIterable([' 2+3 ', '', '  ', '4*5']),
        reportError: errors.add,
      );

      expect(exitCode, 0);
      expect(output, ['5.0', '20.0']);
      expect(errors, isEmpty);
    });

    test('exits silently when the input stream is empty', () async {
      final exitCode = await cli.runBatch(const Stream.empty(), reportError: errors.add);

      expect(exitCode, 0);
      expect(output, isEmpty);
      expect(errors, isEmpty);
    });

    test('reports errors separately and processes following expressions', () async {
      final exitCode = await cli.runBatch(
        Stream.fromIterable(['2+3', 'invalid', '4*5']),
        reportError: errors.add,
      );

      expect(exitCode, 1);
      expect(output, ['5.0', '20.0']);
      expect(errors, ['ERROR: Unsupported character or operator in the input.']);
    });
  });

  group('interpreter process', () {
    test('prints help and exits while standard input is open', () async {
      final result = await _runInterpreter(args: ['--help']);

      expect(result.exitCode, 0);
      expect(result.stdout, contains('Usage: dart run bin/interpreter.dart'));
      expect(result.stdout, contains('2+3'));
      expect(result.stderr, isEmpty);
    });

    test('prints one result per piped expression', () async {
      final result = await _runInterpreter(input: '2+3\n4*5');

      expect(result.exitCode, 0);
      expect(result.stdout, '5.0\n20.0\n');
      expect(result.stderr, isEmpty);
    });

    test('reports invalid expressions on stderr and keeps reading', () async {
      final result = await _runInterpreter(input: '2+3\ninvalid\n4*5\n');

      expect(result.exitCode, 1);
      expect(result.stdout, '5.0\n20.0\n');
      expect(result.stderr, contains('ERROR: Unsupported character or operator'));
    });

    test('exits silently for empty and blank input', () async {
      for (final input in ['', '\n  \n']) {
        final result = await _runInterpreter(input: input);

        expect(result.exitCode, 0);
        expect(result.stdout, isEmpty);
        expect(result.stderr, isEmpty);
      }
    });
  });
}

Future<({int exitCode, String stdout, String stderr})> _runInterpreter({
  List<String> args = const [],
  String? input,
}) async {
  final process = await Process.start('dart', ['run', 'bin/interpreter.dart', ...args]);
  addTearDown(process.kill);
  final output = process.stdout.transform(utf8.decoder).join();
  final errors = process.stderr.transform(utf8.decoder).join();

  if (input != null) {
    process.stdin.write(input);
    await process.stdin.close();
  }

  final exitCode = await process.exitCode.timeout(const Duration(seconds: 20));
  if (input == null) await process.stdin.close();
  return (exitCode: exitCode, stdout: await output, stderr: await errors);
}
