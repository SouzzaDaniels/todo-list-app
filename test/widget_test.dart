import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_list_app/main.dart'; // Garanta que o caminho está correto

void main() {
  testWidgets('Deve renderizar a HomePage com o título e estado vazio', (
    WidgetTester tester,
  ) async {
    // 1. Carrega o seu aplicativo real (TodoApp)
    await tester.pumpWidget(const TodoApp());

    // 2. Verifica se o título "Minhas Tarefas" aparece na AppBar
    expect(find.text('Minhas Tarefas'), findsOneWidget);

    // 3. Verifica se o texto de quando não há tarefas está na tela
    expect(find.text('Nenhuma tarefa encontrada'), findsOneWidget);

    // 4. Verifica se o botão flutuante de adicionar (+) existe
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
