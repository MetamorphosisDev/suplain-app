import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_style.dart';

class AppTextField extends StatefulWidget {
  final String? label;
  final String? hintText;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final TextInputType keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final bool readOnly;
  final bool enabled;
  final bool autofocus;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final Widget? prefix;
  final Widget? suffix;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final VoidCallback? onTap;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final bool expands;
  final EdgeInsetsGeometry? contentPadding;
  final BorderRadius? borderRadius;
  final Color? fillColor;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final Color? errorBorderColor;
  final String? errorText;
  final String? helperText;
  final String? counterText;
  final bool showCounter;
  final AutovalidateMode autovalidateMode;

  const AppTextField({
    super.key,
    this.label,
    this.hintText,
    this.controller,
    this.focusNode,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.obscureText = false,
    this.readOnly = false,
    this.enabled = true,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.prefixIcon,
    this.suffixIcon,
    this.prefix,
    this.suffix,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.expands = false,
    this.contentPadding,
    this.borderRadius,
    this.fillColor,
    this.borderColor,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.errorText,
    this.helperText,
    this.counterText,
    this.showCounter = false,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late FocusNode _focusNode;

  bool _isFocused = false;
  bool _obscureText = false;

  @override
  void initState() {
    super.initState();

    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChange);

    _obscureText = widget.obscureText;
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.focusNode != widget.focusNode) {
      _focusNode.removeListener(_onFocusChange);

      if (oldWidget.focusNode == null) {
        _focusNode.dispose();
      }

      _focusNode = widget.focusNode ?? FocusNode();
      _focusNode.addListener(_onFocusChange);
      _isFocused = _focusNode.hasFocus;
    }

    if (oldWidget.obscureText != widget.obscureText) {
      _obscureText = widget.obscureText;
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);

    if (widget.focusNode == null) {
      _focusNode.dispose();
    }

    super.dispose();
  }

  void _onFocusChange() {
    if (!mounted) return;

    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
  }

  void _toggleObscureText() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isError = widget.errorText != null && widget.errorText!.isNotEmpty;

    final isDisabled = !widget.enabled;

    final effectiveBorderRadius =
        widget.borderRadius ?? BorderRadius.circular(AppStyle.radiusMd);

    final effectiveBorderColor = isError
        ? (widget.errorBorderColor ?? AppStyle.error)
        : (_isFocused
              ? (widget.focusedBorderColor ?? AppStyle.primary)
              : (widget.borderColor ?? AppStyle.border));

    final effectiveFillColor = isDisabled
        ? AppStyle.background
        : (widget.fillColor ?? AppStyle.surface);

    final contentPadding =
        widget.contentPadding ??
        const EdgeInsets.symmetric(
          horizontal: AppStyle.space4,
          vertical: AppStyle.space3,
        );

    final border = OutlineInputBorder(
      borderRadius: effectiveBorderRadius,
      borderSide: BorderSide(
        color: effectiveBorderColor,
        width: _isFocused ? 1.5 : 1,
      ),
    );

    final inputDecoration = InputDecoration(
      // Label hanya ditampilkan di luar TextFormField.
      labelText: null,
      floatingLabelBehavior: FloatingLabelBehavior.never,

      hintText: widget.hintText,
      hintStyle: AppStyle.bodySm.copyWith(color: AppStyle.textTertiary),

      prefixIcon: widget.prefixIcon,
      prefixIconConstraints: const BoxConstraints(minWidth: 48, minHeight: 48),

      suffixIcon: _buildSuffixIcon(),
      suffixIconConstraints: const BoxConstraints(minWidth: 48, minHeight: 48),

      prefix: widget.prefix,
      suffix: widget.suffix,

      filled: true,
      fillColor: effectiveFillColor,

      isDense: true,
      contentPadding: contentPadding,

      border: border,
      enabledBorder: border.copyWith(
        borderSide: BorderSide(
          color: isError
              ? (widget.errorBorderColor ?? AppStyle.error)
              : (widget.borderColor ?? AppStyle.border),
          width: 1,
        ),
      ),
      focusedBorder: border.copyWith(
        borderSide: BorderSide(
          color: widget.focusedBorderColor ?? AppStyle.primary,
          width: 1.5,
        ),
      ),
      errorBorder: border.copyWith(
        borderSide: BorderSide(
          color: widget.errorBorderColor ?? AppStyle.error,
          width: 1,
        ),
      ),
      focusedErrorBorder: border.copyWith(
        borderSide: BorderSide(
          color: widget.errorBorderColor ?? AppStyle.error,
          width: 1.5,
        ),
      ),
      disabledBorder: border.copyWith(
        borderSide: BorderSide(color: AppStyle.border.withAlpha(100), width: 1),
      ),

      errorText: widget.errorText,
      helperText: widget.helperText,
      counterText: widget.showCounter ? widget.counterText : '',

      counterStyle: AppStyle.captionSm.copyWith(color: AppStyle.textTertiary),
      errorStyle: AppStyle.captionSm.copyWith(color: AppStyle.error),
      helperStyle: AppStyle.captionSm.copyWith(color: AppStyle.textTertiary),

      alignLabelWithHint: widget.maxLines != null && widget.maxLines! > 1,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null && widget.label!.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 8),
            child: Text(
              widget.label!,
              style: AppStyle.bodySm.copyWith(
                color: isError ? AppStyle.error : AppStyle.textPrimary,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.1,
              ),
            ),
          ),
        ],

        TextFormField(
          controller: widget.controller,
          focusNode: _focusNode,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          obscureText: _obscureText,
          readOnly: widget.readOnly,
          enabled: widget.enabled,
          autofocus: widget.autofocus,
          maxLines: widget.expands ? null : widget.maxLines,
          minLines: widget.minLines,
          maxLength: widget.maxLength,
          expands: widget.expands,
          validator: widget.validator,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted,
          onTap: widget.onTap,
          inputFormatters: widget.inputFormatters,
          textCapitalization: widget.textCapitalization,
          autovalidateMode: widget.autovalidateMode,
          style: AppStyle.bodyMd.copyWith(
            color: isDisabled ? AppStyle.textTertiary : AppStyle.textPrimary,
          ),
          decoration: inputDecoration,
        ),
      ],
    );
  }

  Widget? _buildSuffixIcon() {
    if (widget.obscureText) {
      return IconButton(
        onPressed: _toggleObscureText,
        splashRadius: AppStyle.iconLg,
        icon: Icon(
          _obscureText
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          size: AppStyle.iconMd,
          color: _isFocused ? AppStyle.primary : AppStyle.textTertiary,
        ),
      );
    }

    return widget.suffixIcon;
  }
}

/// Specialized text field for search input.
class AppSearchField extends StatelessWidget {
  final TextEditingController? controller;
  final String? hintText;
  final VoidCallback? onClear;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final bool autofocus;

  const AppSearchField({
    super.key,
    this.controller,
    this.hintText = 'Search...',
    this.onClear,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: controller,
      focusNode: focusNode,
      hintText: hintText,
      autofocus: autofocus,
      prefixIcon: Icon(
        Icons.search_outlined,
        size: AppStyle.iconMd,
        color: AppStyle.textTertiary,
      ),
      suffixIcon: controller != null && controller!.text.isNotEmpty
          ? IconButton(
              icon: Icon(
                Icons.clear_outlined,
                size: AppStyle.iconMd,
                color: AppStyle.textTertiary,
              ),
              onPressed: () {
                controller?.clear();
                onClear?.call();
                onChanged?.call('');
              },
              splashRadius: AppStyle.iconLg,
            )
          : null,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      borderRadius: BorderRadius.circular(AppStyle.radiusFull),
      fillColor: AppStyle.surface,
      borderColor: AppStyle.border,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppStyle.space4,
        vertical: AppStyle.space3,
      ),
    );
  }
}
