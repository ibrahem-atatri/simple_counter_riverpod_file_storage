import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(ProviderScope(child: MyApp()));
}


class FileStorage {

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> get _localFile async {
    final filePath = await _localPath;
    return File('$filePath/counter.txt');
  }

  void writeCounter (int counter) async {
    File counterFile = await _localFile;
     await counterFile.writeAsString('$counter');
  }

  Future<int> readCounter () async{
    File counterFile = await _localFile;
    try {
      return int.parse(await counterFile.readAsString());
    } catch (error) {
      return 0;
    }
  }
}




final CounterProvider = StateNotifierProvider<Counter,int>((ref) {
  return Counter();
},);

class Counter extends StateNotifier<int> {
  Counter():super(0);
  int _counter = 0;

  void getCounter() async {

    _counter = await FileStorage().readCounter();
    state = _counter;
  }

  void incCounter() async {
_counter = await FileStorage().readCounter();

    _counter +=1 ;
    FileStorage().writeCounter(_counter);
    state = _counter;
  }

  void clearCounter() async {
    _counter = 0 ;
     FileStorage().writeCounter(_counter);
    state = _counter;
  }
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  MyAppState createState() => MyAppState();
}

class MyAppState extends ConsumerState<MyApp> {
@override
void initState() {
    // TODO: implement initState
    super.initState();
    ref.read(CounterProvider.notifier).getCounter();
  }
  @override
  Widget build(BuildContext context) {
    final counter = ref.watch(CounterProvider);
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('$counter'),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      ref.read(CounterProvider.notifier).incCounter();
                    },
                    child: Text('inc'),
                  ),
                  SizedBox(width: 20),
                  ElevatedButton(
                    onPressed: () {
                      ref.read(CounterProvider.notifier).clearCounter();
                    },
                    child: Text('clear'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

