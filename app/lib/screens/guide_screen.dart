import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme.dart';

/// Guía corta de uso. Sale una vez al crear la cuenta y queda en el menú como «Cómo usar».
class GuideScreen extends StatefulWidget {
  /// Texto del último botón: a dónde sigue después de la guía.
  final String finish;
  const GuideScreen({super.key, this.finish = 'Entendido'});

  static Future<void> open(BuildContext context, {String finish = 'Entendido'}) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => GuideScreen(finish: finish)));

  /// true solo la primera vez que se pregunta por esa cuenta en este celular.
  static Future<bool> firstTime(String account) async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'guia_vista_$account';
    if (prefs.getBool(key) == true) return false;
    await prefs.setBool(key, true);
    return true;
  }

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  static const _steps = <_Step>[
    _Step(Icons.tune, 'Dinos qué buscas', [
      (Icons.sell_outlined, 'Escribe palabras clave de lo que vendes o haces, como cemento. Entre comillas se buscan juntas: "sistema académico".'),
      (Icons.place_outlined, 'Elige tus regiones. Si no eliges ninguna, buscamos en todo el país.'),
      (Icons.tune, 'Cámbialo cuando quieras con este botón, arriba en la pantalla principal.'),
    ]),
    _Step(Icons.fact_check_outlined, 'Revisa tus resultados', [
      (Icons.schedule, 'Los primeros llegan unos minutos después de guardar. Luego revisamos los portales cada mañana a las 8:00.'),
      (Icons.fiber_new_outlined, 'Lo que no habías visto lleva la etiqueta NUEVO. Con «Solo lo nuevo» ocultas lo demás.'),
      (Icons.event_outlined, 'Cada aviso muestra su fecha de cierre, cuando el portal la publica.'),
    ]),
    _Step(Icons.bookmark_border, 'Guarda y comparte', [
      (Icons.bookmark_border, 'Toca «Guardar» en lo que te interese. Lo tendrás en «Guardados» y te avisamos un día antes de que cierre.'),
      (Icons.share_outlined, 'Con «Compartir» lo envías por WhatsApp.'),
      (Icons.notifications_none, 'Para que te lleguen los avisos, mantén activadas las notificaciones de la app.'),
    ]),
    _Step(Icons.open_in_new, 'Participa en el portal oficial', [
      (Icons.touch_app_outlined, 'Toca un aviso para abrirlo en su portal oficial.'),
      (Icons.description_outlined, 'Confirma ahí las bases, los requisitos y los plazos.'),
      (Icons.how_to_reg_outlined, 'La cotización o postulación la presentas tú en ese portal; NEOESTADO no la envía por ti.'),
    ]),
  ];

  final _pages = PageController();
  int _page = 0;

  bool get _last => _page == _steps.length - 1;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() => _last
      ? Navigator.pop(context)
      : _pages.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cómo usar NEOESTADO'),
        automaticallyImplyLeading: false,
        actions: [if (!_last) TextButton(onPressed: () => Navigator.pop(context), child: const Text('Saltar'))],
      ),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: PageView(
              controller: _pages,
              onPageChanged: (i) => setState(() => _page = i),
              children: [for (final (i, s) in _steps.indexed) _StepPage(step: s, number: i + 1, total: _steps.length)],
            ),
          ),
          ExcludeSemantics(
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < _steps.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: i == _page ? 24 : 8,
                  decoration: BoxDecoration(color: i == _page ? Marca.v700 : Marca.v200, borderRadius: BorderRadius.circular(4)),
                ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: FilledButton(
              onPressed: _next,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: Text(_last ? widget.finish : 'Siguiente'),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Step {
  final IconData icon;
  final String title;
  final List<(IconData, String)> tips;
  const _Step(this.icon, this.title, this.tips);
}

class _StepPage extends StatelessWidget {
  final _Step step;
  final int number;
  final int total;
  const _StepPage({required this.step, required this.number, required this.total});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 16),
      child: Column(children: [
        CircleAvatar(radius: 44, backgroundColor: Marca.v100, child: Icon(step.icon, size: 44, color: Marca.v700)),
        const SizedBox(height: 16),
        Text('Paso $number de $total', style: t.bodySmall?.copyWith(color: Marca.suave)),
        const SizedBox(height: 4),
        Text(step.title, textAlign: TextAlign.center, style: t.headlineSmall?.copyWith(color: Marca.v950, fontWeight: FontWeight.w700)),
        const SizedBox(height: 20),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(children: [
              for (final (icon, text) in step.tips)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(icon, color: Marca.v700),
                    const SizedBox(width: 12),
                    Expanded(child: Text(text, style: t.bodyLarge?.copyWith(color: Marca.cuerpo, height: 1.4))),
                  ]),
                ),
            ]),
          ),
        ),
      ]),
    );
  }
}
