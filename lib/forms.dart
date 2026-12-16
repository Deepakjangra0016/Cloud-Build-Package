// Original, deliberately restricted interpreter for synthetic demo metadata.
class FieldDef {
  final String name, label, type, logic, note;
  final bool required;
  final Map<String,String> choices;
  const FieldDef(this.name,this.label,this.type,{this.logic='',this.note='',this.required=false,this.choices=const {}});
  factory FieldDef.fromJson(Map<String,dynamic> m) {
    final choices = <String,String>{};
    for(final option in (m['select_choices_or_calculations']??'').toString().split('|')) {
      final comma=option.indexOf(',');
      if(comma>=0) choices[option.substring(0,comma).trim()]=option.substring(comma+1).trim();
    }
    return FieldDef(m['field_name'].toString(),m['field_label'].toString(),m['field_type'].toString(),logic:(m['branching_logic']??'').toString(),required:m['required_field']=='y',note:(m['field_note']??'').toString(),choices:choices);
  }
  static final _condition=RegExp(r'''^\[([a-zA-Z][a-zA-Z0-9_]*)\]\s*(=|<>|!=)\s*(?:'([^']*)'|"([^"]*)"|(-?\d+(?:\.\d+)?))$''');
  bool get supported => ['text','notes','radio','dropdown','yesno','truefalse'].contains(type) && (logic.isEmpty||_condition.hasMatch(logic.trim()));
  bool visible(Map<String,String> values) {
    if(logic.isEmpty) return true;
    final m=_condition.firstMatch(logic.trim());
    if(m==null) throw UnsupportedError('Unsupported branching expression');
    final actual=values[m[1]]??'';
    final wanted=m[3]??m[4]??m[5]??'';
    return m[2]=='='?actual==wanted:actual!=wanted;
  }
}
class ProjectDef {
  final String id,title,description;
  final List<FieldDef> fields;
  const ProjectDef(this.id,this.title,this.description,this.fields);
}
const projects=<ProjectDef>[
  ProjectDef('screen','Screening demonstration','Child development • synthetic data',[
    FieldDef('alias','Participant alias','text',required:true,note:'Use invented identifiers only.'),
    FieldDef('age','Age band','dropdown',required:true,choices:{'1':'0–18 months','2':'18–36 months','3':'36–72 months'}),
    FieldDef('screened','Screening completed?','yesno',required:true),
    FieldDef('referral','Referral required?','yesno',logic:"[screened] = '1'",required:true),
    FieldDef('reason','Referral notes','notes',logic:"[referral] = '1'"),
  ]),
  ProjectDef('visit','Follow-up demonstration','Field visit • synthetic data',[
    FieldDef('alias','Participant alias','text',required:true),
    FieldDef('visit','Visit completed?','yesno',required:true),
    FieldDef('outcome','Visit outcome','radio',logic:"[visit] = '1'",required:true,choices:{'1':'Completed','2':'Needs follow-up'}),
    FieldDef('notes','Notes','notes'),
  ]),
];
// A field is visible only if its controlling field is also visible. Retained
// hidden values are excluded from the active context; cycles fail closed.
Map<String,bool> visibility(List<FieldDef> fields, Map<String,String> values) {
  final byName={for(final f in fields) f.name:f};
  final result=<String,bool>{}; final visiting=<String>{};
  bool visit(FieldDef f) {
    if(result.containsKey(f.name)) return result[f.name]!;
    if(!f.supported||!visiting.add(f.name)) throw UnsupportedError('Unsupported or cyclic field');
    bool shown=true;
    if(f.logic.isNotEmpty) {
      final ref=FieldDef._condition.firstMatch(f.logic.trim())![1]!;
      final controller=byName[ref];
      if(controller==null) throw UnsupportedError('Unknown controlling field');
      shown=visit(controller)&&f.visible(values);
    }
    visiting.remove(f.name); return result[f.name]=shown;
  }
  for(final f in fields) { visit(f); }
  return result;
}
