DROP TABLE IF EXISTS game_theory;

CREATE TABLE game_theory (
    strategy_p1 CHAR(1),
    strategy_p2 CHAR(1),
    payoff_p1 DECIMAL(10,2),
    payoff_p2 DECIMAL(10,2)
);

INSERT INTO game_theory (strategy_p1, strategy_p2, payoff_p1, payoff_p2) VALUES
('A', 'C', 2000.00, 4000.00),
('A', 'D', 6000.00, 2000.00),
('B', 'C', 4000.00, 1000.00),
('B', 'D', 1000.00, 9000.00);

DROP VIEW IF EXISTS MaxPayoffs;

CREATE VIEW MaxPayoffs AS 
SELECT *,
       MAX(payoff_p1) OVER(PARTITION BY strategy_p2) as max_payoff_for_p1,
       MAX(payoff_p2) OVER(PARTITION BY strategy_p1) as max_payoff_for_p2
FROM game_theory;
DROP VIEW IF EXISTS PureNash;

CREATE VIEW PureNash AS 
SELECT strategy_p1, strategy_p2, payoff_p1, payoff_p2,
       CASE 
           WHEN payoff_p1 = max_payoff_for_p1 AND payoff_p2 = max_payoff_for_p2 
           THEN 'Pure Nash Equilibrium' 
           ELSE 'No Pure Nash' 
       END AS pure_nash_status
FROM MaxPayoffs;


-- 4. Δημιουργία του MixedCalculations View
DROP VIEW IF EXISTS MixedCalculations;

CREATE VIEW MixedCalculations AS 
SELECT 
    MAX(CASE WHEN strategy_p1='A' AND strategy_p2='C' THEN payoff_p1 END) as r11,
    MAX(CASE WHEN strategy_p1='A' AND strategy_p2='D' THEN payoff_p1 END) as r12,
    MAX(CASE WHEN strategy_p1='B' AND strategy_p2='C' THEN payoff_p1 END) as r21,
    MAX(CASE WHEN strategy_p1='B' AND strategy_p2='D' THEN payoff_p1 END) as r22,
    
    MAX(CASE WHEN strategy_p1='A' AND strategy_p2='C' THEN payoff_p2 END) as d11,
    MAX(CASE WHEN strategy_p1='A' AND strategy_p2='D' THEN payoff_p2 END) as d12,
    MAX(CASE WHEN strategy_p1='B' AND strategy_p2='C' THEN payoff_p2 END) as d21,
    MAX(CASE WHEN strategy_p1='B' AND strategy_p2='D' THEN payoff_p2 END) as d22
FROM game_theory;

DROP VIEW IF EXISTS MixedProbabilities;

CREATE VIEW MixedProbabilities AS 
SELECT 
    (d22 - d21) / NULLIF((d11 - d12 - d21 + d22), 0) AS p_prob,
    (r22 - r12) / NULLIF((r11 - r12 - r21 + r22), 0) AS q_prob,
    1 - ((d22 - d21) / NULLIF((d11 - d12 - d21 + d22), 0)) AS `1-p_prob`,
    1 - ((r22 - r12) / NULLIF((r11 - r12 - r21 + r22), 0)) AS `1-q_prob`
FROM MixedCalculations;

DROP VIEW IF EXISTS ALL_RESULT;

DROP VIEW IF EXISTS ALL_RESULT;
CREATE VIEW ALL_RESULT AS
SELECT 
    n.strategy_p1,
    n.strategy_p2,
    n.payoff_p1,
    n.payoff_p2,
    n.pure_nash_status AS pure_nash_result,
    
    CASE 
        WHEN m.p_prob IS NULL OR m.p_prob < 0 OR m.p_prob > 1 THEN '-'
        WHEN n.strategy_p1 = 'A' THEN 'p' 
        ELSE '1-p' 
    END AS p_variable,
    
    -- Έλεγχος για το p_probability
    CASE 
        WHEN m.p_prob IS NULL OR m.p_prob < 0 OR m.p_prob > 1 THEN '-'
        ELSE CONCAT(ROUND(CASE WHEN n.strategy_p1 = 'A' THEN m.p_prob ELSE (1 - m.p_prob) END * 100, 2), '%')
    END AS p_probability,
    
    -- Έλεγχος για το q_variable
    CASE 
        WHEN m.q_prob IS NULL OR m.q_prob < 0 OR m.q_prob > 1 THEN '-'
        WHEN n.strategy_p2 = 'C' THEN 'q' 
        ELSE '1-q' 
    END AS q_variable,
    
    -- Έλεγχος για το q_probability
    CASE 
        WHEN m.q_prob IS NULL OR m.q_prob < 0 OR m.q_prob > 1 THEN '-'
        ELSE CONCAT(ROUND(CASE WHEN n.strategy_p2 = 'C' THEN m.q_prob ELSE (1 - m.q_prob) END * 100, 2), '%')
    END AS q_probability
FROM PureNash n
CROSS JOIN MixedProbabilities m;

SELECT * FROM ALL_RESULT ORDER BY strategy_p1, strategy_p2;
SELECT * FROM MaxPayoffs;
SELECT * FROM MixedCalculations;
SELECT * FROM MixedProbabilities;
SELECT * FROM PureNash;
SELECT * FROM ALL_RESULT ORDER BY strategy_p1, strategy_p2;
