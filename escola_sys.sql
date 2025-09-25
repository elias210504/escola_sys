CREATE DATABASE IF NOT EXISTS escola;
USE escola;

CREATE TABLE alunos (
    id_aluno INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL
);

CREATE TABLE professores (
    id_professor INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL
);

CREATE TABLE disciplinas (
    id_disciplina INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL
);

CREATE TABLE turmas (
    id_turma INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(50) NOT NULL
);

CREATE TABLE turma_disciplinas (
    id_turma_disciplina INT AUTO_INCREMENT PRIMARY KEY,
    id_turma INT NOT NULL,
    id_disciplina INT NOT NULL,
    id_professor INT NOT NULL,
    FOREIGN KEY (id_turma) REFERENCES turmas(id_turma),
    FOREIGN KEY (id_disciplina) REFERENCES disciplinas(id_disciplina),
    FOREIGN KEY (id_professor) REFERENCES professores(id_professor)
);

CREATE TABLE matriculas (
    id_matricula INT AUTO_INCREMENT PRIMARY KEY,
    id_aluno INT NOT NULL,
    id_turma INT NOT NULL,
    FOREIGN KEY (id_aluno) REFERENCES alunos(id_aluno),
    FOREIGN KEY (id_turma) REFERENCES turmas(id_turma),
    UNIQUE KEY uq_aluno_turma (id_aluno, id_turma)
);

CREATE TABLE avaliacoes (
    id_avaliacao INT AUTO_INCREMENT PRIMARY KEY,
    id_turma_disciplina INT NOT NULL,
    nome VARCHAR(80) NOT NULL,
    FOREIGN KEY (id_turma_disciplina) REFERENCES turma_disciplinas(id_turma_disciplina)
);

CREATE TABLE presencas (
    id_presenca INT AUTO_INCREMENT PRIMARY KEY,
    id_matricula INT NOT NULL,
    id_turma_disciplina INT NOT NULL,
    data DATE NOT NULL,
    presente TINYINT(1) NOT NULL,
    FOREIGN KEY (id_matricula) REFERENCES matriculas(id_matricula),
    FOREIGN KEY (id_turma_disciplina) REFERENCES turma_disciplinas(id_turma_disciplina)
);

CREATE TABLE notas (
    id_nota INT AUTO_INCREMENT PRIMARY KEY,
    id_avaliacao INT NOT NULL,
    id_matricula INT NOT NULL,
    nota DECIMAL(5,2) NOT NULL,
    FOREIGN KEY (id_avaliacao) REFERENCES avaliacoes(id_avaliacao),
    FOREIGN KEY (id_matricula) REFERENCES matriculas(id_matricula)
);

USE escola;

INSERT INTO turmas (nome) VALUES
('Turma A'),('Turma B'),('Turma C'),('Turma D'),('Turma E'),('Turma F');

WITH RECURSIVE seq AS (
  SELECT 1 AS n
  UNION ALL
  SELECT n+1 FROM seq WHERE n < 60
)
INSERT INTO alunos (nome)
SELECT CONCAT('Aluno ', n) FROM seq;

INSERT INTO professores (nome) VALUES
('Prof. Carlos'),('Prof. Ana'),('Prof. João'),('Prof. Maria'),
('Prof. Pedro'),('Prof. Laura'),('Prof. Marcos'),('Prof. Luiza'),
('Prof. Ricardo'),('Prof. Beatriz'),('Prof. Felipe'),('Prof. Júlia');

INSERT INTO disciplinas (nome) VALUES
('Matemática'),('Português'),('História'),('Geografia'),
('Física'),('Química'),('Biologia'),('Inglês'),
('Educação Física'),('Arte');

INSERT INTO matriculas (id_aluno, id_turma)
SELECT id_aluno, CEIL(id_aluno/10) FROM alunos;

INSERT INTO turma_disciplinas (id_turma, id_disciplina, id_professor)
SELECT t.id_turma, d.id_disciplina, p.id_professor
FROM turmas t
JOIN disciplinas d ON d.id_disciplina <= 5
JOIN professores p ON p.id_professor <= 4;

INSERT INTO avaliacoes (id_turma_disciplina, nome)
SELECT td.id_turma_disciplina, CONCAT('Avaliação ', v.ord)
FROM turma_disciplinas td
JOIN (SELECT 1 AS ord UNION ALL SELECT 2 UNION ALL SELECT 3) v;

WITH RECURSIVE dias AS (
  SELECT 0 AS n
  UNION ALL
  SELECT n+1 FROM dias WHERE n < 9
)
INSERT INTO presencas (id_matricula, id_turma_disciplina, data, presente)
SELECT m.id_matricula, td.id_turma_disciplina,
       DATE_ADD('2025-03-01', INTERVAL dias.n DAY),
       IF(RAND() < 0.85, 1, 0)
FROM matriculas m
JOIN turma_disciplinas td ON td.id_turma = m.id_turma
JOIN dias;

INSERT INTO notas (id_avaliacao, id_matricula, nota)
SELECT av.id_avaliacao, m.id_matricula, ROUND(RAND()*10,2)
FROM avaliacoes av
JOIN turma_disciplinas td ON av.id_turma_disciplina = td.id_turma_disciplina
JOIN matriculas m ON m.id_turma = td.id_turma;

SELECT a.id_aluno, a.nome AS aluno, t.id_turma, t.nome AS turma,
       d.id_disciplina, d.nome AS disciplina,
       (COUNT(p.id_presenca) - SUM(p.presente)) AS total_faltas
FROM presencas p
JOIN matriculas m ON p.id_matricula = m.id_matricula
JOIN alunos a ON m.id_aluno = a.id_aluno
JOIN turma_disciplinas td ON p.id_turma_disciplina = td.id_turma_disciplina
JOIN disciplinas d ON td.id_disciplina = d.id_disciplina
JOIN turmas t ON m.id_turma = t.id_turma
GROUP BY a.id_aluno, a.nome, t.id_turma, t.nome, d.id_disciplina, d.nome
ORDER BY total_faltas DESC;

SELECT a.id_aluno, a.nome AS aluno, t.id_turma, t.nome AS turma,
       d.id_disciplina, d.nome AS disciplina,
       ROUND(100.0 * SUM(p.presente) / COUNT(p.id_presenca), 2) AS taxa_presenca_percent
FROM presencas p
JOIN matriculas m ON p.id_matricula = m.id_matricula
JOIN alunos a ON m.id_aluno = a.id_aluno
JOIN turma_disciplinas td ON p.id_turma_disciplina = td.id_turma_disciplina
JOIN disciplinas d ON td.id_disciplina = d.id_disciplina
JOIN turmas t ON m.id_turma = t.id_turma
GROUP BY a.id_aluno, a.nome, t.id_turma, t.nome, d.id_disciplina, d.nome;

SELECT a.id_aluno, a.nome AS aluno, t.id_turma, t.nome AS turma,
       d.id_disciplina, d.nome AS disciplina,
       ROUND(AVG(n.nota), 2) AS media_final
FROM notas n
JOIN avaliacoes av ON n.id_avaliacao = av.id_avaliacao
JOIN turma_disciplinas td ON av.id_turma_disciplina = td.id_turma_disciplina
JOIN disciplinas d ON td.id_disciplina = d.id_disciplina
JOIN matriculas m ON n.id_matricula = m.id_matricula
JOIN alunos a ON m.id_aluno = a.id_aluno
JOIN turmas t ON m.id_turma = t.id_turma
GROUP BY a.id_aluno, a.nome, t.id_turma, t.nome, d.id_disciplina, d.nome;

WITH medias_aluno_turma AS (
  SELECT m.id_turma, a.id_aluno, a.nome, AVG(n.nota) AS media
  FROM notas n
  JOIN matriculas m ON n.id_matricula = m.id_matricula
  JOIN alunos a ON m.id_aluno = a.id_aluno
  GROUP BY m.id_turma, a.id_aluno, a.nome
)
SELECT mat.id_turma, t.nome AS turma, mat.id_aluno, mat.nome AS aluno, ROUND(mat.media,2) AS media
FROM medias_aluno_turma mat
JOIN (
   SELECT id_turma, MAX(media) AS max_media
   FROM medias_aluno_turma
   GROUP BY id_turma
) mx ON mat.id_turma = mx.id_turma AND mat.media = mx.max_media
JOIN turmas t ON mat.id_turma = t.id_turma
ORDER BY mat.id_turma;

SET @id_turma_escolhida := 1;
SELECT a.id_aluno, a.nome AS aluno, ROUND(AVG(n.nota),2) AS media,
       1 + (SELECT COUNT(DISTINCT AVG2)
            FROM (
               SELECT AVG(n2.nota) AS AVG2
               FROM notas n2
               JOIN matriculas m2 ON n2.id_matricula = m2.id_matricula
               WHERE m2.id_turma = @id_turma_escolhida
               GROUP BY m2.id_aluno
            ) tmp
            WHERE tmp.AVG2 > AVG(n.nota)
       ) AS ranking_pos
FROM notas n
JOIN matriculas m ON n.id_matricula = m.id_matricula
JOIN alunos a ON m.id_aluno = a.id_aluno
WHERE m.id_turma = @id_turma_escolhida
GROUP BY a.id_aluno, a.nome
ORDER BY media DESC;

SELECT d.id_disciplina, d.nome AS disciplina,
       ROUND(100.0 * SUM(CASE WHEN p.presente = 0 THEN 1 ELSE 0 END) / COUNT(p.id_presenca), 2) AS taxa_falta_percent
FROM presencas p
JOIN turma_disciplinas td ON p.id_turma_disciplina = td.id_turma_disciplina
JOIN disciplinas d ON td.id_disciplina = d.id_disciplina
GROUP BY d.id_disciplina, d.nome
ORDER BY taxa_falta_percent DESC;

SELECT pr.id_professor, pr.nome AS professor,
       COUNT(DISTINCT td.id_turma) AS qtd_turmas
FROM turma_disciplinas td
JOIN professores pr ON td.id_professor = pr.id_professor
GROUP BY pr.id_professor, pr.nome
ORDER BY qtd_turmas DESC
LIMIT 1;

SELECT t.id_turma, t.nome AS turma, ROUND(AVG(n.nota),2) AS media_geral
FROM notas n
JOIN matriculas m ON n.id_matricula = m.id_matricula
JOIN turmas t ON m.id_turma = t.id_turma
GROUP BY t.id_turma, t.nome
HAVING AVG(n.nota) < 6.0
ORDER BY media_geral ASC;

SELECT a.id_aluno, a.nome AS aluno, t.id_turma, t.nome AS turma, d.id_disciplina, d.nome AS disciplina,
       ROUND(100.0 * SUM(p.presente) / COUNT(p.id_presenca), 2) AS taxa_presenca
FROM presencas p
JOIN matriculas m ON p.id_matricula = m.id_matricula
JOIN alunos a ON m.id_aluno = a.id_aluno
JOIN turma_disciplinas td ON p.id_turma_disciplina = td.id_turma_disciplina
JOIN disciplinas d ON td.id_disciplina = d.id_disciplina
JOIN turmas t ON m.id_turma = t.id_turma
GROUP BY a.id_aluno, a.nome, t.id_turma, t.nome, d.id_disciplina, d.nome
HAVING ROUND(100.0 * SUM(p.presente) / COUNT(p.id_presenca), 2) < 75.0
ORDER BY taxa_presenca ASC;

SELECT av.id_avaliacao, av.nome AS avaliacao,
       d.nome AS disciplina, t.nome AS turma,
       ROUND(AVG(n.nota),2) AS media,
       ROUND(MIN(n.nota),2) AS min_nota,
       ROUND(MAX(n.nota),2) AS max_nota,
       ROUND(STDDEV(n.nota),2) AS desvio_padrao
FROM notas n
JOIN avaliacoes av ON n.id_avaliacao = av.id_avaliacao
JOIN turma_disciplinas td ON av.id_turma_disciplina = td.id_turma_disciplina
JOIN turmas t ON td.id_turma = t.id_turma
JOIN disciplinas d ON td.id_disciplina = d.id_disciplina
GROUP BY av.id_avaliacao, av.nome, d.nome, t.nome
ORDER BY av.id_avaliacao;

SELECT a.id_aluno, a.nome AS aluno, ROUND(AVG(n.nota),2) AS media_global
FROM notas n
JOIN matriculas m ON n.id_matricula = m.id_matricula
JOIN alunos a ON m.id_aluno = a.id_aluno
GROUP BY a.id_aluno, a.nome
ORDER BY media_global DESC
LIMIT 3;
