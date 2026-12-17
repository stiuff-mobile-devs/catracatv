/// Restaurante cadastrado no SCTM.
class Area {
  const Area({required this.id, required this.name});

  factory Area.fromJson(Map<String, dynamic> json) =>
      Area(id: json['id'] as int, name: json['nome'] as String);

  final int id;
  final String name;

  Map<String, dynamic> toJson() => {'id': id, 'nome': name};

  @override
  bool operator ==(Object other) =>
      other is Area && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// Lista usada quando o SCTM nunca respondeu neste aparelho. É a mesma do UFF
/// Mobile Plus.
const fallbackAreas = [
  Area(id: 4, name: 'R.U. do Gragoatá'),
  Area(id: 9, name: 'R.U. da Praia Vermelha'),
  Area(id: 12, name: 'R.U. Veterinária'),
  Area(id: 13, name: 'R.U. HUAP'),
  Area(id: 14, name: 'R.U. Reitoria'),
  Area(id: 17, name: 'Coluni'),
];
