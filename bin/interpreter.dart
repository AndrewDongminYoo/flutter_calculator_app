#!/usr/bin/env dart

// 🎯 Dart imports:
import 'dart:convert';
import 'dart:io';

// 🌎 Project imports:
import 'package:calculator/data/datasources/calculator_local_datasource.dart';
import 'package:calculator/presentation/cli/calculator_cli.dart';

const _usage = r'''
Usage: dart run bin/interpreter.dart [--help]

Run without arguments in a terminal to start the interactive calculator.
Pipe one expression per line to print the results.

Examples:
  dart run bin/interpreter.dart
  printf '2+3\n4*5\n' | dart run bin/interpreter.dart
''';

Future<void> main(List<String> args) async {
  if (args.contains('--help') || args.contains('-h')) {
    stdout.write(_usage);
    return;
  }
  if (args.isNotEmpty) {
    stderr.writeln('Unexpected arguments: ${args.join(' ')}');
    stderr.write(_usage);
    exitCode = 64;
    return;
  }

  final calculatorCLI = CalculatorCLI(CalculatorLocalDatasource(), print: stdout.writeln);
  if (stdin.hasTerminal) {
    await calculatorCLI.run(writePrompt: stdout.write);
    return;
  }

  exitCode = await calculatorCLI.runBatch(
    stdin.transform(systemEncoding.decoder).transform(const LineSplitter()),
    reportError: stderr.writeln,
  );
}
