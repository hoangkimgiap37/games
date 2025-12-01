import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../dino_run_game.dart';

class ComboManager extends Component with HasGameReference<DinoRunGame> {
  int _comboCount = 0;
  double _comboTimer = 0.0;
  static const double _comboTimeout = 2.0; // Seconds to keep combo alive

  int get comboCount => _comboCount;

  void incrementCombo() {
    _comboCount++;
    _comboTimer = _comboTimeout;

    if (_comboCount > 1) {
      _showComboText();
    }
  }

  void resetCombo() {
    _comboCount = 0;
    _comboTimer = 0.0;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_comboCount > 0) {
      _comboTimer -= dt;
      if (_comboTimer <= 0) {
        resetCombo();
      }
    }
  }

  void _showComboText() {
    final text = 'x$_comboCount';
    final color = _getComboColor(_comboCount);

    final textComponent = TextComponent(
      text: text,
      textRenderer: TextPaint(
        style: TextStyle(
          fontFamily: 'Game',
          fontSize: 24 + (_comboCount * 2).clamp(0, 20).toDouble(),
          color: color,
          shadows: [
            const Shadow(
                blurRadius: 2, color: Colors.black, offset: Offset(2, 2))
          ],
        ),
      ),
      anchor: Anchor.center,
      position: Vector2(game.virtualSize.x / 2, game.virtualSize.y / 4),
    );

    // Add a simple effect to float up and fade out
    // Since we don't have complex effect controllers handy, we'll just add it and let it stay for a bit
    // Or we can create a simple effect component
    game.add(ComboTextEffect(textComponent));
  }

  Color _getComboColor(int count) {
    if (count < 5) return Colors.white;
    if (count < 10) return Colors.yellow;
    if (count < 20) return Colors.orange;
    return Colors.red;
  }
}

class ComboTextEffect extends Component {
  final TextComponent textComponent;
  double _lifeTime = 0.5;

  ComboTextEffect(this.textComponent);

  @override
  Future<void> onLoad() async {
    add(textComponent);
    return super.onLoad();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _lifeTime -= dt;
    textComponent.position.y -= 50 * dt; // Float up

    if (_lifeTime <= 0) {
      removeFromParent();
    }
  }
}
