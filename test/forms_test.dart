import 'package:flutter_test/flutter_test.dart';
import 'package:redcap_mobile_prototype/forms.dart';
void main(){
  test('simple branching and nested visibility',(){
    final f=projects.first.fields;
    expect(visibility(f,{'screened':'0','referral':'1'})['reason'],false);
    expect(visibility(f,{'screened':'1','referral':'1'})['reason'],true);
    expect(visibility(f,{'screened':'1','referral':'0'})['reason'],false);
    expect(visibility(f,{})['referral'],false);
  });
  test('unsupported expressions fail closed',(){
    expect(()=>visibility([const FieldDef('x','X','text',logic:'[y]=1 and [z]=1')],{}),throwsUnsupportedError);
  });
  test('cyclic and missing references fail closed',(){
    expect(()=>visibility([const FieldDef('x','X','text',logic:'[x]=1')],{}),throwsUnsupportedError);
    expect(()=>visibility([const FieldDef('x','X','text',logic:'[y]=1')],{}),throwsUnsupportedError);
  });
  test('metadata raw choice parsing',(){
    final field=FieldDef.fromJson({'field_name':'status','field_label':'Status','field_type':'radio','select_choices_or_calculations':'0, No | 1, Yes','required_field':'y'});
    expect(field.choices,{'0':'No','1':'Yes'});expect(field.required,true);
  });
}
