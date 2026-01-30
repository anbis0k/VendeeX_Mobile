
import 'package:vendeex_mobile_app/core/app_result.dart';
import 'package:vendeex_mobile_app/domain/model/report.dart';
import 'package:vendeex_mobile_app/domain/repository/repository.dart';


abstract class SendReportUseCase {
  Future<AppResult> execute(Report report);
}

class SendReportRequest implements SendReportUseCase {
  final Repository repository;

  SendReportRequest(this.repository);

  @override
  Future<AppResult> execute(Report report) async {
    final response = await repository.sendReport(report);
    switch (response.status) {
      case Status.SUCCESS:
        return AppResult.success(response.data);
        break;
      default:
        return AppResult.failure(response.message);
    }
  }
}
