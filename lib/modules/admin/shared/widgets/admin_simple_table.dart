import 'package:flutter/material.dart';

import 'package:bandpath/core/constants/app_colors.dart';
import 'package:bandpath/core/constants/app_sizes.dart';
import 'package:bandpath/core/widgets/cards/app_card.dart';

class AdminSimpleTableColumn {
  const AdminSimpleTableColumn({required this.title, this.flex = 1});

  final String title;
  final int flex;
}

class AdminSimpleTableRow {
  const AdminSimpleTableRow({required this.cells, this.actions});

  final List<Widget> cells;
  final Widget? actions;
}

class AdminSimpleTable extends StatelessWidget {
  const AdminSimpleTable({
    super.key,
    required this.columns,
    required this.rows,
    this.emptyMessage = 'No records found.',
    this.actionsTitle = 'Actions',
    this.actionsWidth = 180,
    this.mobileBreakpoint = 900,
  });

  final List<AdminSimpleTableColumn> columns;
  final List<AdminSimpleTableRow> rows;
  final String emptyMessage;
  final String actionsTitle;
  final double actionsWidth;
  final double mobileBreakpoint;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return AppCard(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.lg),
          child: Center(
            child: Text(
              emptyMessage,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < mobileBreakpoint) {
          return _MobileTable(
            columns: columns,
            rows: rows,
            actionsTitle: actionsTitle,
          );
        }

        return _DesktopTable(
          columns: columns,
          rows: rows,
          actionsTitle: actionsTitle,
          actionsWidth: actionsWidth,
        );
      },
    );
  }
}

class AdminTableText extends StatelessWidget {
  const AdminTableText(this.text, {super.key, this.maxLines = 1, this.style});

  final String text;
  final int maxLines;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: text,
      waitDuration: const Duration(milliseconds: 500),
      child: Text(
        text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
    );
  }
}

class _DesktopTable extends StatelessWidget {
  const _DesktopTable({
    required this.columns,
    required this.rows,
    required this.actionsTitle,
    required this.actionsWidth,
  });

  final List<AdminSimpleTableColumn> columns;
  final List<AdminSimpleTableRow> rows;
  final String actionsTitle;
  final double actionsWidth;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        child: Column(
          children: [
            _TableLine(
              columns: columns,
              actionsWidth: actionsWidth,
              actions: _HeaderCell(actionsTitle),
              backgroundColor: AppColors.background,
              cells:
                  columns.map((column) => _HeaderCell(column.title)).toList(),
            ),
            for (var index = 0; index < rows.length; index++) ...[
              if (index > 0) const Divider(height: 1, color: AppColors.border),
              _TableLine(
                columns: columns,
                actionsWidth: actionsWidth,
                cells: rows[index].cells,
                actions: rows[index].actions,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TableLine extends StatelessWidget {
  const _TableLine({
    required this.columns,
    required this.cells,
    required this.actionsWidth,
    this.actions,
    this.backgroundColor,
  });

  final List<AdminSimpleTableColumn> columns;
  final List<Widget> cells;
  final Widget? actions;
  final double actionsWidth;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      color: backgroundColor,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.md,
        vertical: AppSizes.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (var index = 0; index < columns.length; index++)
            Expanded(
              flex: columns[index].flex,
              child: Padding(
                padding: const EdgeInsets.only(right: AppSizes.md),
                child: index < cells.length ? cells[index] : const SizedBox(),
              ),
            ),
          SizedBox(
            width: actionsWidth,
            child: Align(
              alignment: Alignment.centerLeft,
              child: actions ?? const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 12,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _MobileTable extends StatelessWidget {
  const _MobileTable({
    required this.columns,
    required this.rows,
    required this.actionsTitle,
  });

  final List<AdminSimpleTableColumn> columns;
  final List<AdminSimpleTableRow> rows;
  final String actionsTitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var index = 0; index < rows.length; index++) ...[
          if (index > 0) const SizedBox(height: AppSizes.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (
                  var cellIndex = 0;
                  cellIndex < columns.length &&
                      cellIndex < rows[index].cells.length;
                  cellIndex++
                ) ...[
                  _MobileField(
                    label: columns[cellIndex].title,
                    child: rows[index].cells[cellIndex],
                  ),
                  if (cellIndex < columns.length - 1)
                    const SizedBox(height: AppSizes.sm),
                ],
                if (rows[index].actions != null) ...[
                  const Divider(height: AppSizes.xl, color: AppColors.border),
                  Text(
                    actionsTitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSizes.sm),
                  rows[index].actions!,
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _MobileField extends StatelessWidget {
  const _MobileField({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: AppSizes.xs),
        child,
      ],
    );
  }
}
