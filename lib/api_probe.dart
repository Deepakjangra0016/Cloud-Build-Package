import 'dart:convert';
import 'package:http/http.dart' as http;
class ProbeResult {
  final int fields, instruments; final String title;
  const ProbeResult(this.fields,this.instruments,this.title);
}
// Read-only, explicit staging metadata check. No record access or token storage.
Future<ProbeResult> probe(String endpoint,String token) async {
  final uri=Uri.tryParse(endpoint.trim());
  if(uri==null||uri.scheme!='https'||uri.host.isEmpty||uri.userInfo.isNotEmpty||uri.hasQuery||uri.hasFragment) throw const FormatException('Enter a valid HTTPS REDCap API endpoint without query or fragment.');
  if(token.trim().isEmpty) throw const FormatException('Enter a staging project API token.');
  final client=http.Client();
  Future<dynamic> call(String content) async {
    final request=http.Request('POST',uri)..followRedirects=false..bodyFields={'token':token.trim(),'content':content,'format':'json','returnFormat':'json'};
    final response=await client.send(request).timeout(const Duration(seconds:20));
    if(response.statusCode!=200) throw StateError('API request failed (HTTP ${response.statusCode}).');
    final bytes=await response.stream.toBytes().timeout(const Duration(seconds:20));
    final data=jsonDecode(utf8.decode(bytes));
    if(data is Map&&data.containsKey('error')) throw StateError('REDCap rejected the request. Check token and rights.');
    return data;
  }
  try {
    final info=await call('project'); final metadata=await call('metadata');
    if(info is! Map||metadata is! List||metadata.any((m)=>m is! Map)) throw const FormatException('Unexpected API response.');
    return ProbeResult(metadata.length,metadata.map((m)=>(m as Map)['form_name']).whereType<String>().toSet().length,(info['project_title']??'Staging project').toString());
  } finally { client.close(); }
}
