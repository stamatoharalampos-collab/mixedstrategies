DROP VIEW IF EXISTS Diadoxiko_P1_Leader;

CREATE VIEW Diadoxiko_P1_Leader AS 
SELECT 
    Leader,
    strategy_p1, 
    strategy_p2, 
    CONCAT(payoff_p1, ' , ', payoff_p2) AS SPNE1
FROM (
    SELECT 
        'Αποθέτης (P1)' AS Leader,
        strategy_p1, 
        strategy_p2, 
        payoff_p1, 
        payoff_p2,
        MAX(payoff_p1) OVER() as max_spne_p1
    FROM (
        SELECT 
            strategy_p1, 
            strategy_p2, 
            payoff_p1, 
            payoff_p2,
            MAX(payoff_p2) OVER(PARTITION BY strategy_p1) as max_p2 
        FROM game_theory
    ) AS P2_Best_Responses
    WHERE payoff_p2 = max_p2
) AS P1_Final_Decision
WHERE payoff_p1 = max_spne_p1;

DROP VIEW IF EXISTS Diadoxiko_P2_Leader;

CREATE VIEW Diadoxiko_P2_Leader AS 
SELECT 
    Leader,
    strategy_p1, 
    strategy_p2, 
    CONCAT(payoff_p1, ' , ', payoff_p2) AS SPNE2
FROM (
    SELECT 
        'Πελάτης (P2)' AS Leader,
        strategy_p1, 
        strategy_p2, 
        payoff_p1, 
        payoff_p2,
        MAX(payoff_p2) OVER() as max_spne_p2
    FROM (
        SELECT 
            strategy_p1, 
            strategy_p2, 
            payoff_p1, 
            payoff_p2,
            MAX(payoff_p1) OVER(PARTITION BY strategy_p2) as max_p1 
        FROM game_theory
    ) AS P1_Best_Responses
    WHERE payoff_p1 = max_p1
) AS P2_Final_Decision
WHERE payoff_p2 = max_spne_p2;

DROP VIEW IF EXISTS ALL_SEQUENTIAL_RESULTS;
CREATE VIEW ALL_SEQUENTIAL_RESULTS AS 
SELECT 
    Leader AS `Choose Leader`, 
    strategy_p1, 
    strategy_p2, 
    `SPNE1` AS `SPNE_Result`,
    'Repeated Decision Loop or One-Time?' AS Game_Type_Evaluation
FROM Diadoxiko_P1_Leader

UNION ALL

SELECT 
    Leader AS `Choose Leader`, 
    strategy_p1, 
    strategy_p2, 
    `SPNE2` AS `SPNE_Result`,
    'Repeated Decision Loop or One-Time?' AS Game_Type_Evaluation
FROM Diadoxiko_P2_Leader;

SELECT * FROM Diadoxiko_P1_Leader;
SELECT * FROM Diadoxiko_P2_Leader;
SELECT * FROM game_theory;
SELECT * FROM ALL_SEQUENTIAL_RESULTS;
