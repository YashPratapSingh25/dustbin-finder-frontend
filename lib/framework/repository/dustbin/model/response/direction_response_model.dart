import 'dart:convert';

DirectionResponseModel directionResponseModelFromJson(String str) => DirectionResponseModel.fromJson(json.decode(str));

String directionResponseModelToJson(DirectionResponseModel data) => json.encode(data.toJson());

class DirectionResponseModel {
    final String? message;
    final List<List<double>>? result;

    DirectionResponseModel({
        this.message,
        this.result,
    });

    factory DirectionResponseModel.fromJson(Map<String, dynamic> json) => DirectionResponseModel(
        message: json["message"],
        result: json["result"] == null ? [] : List<List<double>>.from(json["result"]!.map((x) => List<double>.from(x.map((x) => x?.toDouble())))),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "result": result == null ? [] : List<dynamic>.from(result!.map((x) => List<dynamic>.from(x.map((x) => x)))),
    };
}