import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/models/interest.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  group('Interest', () {
    test('fromJson memetakan field snake_case dan default', () {
      final interest = Interest.fromJson({
        'id': 1,
        'name': 'Gaming',
        'category': 'fun',
        'star_count': 3,
      });

      expect(interest.id, 1);
      expect(interest.name, 'Gaming');
      expect(interest.description, '');
      expect(interest.starCount, 3);
      expect(interest.categoryLabel, 'For Fun');
    });

    test('toJson tidak mengirim id dan star_count', () {
      const interest = Interest(
        id: 1,
        name: 'Gaming',
        category: 'fun',
        description: 'Main game',
        starCount: 3,
      );

      final json = interest.toJson();

      expect(json.containsKey('id'), isFalse);
      expect(json.containsKey('star_count'), isFalse);
      expect(json['name'], 'Gaming');
      expect(json['description'], 'Main game');
    });
  });

  group('Experience', () {
    test('fromJson memetakan field snake_case dan nilai opsional', () {
      final experience = Experience.fromJson({
        'id': 'abc-123',
        'title': 'Asisten Dosen PBP',
        'description': 'Membantu mahasiswa.',
        'thumbnail': null,
        'started_at': '2026-01-01T00:00:00Z',
        'ended_at': null,
        'is_ongoing': true,
        'star_count': 2,
        'is_starred': false,
      });

      expect(experience.id, 'abc-123');
      expect(experience.title, 'Asisten Dosen PBP');
      expect(experience.thumbnail, isNull);
      expect(experience.startedAt, DateTime.utc(2026, 1, 1));
      expect(experience.endedAt, isNull);
      expect(experience.isOngoing, isTrue);
      expect(experience.starCount, 2);
    });

    test('toJson tidak mengirim field yang dihitung server', () {
      final experience = Experience(
        id: 'abc-123',
        title: 'Role',
        description: 'Desc',
        startedAt: DateTime.utc(2026, 1, 1),
        isOngoing: true,
        starCount: 5,
        isStarred: true,
      );

      final json = experience.toJson();

      expect(json.containsKey('id'), isFalse);
      expect(json.containsKey('is_ongoing'), isFalse);
      expect(json.containsKey('star_count'), isFalse);
      expect(json.containsKey('is_starred'), isFalse);
      expect(json['title'], 'Role');
      expect(json['started_at'], '2026-01-01T00:00:00.000Z');
      expect(json['ended_at'], isNull);
    });
  });

  group('ApiClient experiences', () {
    test('getExperiences mengurai daftar dari API', () async {
      final api = ApiClient(
        baseUrl: 'http://localhost',
        client: MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.path, '/api/v1/experiences/');
          return http.Response(
            '[{"id":"abc-123","title":"Role","description":"Desc",'
            '"thumbnail":null,"started_at":"2026-01-01T00:00:00Z",'
            '"ended_at":null,"is_ongoing":true,"star_count":0,'
            '"is_starred":false}]',
            200,
          );
        }),
      );

      final result = await api.getExperiences();

      expect(result, hasLength(1));
      expect(result.first.title, 'Role');
    });

    test('createExperience mengirim header Authorization Token', () async {
      final api = ApiClient(
        baseUrl: 'http://localhost',
        client: MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.headers['Authorization'], 'Token abc');
          return http.Response(
            '{"id":"new-1","title":"Role","description":"Desc",'
            '"thumbnail":null,"started_at":"2026-01-01T00:00:00Z",'
            '"ended_at":null,"is_ongoing":true,"star_count":0,'
            '"is_starred":false}',
            201,
          );
        }),
      );

      final created = await api.createExperience(
        Experience(
          title: 'Role',
          description: 'Desc',
          startedAt: DateTime.utc(2026, 1, 1),
        ),
        token: 'abc',
      );

      expect(created.id, 'new-1');
    });

    test('respons non-2xx melempar ApiException dengan status code', () async {
      final api = ApiClient(
        baseUrl: 'http://localhost',
        client: MockClient((request) async {
          return http.Response('{"detail":"Invalid token."}', 401);
        }),
      );

      expect(
        api.createExperience(
          Experience(
            title: 'Role',
            description: 'Desc',
            startedAt: DateTime.utc(2026, 1, 1),
          ),
          token: 'bad',
        ),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
    });
  });
}
