import 'package:flutter/material.dart';

class SOSButton extends StatelessWidget {
  final bool sosLocked;
  final VoidCallback onTap;

  const SOSButton({
    super.key,
    required this.sosLocked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: sosLocked ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          color: sosLocked ? Colors.grey : Colors.red,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(255, 0, 0, 0.4),
              blurRadius: 30,
              spreadRadius: 8,
            ),
          ],
        ),
        child: const Center(
          child: Text(
            'SOS',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}