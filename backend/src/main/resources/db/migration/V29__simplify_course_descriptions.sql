UPDATE courses
SET description = replace(description, ' theo danh sách PREP', '')
WHERE code IN ('HANYU_1A', 'HSK2_V3', 'HSK4_V3')
  AND description LIKE '% theo danh sách PREP%';
