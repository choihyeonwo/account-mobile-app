import '../models/category.dart';

final List<Transaction> allTransactions = [
  Transaction(
    title: '스타벅스 강남점',
    category: '카페',
    amount: -5500,
    iconAsset: '☕',
    date: DateTime(2026, 4, 20),
  ),
  Transaction(
    title: '식사',
    category: '식비',
    amount: -12500,
    iconAsset: '🍱',
    date: DateTime(2026, 4, 20),
  ),
  Transaction(
    title: '버스 요금',
    category: '교통',
    amount: -1500,
    iconAsset: '🚌',
    date: DateTime(2026, 4, 20),
  ),
  Transaction(
    title: '다이소',
    category: '쇼핑',
    amount: -23500,
    iconAsset: '🛍️',
    date: DateTime(2026, 4, 19),
  ),
  Transaction(
    title: '급료',
    category: '수입',
    amount: 3250000,
    iconAsset: '💰',
    date: DateTime(2026, 4, 15),
  ),
  Transaction(
    title: '스타벅스 강남점',
    category: '카페',
    amount: -5500,
    iconAsset: '☕',
    date: DateTime(2026, 4, 13),
  ),
  Transaction(
    title: '스타벅스 강남점',
    category: '카페',
    amount: -5500,
    iconAsset: '☕',
    date: DateTime(2026, 4, 7),
  ),
  Transaction(
    title: '지하철',
    category: '교통',
    amount: -1400,
    iconAsset: '🚇',
    date: DateTime(2026, 4, 7),
  ),
  Transaction(
    title: '마트',
    category: '생활',
    amount: -42300,
    iconAsset: '🛒',
    date: DateTime(2026, 4, 5),
  ),
  Transaction(
    title: '카페 투썸',
    category: '카페',
    amount: -6500,
    iconAsset: '☕',
    date: DateTime(2026, 4, 3),
  ),
  Transaction(
    title: '택시',
    category: '교통',
    amount: -12400,
    iconAsset: '🚕',
    date: DateTime(2026, 4, 2),
  ),
  Transaction(
    title: '온라인 쇼핑',
    category: '쇼핑',
    amount: -31490,
    iconAsset: '📦',
    date: DateTime(2026, 4, 1),
  ),
];

const List<String> recentSearches = ['스타벅스', '카페'];
const List<String> popularSearches = ['건강보험', '식비', '카페', '교통'];
