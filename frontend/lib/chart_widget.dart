import 'package:flutter/material.dart';
import 'package:charts_flutter/flutter.dart' as charts;
import 'api_service.dart';

class TemperatureChart extends StatelessWidget {
  final List<TemperatureData> data;

  final ValueNotifier<String> selectedInfo = ValueNotifier('');

  TemperatureChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final series = [
      charts.Series<TemperatureData, DateTime>(
        id: 'Temperature',
        colorFn: (_, __) => charts.MaterialPalette.deepOrange.shadeDefault,
        domainFn: (TemperatureData d, _) => d.timestamp,
        measureFn: (TemperatureData d, _) => d.value,
        data: data,
      )
    ];

    return Column(
      children: [
        ValueListenableBuilder(
            valueListenable: selectedInfo,
            builder: (_, value, __) => Center(
                child: Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold), textAlign: TextAlign.center)
            ),
        ),
        Expanded(
            child: charts.TimeSeriesChart(
              series,
              animate: true,
              dateTimeFactory: const charts.LocalDateTimeFactory(),

              domainAxis: charts.DateTimeAxisSpec(
                tickFormatterSpec: charts.BasicDateTimeTickFormatterSpec(
                        (DateTime dateTime) {
                          final day = dateTime.day.toString().padLeft(2, '0');
                          final month = dateTime.month.toString().padLeft(2, '0');
                          final year = dateTime.year.toString().padLeft(2, '0');
                          final hour = dateTime.hour.toString().padLeft(2, '0');
                          final minute = dateTime.minute.toString().padLeft(2, '0');
                          return '$day.$month.$year $hour:$minute';
                        }
                ),
                tickProviderSpec: charts.AutoDateTimeTickProviderSpec(),
              ),

              defaultRenderer: charts.LineRendererConfig(
                includePoints: true,
                radiusPx: 3.5,
                strokeWidthPx: 2.0,
              ),

              behaviors: [
                charts.SelectNearest(eventTrigger: charts.SelectionTrigger.tapAndDrag),
                charts.LinePointHighlighter(
                  showHorizontalFollowLine:
                  charts.LinePointHighlighterFollowLineType.none,
                  showVerticalFollowLine:
                  charts.LinePointHighlighterFollowLineType.nearest,
                  symbolRenderer: charts.CircleSymbolRenderer(),
                ),
              ],
              selectionModels: [
                charts.SelectionModelConfig(
                  type: charts.SelectionModelType.info,
                  changedListener: (model) {
                    final selected = model.selectedDatum;
                    if (selected.isNotEmpty) {
                      final d = selected.first.datum as TemperatureData;
                      final t = d.timestamp;
                      selectedInfo.value =
                          '${t.day.toString().padLeft(2, '0')}.${t.month.toString().padLeft(2, '0')}.${t.year.toString().padLeft(2, '0')} ${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}\n${d.value}°C';
                    }
                  }
                )
              ],
            ),
        )
      ],
    );
  }
}