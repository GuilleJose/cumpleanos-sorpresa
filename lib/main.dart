
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const BirthdayApp());
}

class BirthdayApp extends StatelessWidget {
  const BirthdayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Una sorpresa para ti',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFBF3F5),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB86F87),
        ),
        fontFamily: 'Arial',
      ),
      home: const BirthdayHome(),
    );
  }
}

class BirthdayHome extends StatefulWidget {
  const BirthdayHome({super.key});

  @override
  State<BirthdayHome> createState() => _BirthdayHomeState();
}

class _BirthdayHomeState extends State<BirthdayHome> {
  int stage = 0;
  int hintLevel = 0;
  bool loading = true;

  final TextEditingController answerController =
      TextEditingController();

  // 0: Inicio
  // 1: Acertijo reloj
  // 2: Confirmación reloj
  // 3: Paquete verde
  // 4: Acertijo anillo
  // 5: Confirmación anillo
  // 6: Paquete rosa
  // 7: Acertijo viaje
  // 8: Confirmación viaje
  // 9: Londres

  @override
  void initState() {
    super.initState();
    loadProgress();
  }

  Future<void> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      stage = prefs.getInt('birthday_stage_v2') ?? 0;
      if (stage < 0 || stage > 9) stage = 0;
      loading = false;
    });
  }

  Future<void> goToStage(int newStage) async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      stage = newStage;
      hintLevel = 0;
      answerController.clear();
    });

    await prefs.setInt('birthday_stage_v2', newStage);
  }

  Future<void> nextStage() async {
    if (stage < 9) {
      await goToStage(stage + 1);
    }
  }

  Future<void> restart() async {
    await goToStage(0);
  }

  String normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u');
  }

  void checkAnswer() {
    final answer = normalize(answerController.text);

    String correctAnswer;

    switch (stage) {
      case 1:
        correctAnswer = 'reloj';
        break;
      case 4:
        correctAnswer = 'anillo';
        break;
      case 7:
        correctAnswer = 'viaje';
        break;
      default:
        return;
    }

    if (answer == correctAnswer) {
      nextStage();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No es correcto. Prueba otra vez.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void showNextHint() {
    setState(() {
      if (stage == 1 && hintLevel < 2) {
        hintLevel++;
      } else if (hintLevel < 1) {
        hintLevel++;
      } else {
        hintLevel = 0;
      }
    });
  }

  @override
  void dispose() {
    answerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFFB86F87),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  const SizedBox(height: 30),

                  const Text(
                    'BIRTHDAY EXPERIENCE',
                    style: TextStyle(
                      letterSpacing: 4,
                      fontSize: 11,
                      color: Color(0xFFB86F87),
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Una sorpresa para ti',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 29,
                      color: Color(0xFF593B47),
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 30),

                  progressIndicator(),

                  const SizedBox(height: 35),

                  contentCard(),

                  const SizedBox(height: 30),

                  const Text(
                    'UNA PEQUEÑA AVENTURA',
                    style: TextStyle(
                      letterSpacing: 3,
                      fontSize: 10,
                      color: Color(0xFFA58B94),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget progressIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(9, (index) {
        final active = index <= stage;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: 22,
          height: 4,
          decoration: BoxDecoration(
            color: active
                ? const Color(0xFFB86F87)
                : const Color(0xFFEAD8DE),
            borderRadius: BorderRadius.circular(10),
          ),
        );
      }),
    );
  }

  Widget contentCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 28,
        vertical: 38,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFEFE),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFEBDCE1),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFB86F87).withValues(alpha: 0.08),
            blurRadius: 25,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.04, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: pageContent(),
      ),
    );
  }

  Widget pageContent() {
    switch (stage) {
      case 0:
        return welcomePage();

      case 1:
        return riddlePage(
          key: const ValueKey(1),
          number: 'RETO 01',
          title: 'Primera pista',
          description:
              'Hay algo que llevas tiempo queriendo. '
              'Lo has mencionado más de una vez '
              'y creo que ya sabes por dónde van los tiros...',
          question: '¿Qué crees que es?',
          hint: hintLevel == 0
              ? ''
              : hintLevel == 1
                  ? 'Lo llevas pidiendo desde hace días...'
                  : 'Lo llevarás en la muñeca.',
        );

      case 2:
        return confirmationPage(
          key: const ValueKey(2),
          title: '¿Estás segura?',
          description:
              'Has dicho reloj. Piénsalo bien antes '
              'de descubrir lo que hay detrás.',
          buttonText: 'Sí, estoy segura',
          backStage: 1,
        );

      case 3:
        return revealPage(
          key: const ValueKey(3),
          number: 'PISTA 01',
          title: '¡Correcto!',
          description: 'Mira en el paquete verde.',
          buttonText: 'Siguiente',
        );

      case 4:
        return riddlePage(
          key: const ValueKey(4),
          number: 'RETO 02',
          title: 'Segunda pista',
          description:
              'Es algo pequeño que se lleva en un dedo. '
              'Puede ser una joya, pero esta vez '
              'tiene alguna función más.',
          question: '¿Qué es?',
          hint: hintLevel > 0 ? 'Se lleva en un dedo.' : '',
        );

      case 5:
        return confirmationPage(
          key: const ValueKey(5),
          title: '¿Estás segura?',
          description:
              'Has dicho anillo. ¿Confirmas tu respuesta?',
          buttonText: 'Sí, estoy segura',
          backStage: 4,
        );

      case 6:
        return revealPage(
          key: const ValueKey(6),
          number: 'PISTA 02',
          title: '¡Correcto!',
          description: 'Abre el paquete rosa.',
          buttonText: 'Siguiente',
        );

      case 7:
        return riddlePage(
          key: const ValueKey(7),
          number: 'ÚLTIMA PISTA',
          title: '¿Crees que hay algo más?',
          description:
              'Los regalos no terminan aquí. '
              'Piensa en algo que no se puede envolver '
              'en papel, pero que se puede vivir, '
              'disfrutar y recordar.',
          question: '¿Qué puede ser?',
          hint: hintLevel > 0
              ? 'Implica preparar las maletas.'
              : '',
        );

      case 8:
        return confirmationPage(
          key: const ValueKey(8),
          title: '¿De verdad?',
          description:
              'Una última oportunidad para pensarlo. '
              '¿Estás preparada para descubrirlo?',
          buttonText: '¡Quiero descubrirlo!',
          backStage: 7,
        );

      default:
        return londonPage();
    }
  }

  Widget welcomePage() {
    return Column(
      key: const ValueKey(0),
      children: [
        const Text(
          'FELIZ CUMPLEAÑOS',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 23,
            letterSpacing: 2.5,
            color: Color(0xFFB86F87),
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 22),

        const Icon(
          Icons.card_giftcard_outlined,
          size: 65,
          color: Color(0xFFB86F87),
        ),

        const SizedBox(height: 25),

        const Text(
          'Vamos a jugar',
          style: TextStyle(
            fontSize: 29,
            color: Color(0xFF593B47),
            fontWeight: FontWeight.w500,
          ),
        ),

        const SizedBox(height: 20),

        const Text(
          'He preparado una pequeña búsqueda del tesoro. '
          'Tendrás que resolver tres acertijos para '
          'descubrir las sorpresas.\n\n'
          'Presta atención a las pistas. '
          'No todo termina con los regalos.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            height: 1.8,
            color: Color(0xFF8A7079),
          ),
        ),

        const SizedBox(height: 30),

        primaryButton('Comenzar', nextStage),
      ],
    );
  }

  Widget riddlePage({
    required Key key,
    required String number,
    required String title,
    required String description,
    required String question,
    required String hint,
  }) {
    return Column(
      key: key,
      children: [
        const Icon(
          Icons.lightbulb_outline,
          size: 48,
          color: Color(0xFFB86F87),
        ),

        const SizedBox(height: 20),

        smallLabel(number),

        const SizedBox(height: 12),

        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 27,
            color: Color(0xFF593B47),
            fontWeight: FontWeight.w500,
          ),
        ),

        const SizedBox(height: 25),

        Text(
          description,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            height: 1.8,
            color: Color(0xFF8A7079),
          ),
        ),

        const SizedBox(height: 25),

        Text(
          question,
          style: const TextStyle(
            fontSize: 19,
            color: Color(0xFF593B47),
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 18),

        TextField(
          controller: answerController,
          textAlign: TextAlign.center,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: 'Escribe tu respuesta',
            hintStyle: const TextStyle(
              color: Color(0xFFA58B94),
            ),
            filled: true,
            fillColor: const Color(0xFFFBF3F5),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFFB86F87),
                width: 1.5,
              ),
            ),
          ),
          onSubmitted: (_) => checkAnswer(),
        ),

        const SizedBox(height: 18),

        primaryButton('Comprobar', checkAnswer),

        const SizedBox(height: 12),

        TextButton(
          onPressed: showNextHint,
          child: const Text(
            'Ver pista',
            style: TextStyle(
              color: Color(0xFFB86F87),
            ),
          ),
        ),

        if (hint.isNotEmpty)
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Container(
              key: ValueKey(hint),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFBF3F5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                hint,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF8A7079),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget confirmationPage({
    required Key key,
    required String title,
    required String description,
    required String buttonText,
    required int backStage,
  }) {
    return Column(
      key: key,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.2, end: 1),
          duration: const Duration(milliseconds: 650),
          curve: Curves.elasticOut,
          builder: (context, value, child) {
            return Transform.scale(
              scale: value,
              child: Opacity(
                opacity: value.clamp(0, 1),
                child: child,
              ),
            );
          },
          child: const Icon(
            Icons.check_circle,
            size: 75,
            color: Color(0xFFB86F87),
          ),
        ),

        const SizedBox(height: 25),

        smallLabel('RESPUESTA CORRECTA'),

        const SizedBox(height: 18),

        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 28,
            color: Color(0xFF593B47),
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 20),

        Text(
          description,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            height: 1.8,
            color: Color(0xFF8A7079),
          ),
        ),

        const SizedBox(height: 30),

        primaryButton(buttonText, nextStage),

        const SizedBox(height: 10),

        TextButton(
          onPressed: () => goToStage(backStage),
          child: const Text(
            'Quiero pensarlo otra vez',
            style: TextStyle(
              color: Color(0xFFB86F87),
            ),
          ),
        ),
      ],
    );
  }

  Widget revealPage({
    required Key key,
    required String number,
    required String title,
    required String description,
    required String buttonText,
  }) {
    return Column(
      key: key,
      children: [
        const Icon(
          Icons.check_circle_outline,
          size: 42,
          color: Color(0xFFB86F87),
        ),

        const SizedBox(height: 20),

        smallLabel(number),

        const SizedBox(height: 20),

        const Icon(
          Icons.card_giftcard,
          size: 85,
          color: Color(0xFFB86F87),
        ),

        const SizedBox(height: 20),

        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 29,
            color: Color(0xFF593B47),
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 20),

        Text(
          description,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 19,
            height: 1.6,
            color: Color(0xFF8A7079),
          ),
        ),

        const SizedBox(height: 30),

        primaryButton(buttonText, nextStage),
      ],
    );
  }

  Widget londonPage() {
    return Column(
      key: const ValueKey(9),
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeOutBack,
          builder: (context, value, child) {
            return Transform.translate(
              offset: Offset(0, 30 * (1 - value)),
              child: Opacity(
                opacity: value.clamp(0, 1),
                child: child,
              ),
            );
          },
          child: const Icon(
            Icons.flight_takeoff_rounded,
            size: 80,
            color: Color(0xFFB86F87),
          ),
        ),

        const SizedBox(height: 25),

        smallLabel('SORPRESA FINAL'),

        const SizedBox(height: 20),

        const Text(
          '¡Nos vamos de viaje!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 27,
            color: Color(0xFF593B47),
            fontWeight: FontWeight.w500,
          ),
        ),

        const SizedBox(height: 25),

        const Text(
          'Prepara las maletas porque nuestro '
          'próximo destino es...',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 17,
            height: 1.8,
            color: Color(0xFF8A7079),
          ),
        ),

        const SizedBox(height: 30),

        const Divider(
          color: Color(0xFFEBDCE1),
        ),

        const SizedBox(height: 25),

        const Text(
          'LONDON',
          style: TextStyle(
            fontSize: 43,
            letterSpacing: 8,
            color: Color(0xFF593B47),
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 15),

        const Text(
          '¡NOS VAMOS A LONDRES!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 17,
            letterSpacing: 2,
            color: Color(0xFFB86F87),
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 25),

        // Postal ilustrada de Londres.
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 430),
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFFEBDCE1),
              width: 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFB86F87)
                    .withValues(alpha: 0.13),
                blurRadius: 22,
                offset: const Offset(0, 9),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              'assets/london_postcard.jpg',
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Tu aventura en Londres te está esperando ✈️',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF593B47),
                      fontSize: 18,
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        const SizedBox(height: 25),

        const Text(
          'Nuestro próximo destino.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 17,
            color: Color(0xFF8A7079),
          ),
        ),

        const SizedBox(height: 30),

        primaryButton('Volver al inicio', restart),
      ],
    );
  }

  Widget smallLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        letterSpacing: 3,
        color: Color(0xFFB86F87),
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget primaryButton(String text, VoidCallback action) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: action,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFB86F87),
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: const Color(0xFFB86F87)
              .withValues(alpha: 0.25),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
