import 'dart:isolate';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'tflite_runtime.dart';
class WorkerClassifier {
  final _replies= ReceivePort();
  late final _inbox =_replies.asBroadcastStream();
  late final SendPort _toWorker;
  Future<void> load() async{
    final model = await rootBundle.load('assets/models/mobilenet_v2_float.tflite');
    final labels =(await rootBundle.loadString('assets/models/labels.txt')).split('\n');
    final modelBytes = TransferableTypedData.fromList([model.buffer.asUint8List(model.offsetInBytes,model.lengthInBytes)]);
    await Isolate.spawn(_worker, [_replies.sendPort,modelBytes,labels],debugName: 'tfliter-worker');
    _toWorker = await _inbox.first;
  }
  Future<void> classify(Uint8List photo) async{
    _toWorker.send(TransferableTypedData.fromList([photo]));
    return await _inbox.first;
  }
  void close()=>_toWorker.send(null);

  static void _worker(List init){
    final replyTo = init[0] as SendPort;
    final interperter= createInterpreter((init[1] as TransferableTypedData).materialize().asUint8List());
    final labels = List<String>.from(init[2]);
    final inbox = ReceivePort();
    replyTo.send(inbox.sendPort);
    inbox.listen((m){
      if(m==null){
        interperter.close();
        inbox.close();
        return;
      }
      try{
        final photo = (m as TransferableTypedData).materialize().asUint8List();
        replyTo.send(classifyBytes(interperter, labels, photo));
      }catch(e){
        replyTo.send('error:$e');
      }
    });
  }
}