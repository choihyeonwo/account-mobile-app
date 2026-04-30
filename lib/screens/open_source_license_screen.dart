import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class OpenSourceLicenseScreen extends StatefulWidget {
  const OpenSourceLicenseScreen({super.key});

  @override
  State<OpenSourceLicenseScreen> createState() =>
      _OpenSourceLicenseScreenState();
}

class _OpenSourceLicenseScreenState extends State<OpenSourceLicenseScreen> {
  final Set<String> _expanded = {};
  String _selectedFilter = '전체';

  static const _filters = ['전체', 'MIT', 'BSD-3', 'Apache-2.0'];

  List<_LicensePackage> get _filtered {
    if (_selectedFilter == '전체') return _packages;
    return _packages.where((p) => p.licenseType == _selectedFilter).toList();
  }

  void _toggle(String id) => setState(() {
        _expanded.contains(id) ? _expanded.remove(id) : _expanded.add(id);
      });

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final direct = filtered.where((p) => p.isDirect).toList();
    final transitive = filtered.where((p) => !p.isDirect).toList();

    return Scaffold(
      backgroundColor: context.bgColor,
      appBar: AppBar(
        backgroundColor: context.bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: context.primaryText, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          '오픈소스 라이선스',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: context.primaryText,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HeroCard(total: _packages.length),
            const SizedBox(height: 16),
            _SummaryCard(),
            const SizedBox(height: 16),

            // 필터 칩
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filters.map((f) {
                  final selected = _selectedFilter == f;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedFilter = f),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected
                              ? const Color(0xFF22C55E)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? const Color(0xFF22C55E)
                                : const Color(0xFFE5E7EB),
                          ),
                        ),
                        child: Text(
                          f,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? Colors.white
                                : AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // 직접 의존 패키지
            if (direct.isNotEmpty) ...[
              _GroupHeader(
                icon: Icons.star_rounded,
                color: const Color(0xFF6C63FF),
                label: '직접 사용 패키지',
                count: direct.length,
              ),
              const SizedBox(height: 8),
              ...direct.map((p) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _PackageTile(
                      package: p,
                      isExpanded: _expanded.contains(p.name),
                      onTap: () => _toggle(p.name),
                    ),
                  )),
              const SizedBox(height: 12),
            ],

            // 간접 의존 패키지
            if (transitive.isNotEmpty) ...[
              _GroupHeader(
                icon: Icons.account_tree_outlined,
                color: const Color(0xFF9CA3AF),
                label: '간접 의존 패키지',
                count: transitive.length,
              ),
              const SizedBox(height: 8),
              ...transitive.map((p) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _PackageTile(
                      package: p,
                      isExpanded: _expanded.contains(p.name),
                      onTap: () => _toggle(p.name),
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }
}

// ── 데이터 모델 ──────────────────────────────────────────────────────

class _LicensePackage {
  final String name;
  final String version;
  final String licenseType;
  final String description;
  final String licenseText;
  final bool isDirect;

  const _LicensePackage({
    required this.name,
    required this.version,
    required this.licenseType,
    required this.description,
    required this.licenseText,
    required this.isDirect,
  });
}

// ── 패키지 목록 ──────────────────────────────────────────────────────

const String _mit2019 =
    'Permission is hereby granted, free of charge, to any person obtaining a copy '
    'of this software and associated documentation files (the "Software"), to deal '
    'in the Software without restriction, including without limitation the rights '
    'to use, copy, modify, merge, publish, distribute, sublicense, and/or sell '
    'copies of the Software, and to permit persons to whom the Software is '
    'furnished to do so, subject to the following conditions:\n\n'
    'The above copyright notice and this permission notice shall be included in all '
    'copies or substantial portions of the Software.\n\n'
    'THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR '
    'IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, '
    'FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE '
    'AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER '
    'LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, '
    'OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE '
    'SOFTWARE.';

const String _bsd3 =
    'Redistribution and use in source and binary forms, with or without '
    'modification, are permitted provided that the following conditions are met:\n\n'
    '1. Redistributions of source code must retain the above copyright notice, '
    'this list of conditions and the following disclaimer.\n\n'
    '2. Redistributions in binary form must reproduce the above copyright notice, '
    'this list of conditions and the following disclaimer in the documentation '
    'and/or other materials provided with the distribution.\n\n'
    '3. Neither the name of the copyright holder nor the names of its contributors '
    'may be used to endorse or promote products derived from this software without '
    'specific prior written permission.\n\n'
    'THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" '
    'AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE '
    'IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE '
    'DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE '
    'FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL '
    'DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR '
    'SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER '
    'CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, '
    'OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE '
    'OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.';

const String _apache2 =
    'Licensed under the Apache License, Version 2.0 (the "License"); '
    'you may not use this file except in compliance with the License. '
    'You may obtain a copy of the License at\n\n'
    '    http://www.apache.org/licenses/LICENSE-2.0\n\n'
    'Unless required by applicable law or agreed to in writing, software '
    'distributed under the License is distributed on an "AS IS" BASIS, '
    'WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. '
    'See the License for the specific language governing permissions and '
    'limitations under the License.';

const List<_LicensePackage> _packages = [
  // ── 직접 의존 ──────────────────────────────────────────────
  _LicensePackage(
    name: 'Flutter SDK',
    version: '3.41.7',
    licenseType: 'BSD-3',
    description: 'Google이 개발한 오픈소스 UI 프레임워크. 단일 코드베이스로 모바일, 웹, 데스크톱 앱을 빌드합니다.',
    licenseText: 'Copyright 2014 The Flutter Authors.\n\n$_bsd3',
    isDirect: true,
  ),
  _LicensePackage(
    name: 'fl_chart',
    version: '0.68.0',
    licenseType: 'MIT',
    description: 'Flutter용 고성능 차트 라이브러리. 통계 화면의 막대 그래프, 파이 차트, 라인 차트 등을 렌더링하는 데 사용됩니다.',
    licenseText: 'Copyright (c) 2019 Iman Khoshabi\n\n$_mit2019',
    isDirect: true,
  ),
  _LicensePackage(
    name: 'intl',
    version: '0.20.2',
    licenseType: 'BSD-3',
    description: 'Dart용 국제화 및 지역화 라이브러리. 날짜·통화·숫자 형식을 한국어 로케일에 맞게 포맷하는 데 사용됩니다.',
    licenseText: 'Copyright 2013, the Dart project authors.\n\n$_bsd3',
    isDirect: true,
  ),
  _LicensePackage(
    name: 'excel',
    version: '4.0.6',
    licenseType: 'MIT',
    description: 'Dart에서 Excel(.xlsx) 파일을 생성·파싱하는 라이브러리. 가계부 데이터 내보내기 기능에 사용됩니다.',
    licenseText: 'Copyright (c) 2019 Kawal Jeet\n\n$_mit2019',
    isDirect: true,
  ),
  _LicensePackage(
    name: 'flutter_localizations',
    version: 'SDK',
    licenseType: 'BSD-3',
    description: 'Flutter 내장 다국어 지원 패키지. 한국어 날짜 포맷 및 텍스트 방향 처리를 담당합니다.',
    licenseText: 'Copyright 2014 The Flutter Authors.\n\n$_bsd3',
    isDirect: true,
  ),
  _LicensePackage(
    name: 'flutter_lints',
    version: '3.0.2',
    licenseType: 'BSD-3',
    description: '공식 Flutter 린트 규칙 모음. 코드 품질 유지를 위한 정적 분석 도구로 개발 환경에서만 사용됩니다.',
    licenseText: 'Copyright 2021 The Flutter Authors.\n\n$_bsd3',
    isDirect: true,
  ),

  // ── 간접 의존 ──────────────────────────────────────────────
  _LicensePackage(
    name: 'archive',
    version: '3.6.1',
    licenseType: 'MIT',
    description: 'ZIP, TAR 등 아카이브 파일 압축·해제 라이브러리. excel 패키지의 .xlsx 파일 처리에 간접적으로 사용됩니다.',
    licenseText: 'Copyright (c) 2013 Brendan Duncan\n\n$_mit2019',
    isDirect: false,
  ),
  _LicensePackage(
    name: 'async',
    version: '2.13.1',
    licenseType: 'BSD-3',
    description: 'Dart의 비동기 프로그래밍을 위한 유틸리티 라이브러리. StreamQueue, AsyncMemoizer 등의 도구를 제공합니다.',
    licenseText: 'Copyright 2015, the Dart project authors.\n\n$_bsd3',
    isDirect: false,
  ),
  _LicensePackage(
    name: 'characters',
    version: '1.4.1',
    licenseType: 'BSD-3',
    description: 'Unicode 문자 클러스터를 올바르게 처리하는 라이브러리. 다국어 텍스트를 안전하게 분리·조작하는 데 사용됩니다.',
    licenseText: 'Copyright 2019, the Dart project authors.\n\n$_bsd3',
    isDirect: false,
  ),
  _LicensePackage(
    name: 'collection',
    version: '1.19.1',
    licenseType: 'BSD-3',
    description: 'Dart 표준 컬렉션 확장 라이브러리. 정렬·그룹화 등 고급 컬렉션 연산 기능을 제공합니다.',
    licenseText: 'Copyright 2016, the Dart project authors.\n\n$_bsd3',
    isDirect: false,
  ),
  _LicensePackage(
    name: 'crypto',
    version: '3.0.7',
    licenseType: 'BSD-3',
    description: 'MD5, SHA-1, SHA-256 등 암호화 해시 함수 라이브러리. 데이터 무결성 검증에 사용됩니다.',
    licenseText: 'Copyright 2015, the Dart project authors.\n\n$_bsd3',
    isDirect: false,
  ),
  _LicensePackage(
    name: 'equatable',
    version: '2.0.8',
    licenseType: 'MIT',
    description: '객체 동등성 비교를 간결하게 구현하는 라이브러리. boilerplate 코드 없이 == 연산자를 오버라이딩합니다.',
    licenseText: 'Copyright (c) 2019 Felix Angelov\n\n$_mit2019',
    isDirect: false,
  ),
  _LicensePackage(
    name: 'material_color_utilities',
    version: '0.13.0',
    licenseType: 'Apache-2.0',
    description: 'Material Design 3의 동적 색상 시스템을 구현하는 라이브러리. 테마 색상 생성 알고리즘을 제공합니다.',
    licenseText: 'Copyright 2021 Google LLC.\n\n$_apache2',
    isDirect: false,
  ),
  _LicensePackage(
    name: 'meta',
    version: '1.17.0',
    licenseType: 'BSD-3',
    description: '@immutable, @required 등 Dart 코드 분석을 돕는 메타 어노테이션 라이브러리입니다.',
    licenseText: 'Copyright 2016, the Dart project authors.\n\n$_bsd3',
    isDirect: false,
  ),
  _LicensePackage(
    name: 'path',
    version: '1.9.1',
    licenseType: 'BSD-3',
    description: '파일 경로를 플랫폼에 독립적으로 조작하는 라이브러리. 파일 저장·불러오기 경로 처리에 사용됩니다.',
    licenseText: 'Copyright 2014, the Dart project authors.\n\n$_bsd3',
    isDirect: false,
  ),
  _LicensePackage(
    name: 'petitparser',
    version: '7.0.2',
    licenseType: 'MIT',
    description: '동적 파서 콤비네이터 라이브러리. XML 및 수식 파싱에 사용됩니다.',
    licenseText: 'Copyright (c) 2006 Lukas Renggli\n\n$_mit2019',
    isDirect: false,
  ),
  _LicensePackage(
    name: 'typed_data',
    version: '1.4.0',
    licenseType: 'BSD-3',
    description: 'Uint8List 등 타입이 지정된 데이터 컬렉션 유틸리티. 바이너리 데이터 처리에 사용됩니다.',
    licenseText: 'Copyright 2014, the Dart project authors.\n\n$_bsd3',
    isDirect: false,
  ),
  _LicensePackage(
    name: 'vector_math',
    version: '2.2.0',
    licenseType: 'MIT',
    description: '2D·3D 벡터 및 행렬 수학 라이브러리. Flutter의 애니메이션과 차트 렌더링에 내부적으로 사용됩니다.',
    licenseText: 'Copyright (c) 2015, Google Inc.\n\n$_mit2019',
    isDirect: false,
  ),
  _LicensePackage(
    name: 'xml',
    version: '6.6.1',
    licenseType: 'MIT',
    description: 'XML 파싱·생성·변환 라이브러리. excel 패키지가 .xlsx 내부 XML 구조를 처리하는 데 사용합니다.',
    licenseText: 'Copyright (c) 2009 Lukas Renggli\n\n$_mit2019',
    isDirect: false,
  ),
  _LicensePackage(
    name: 'source_span',
    version: '1.10.2',
    licenseType: 'BSD-3',
    description: '소스 코드의 특정 위치(스팬)를 표현하는 라이브러리. 파서 에러 메시지 표시에 사용됩니다.',
    licenseText: 'Copyright 2014, the Dart project authors.\n\n$_bsd3',
    isDirect: false,
  ),
  _LicensePackage(
    name: 'string_scanner',
    version: '1.4.1',
    licenseType: 'BSD-3',
    description: '문자열을 순차적으로 스캔하는 라이브러리. 파서 구현에 내부적으로 사용됩니다.',
    licenseText: 'Copyright 2014, the Dart project authors.\n\n$_bsd3',
    isDirect: false,
  ),
  _LicensePackage(
    name: 'stack_trace',
    version: '1.12.1',
    licenseType: 'BSD-3',
    description: 'Dart 스택 트레이스를 파싱·조작하는 라이브러리. 오류 보고 및 디버깅에 사용됩니다.',
    licenseText: 'Copyright 2015, the Dart project authors.\n\n$_bsd3',
    isDirect: false,
  ),
  _LicensePackage(
    name: 'stream_channel',
    version: '2.1.4',
    licenseType: 'BSD-3',
    description: '양방향 통신 채널 추상화 라이브러리. 테스트 프레임워크 내부에서 사용됩니다.',
    licenseText: 'Copyright 2016, the Dart project authors.\n\n$_bsd3',
    isDirect: false,
  ),
  _LicensePackage(
    name: 'matcher',
    version: '0.12.19',
    licenseType: 'BSD-3',
    description: 'Dart 테스트에서 기대값 검증을 위한 매처 라이브러리. 개발 환경의 테스트 코드에서 사용됩니다.',
    licenseText: 'Copyright 2014, the Dart project authors.\n\n$_bsd3',
    isDirect: false,
  ),
  _LicensePackage(
    name: 'lints',
    version: '3.0.0',
    licenseType: 'BSD-3',
    description: 'Dart 공식 린트 규칙 모음. 코드 스타일과 잠재적 버그를 정적 분석으로 검사합니다.',
    licenseText: 'Copyright 2021, the Dart project authors.\n\n$_bsd3',
    isDirect: false,
  ),
];

// ── 위젯 ─────────────────────────────────────────────────────────────

class _HeroCard extends StatelessWidget {
  final int total;
  const _HeroCard({required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFF22C55E).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.code_rounded,
                color: Color(0xFF22C55E), size: 36),
          ),
          const SizedBox(height: 14),
          Text(
            '오픈소스 소프트웨어를 사용합니다',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: context.primaryText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'MoneyLog는 훌륭한 오픈소스 프로젝트들 덕분에\n만들어질 수 있었습니다. 감사합니다.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: context.secondaryText,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFF22C55E).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.inventory_2_outlined,
                    size: 13, color: Color(0xFF22C55E)),
                const SizedBox(width: 5),
                Text(
                  '총 $total개 패키지 사용 중',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF22C55E),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final mitCount =
        _packages.where((p) => p.licenseType == 'MIT').length;
    final bsdCount =
        _packages.where((p) => p.licenseType == 'BSD-3').length;
    final apacheCount =
        _packages.where((p) => p.licenseType == 'Apache-2.0').length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '라이선스 구성',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: context.primaryText,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _LicenseBadgeLarge(
                  label: 'MIT', count: mitCount, color: const Color(0xFF6C63FF)),
              const SizedBox(width: 8),
              _LicenseBadgeLarge(
                  label: 'BSD-3', count: bsdCount, color: const Color(0xFF3B82F6)),
              const SizedBox(width: 8),
              _LicenseBadgeLarge(
                  label: 'Apache-2.0',
                  count: apacheCount,
                  color: const Color(0xFFF59E0B)),
            ],
          ),
        ],
      ),
    );
  }
}

class _LicenseBadgeLarge extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _LicenseBadgeLarge(
      {required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final int count;

  const _GroupHeader({
    required this.icon,
    required this.color,
    required this.label,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '$count',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _PackageTile extends StatelessWidget {
  final _LicensePackage package;
  final bool isExpanded;
  final VoidCallback onTap;

  const _PackageTile({
    required this.package,
    required this.isExpanded,
    required this.onTap,
  });

  Color get _licenseColor {
    switch (package.licenseType) {
      case 'MIT':
        return const Color(0xFF6C63FF);
      case 'BSD-3':
        return const Color(0xFF3B82F6);
      case 'Apache-2.0':
        return const Color(0xFFF59E0B);
      default:
        return AppTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _licenseColor;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: isExpanded
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                )
              ]
            : [],
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Row(
                children: [
                  // 패키지 아이콘
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        package.name[0].toUpperCase(),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: color,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                package.name,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: context.primaryText,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'v${package.version}',
                              style: TextStyle(
                                fontSize: 11,
                                color: context.secondaryText,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                package.licenseType,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: color,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(Icons.keyboard_arrow_down_rounded,
                        color: context.secondaryText, size: 22),
                  ),
                ],
              ),
            ),
          ),

          // 펼쳐지는 상세 내용
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: _ExpandedDetail(package: package, color: color),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 250),
          ),
        ],
      ),
    );
  }
}

class _ExpandedDetail extends StatelessWidget {
  final _LicensePackage package;
  final Color color;

  const _ExpandedDetail(
      {required this.package, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(height: 1, color: color.withValues(alpha: 0.12)),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 설명
              Text(
                package.description,
                style: TextStyle(
                  fontSize: 13,
                  color: context.primaryText,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 12),

              // 라이선스 전문
              Row(
                children: [
                  Container(
                    width: 3,
                    height: 13,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    '${package.licenseType} License',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                      color: color.withValues(alpha: 0.1)),
                ),
                child: Text(
                  package.licenseText,
                  style: TextStyle(
                    fontSize: 11,
                    color: context.secondaryText,
                    height: 1.7,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
