import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/failure_l10n.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../domain/entities/dining_table.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/product.dart';
import '../cubit/menu_cubit.dart';
import '../cubit/menu_state.dart';
import '../cubit/order_cubit.dart';
import '../cubit/order_state.dart';
import '../widgets/floor_view.dart';
import '../widgets/line_editor.dart';
import '../widgets/menu_browser.dart';
import '../widgets/money.dart';
import '../widgets/open_shift_view.dart';
import '../widgets/order_panel.dart';
import '../widgets/orders_tab.dart';
import '../widgets/payment_view.dart';
import '../widgets/pos_icons.dart';
import '../widgets/pos_nav_bar.dart';

/// شاشة الكاشير الرئيسية.
class PosScreen extends StatelessWidget {
  const PosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<MenuCubit>()..load()),
        BlocProvider(create: (_) => sl<OrderCubit>()),
      ],
      child: const _PosShell(),
    );
  }
}

class _PosShell extends StatefulWidget {
  const _PosShell();

  @override
  State<_PosShell> createState() => _PosShellState();
}

class _PosShellState extends State<_PosShell> {
  /// أقل عرض يخلّي المنيو والفاتورة جنب بعض.
  /// iPad mini بالعرض = 1133، وكل الـ iPads بالطول أقل من 1032.
  static const _sideBySideMinWidth = 1000.0;

  PosTab _tab = PosTab.pos;

  /// الصنف اللي مفتوح في التفاصيل (مكان المنيو).
  LineDraft? _editing;
  bool _paying = false;

  OrderCubit get _orders => context.read<OrderCubit>();

  void _onProductTap(Product p) {
    if (p.hasModifiers) {
      setState(() => _editing = LineDraft(product: p));
    } else {
      _orders.add(p);
    }
  }

  void _openEditor(Product p, [OrderLine? line]) =>
      setState(() => _editing = LineDraft(product: p, line: line));

  void _closeEditor() => setState(() => _editing = null);

  /// "الدفع": بيبعت الطلب للسيرفر الأول، ولو تمام يفتح شاشة الدفع.
  Future<void> _startPayment() async {
    setState(() => _editing = null);
    final ok = await _orders.checkout();
    if (ok && mounted) setState(() => _paying = true);
  }

  /// ترابيزة من تاب الترابيزات أو من اختيار الترابيزة.
  void _useTable(DiningTable table) {
    final o = _orders.state.current;
    if (o == null || (o.type != OrderType.dineIn && !o.isEmpty)) {
      _orders.start(OrderType.dineIn);
    } else if (o.type != OrderType.dineIn) {
      _orders.setType(OrderType.dineIn);
    }
    _orders.setTable(table);
    setState(() {
      _tab = PosTab.pos;
      _paying = false;
    });
  }

  Future<void> _pickTableThenPay() async {
    final picked = await showTablePicker(context);
    if (picked == null || !mounted) return;
    _orders.setTable(picked);
    await _startPayment();
  }

  IconData _iconFor(Product p) {
    final menu = context.read<MenuCubit>().state;
    if (menu is! MenuLoaded) return categoryIcon('');
    final cat = menu.menu.categories
        .where((c) => c.id == p.categoryId)
        .firstOrNull;
    return categoryIcon(cat?.icon ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    return MultiBlocListener(
      listeners: [
        BlocListener<OrderCubit, OrderState>(
          listenWhen: (a, b) => a.current != b.current,
          listener: _onOrderChanged,
        ),
        BlocListener<OrderCubit, OrderState>(
          listenWhen: (a, b) => b.event != null && a.event != b.event,
          listener: (context, state) => _showEvent(context, state.event!),
        ),
        BlocListener<MenuCubit, MenuState>(
          listener: (context, state) {
            if (state is MenuLoaded) _orders.voidReason = state.menu.voidReason;
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: c.background,
        drawer: const PosDrawer(),
        body: Column(
          children: [
            Builder(
              builder: (context) =>
                  PosNavBar(tab: _tab, onTab: (t) => setState(() => _tab = t)),
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: switch (_tab) {
                  PosTab.pos when _paying && !_needsShift(context) =>
                    PaymentView(onBack: () => setState(() => _paying = false)),
                  _ when _needsShift(context) => OpenShiftView(
                    onOpened: () => context.read<MenuCubit>().load(),
                  ),
                  PosTab.pos => _workspace(),
                  PosTab.tables => FloorView(
                    selectedId: context
                        .select<OrderCubit, Order?>((o) => o.state.current)
                        ?.table
                        ?.id,
                    onPick: _useTable,
                  ),
                  PosTab.orders => OrdersTab(
                    onResumed: () => setState(() {
                      _tab = PosTab.pos;
                      _paying = false;
                      _editing = null;
                    }),
                  ),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _workspace() {
    final c = context.brand;
    final editing = _editing;
    final left = editing == null
        ? MenuBrowser(
            onProductTap: _onProductTap,
            onProductLongPress: _openEditor,
          )
        : LineEditor(
            key: ValueKey(editing.line?.id ?? 'new-${editing.product.id}'),
            draft: editing,
            icon: _iconFor(editing.product),
            onCancel: _closeEditor,
            onDelete: editing.line == null
                ? null
                : () {
                    _orders.removeLine(editing.line!.id);
                    _closeEditor();
                  },
            onSave: (quantity, options, notes) {
              final line = editing.line;
              if (line == null) {
                _orders.addConfigured(
                  editing.product,
                  quantity: quantity,
                  options: options,
                  notes: notes,
                );
              } else {
                _orders.updateLine(
                  line.id,
                  quantity: quantity,
                  options: options,
                  notes: notes,
                );
              }
              _closeEditor();
            },
          );

    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= _sideBySideMinWidth;
        final panel = OrderPanel(
          wide: wide,
          onLineTap: (line) => _openEditor(line.product, line),
          onPay: _startPayment,
        );
        if (wide) {
          final panelWidth = (box.maxWidth * 0.34).clamp(380.0, 440.0);
          return Row(
            children: [
              Expanded(child: left),
              VerticalDivider(width: 1, color: c.border),
              SizedBox(width: panelWidth, child: panel),
            ],
          );
        }
        // طولي: المنيو فوق والفاتورة تحت
        final panelHeight = (box.maxHeight * 0.4).clamp(340.0, 460.0);
        return Column(
          children: [
            Expanded(child: left),
            Divider(height: 1, color: c.border),
            SizedBox(height: panelHeight, child: panel),
          ],
        );
      },
    );
  }

  /// المنيو اتحمّل ومفيش وردية مفتوحة؟
  bool _needsShift(BuildContext context) {
    final menu = context.select<MenuCubit, MenuState>((m) => m.state);
    return menu is MenuLoaded && !menu.menu.hasShift;
  }

  void _onOrderChanged(BuildContext context, OrderState state) {
    // الطلب اتقفل أو اتعلّق أو اتغيّر → نقفل التفاصيل والدفع
    final current = state.current;
    final editingLine = _editing?.line;
    if (current == null ||
        (editingLine != null &&
            !current.lines.any((l) => l.id == editingLine.id))) {
      if (_editing != null || _paying) {
        setState(() {
          _editing = null;
          if (current == null) _paying = false;
        });
      }
    }
  }

  void _showEvent(BuildContext context, OrderEvent event) {
    final l = context.l10n;
    final message = switch (event) {
      OrderPaid(:final placed) when placed.change > 0 => l.posPaidWithChange(
        placed.number,
        context.money(placed.change),
      ),
      OrderPaid(:final placed) => l.posPaidMessage(placed.number),
      OrderHeld() => l.posOrderHeld,
      OrderPaymentFailed(:final failure) => failure.localize(context),
      OrderNeedsTable() => null,
      OrderNeedsCustomer() => l.posNeedsCustomer,
    };
    if (event is OrderNeedsTable) {
      _pickTableThenPay();
      return;
    }
    if (message == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
