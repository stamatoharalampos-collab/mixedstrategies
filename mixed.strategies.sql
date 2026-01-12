select * from game_theory;
select max(payoff_p1) from game_theory WHERE strategy_p2='C';
select max(payoff_p1) from game_theory WHERE strategy_p2='D';
select max(payoff_p2) from game_theory WHERE strategy_p1='A';
select max(payoff_p2) from game_theory WHERE strategy_p1='B';
SELECT
  *,
  CASE
    WHEN payoff_p2 NOT IN (3.00, 4.00)
      THEN 'No Nash equilibrium'
    ELSE 'Nash equilibrium'
  END AS Nash_Result
FROM game_theory
ORDER BY strategy_p1, strategy_p2
LIMIT 1;
SELECT
  *,
  CASE
    WHEN payoff_p1 NOT IN (2.00, 3.00)
      THEN 'No Nash equilibrium'
    ELSE 'Nash equilibrium'
  END AS Nash_Result
FROM game_theory
ORDER BY strategy_p1, strategy_p2
LIMIT 1 OFFSET 1;
SELECT
  *,
  CASE
    WHEN payoff_p1 NOT IN (2.00, 3.00)
      THEN 'No Nash equilibrium'
    ELSE 'Nash equilibrium'
  END AS Nash_Result
FROM game_theory
ORDER BY strategy_p1, strategy_p2
LIMIT 1 OFFSET 2;
SELECT
  *,
  CASE
    WHEN payoff_p2 NOT IN (3.00, 4.00)
      THEN 'No Nash equilibrium'
    ELSE 'Nash equilibrium'
  END AS Nash_Result
FROM game_theory
ORDER BY strategy_p1, strategy_p2
LIMIT 1 OFFSET 3;
CREATE TABLE mixed_strategies (
    player_id INT,
    strategy  CHAR(1) ,
    probability DECIMAL(5,4) 
    );
select * from mixed_strategies;
Select if (strategy_p1 = 'A' , "P","1-p") from game_theory;
Select if (strategy_p2 = 'C' , "K","1-K") from game_theory;
SELECT
'2*k + 0*(1-k) = 1*k + 3*(1-k) => 2*k = 3 - 2*k => C(k)=3/4 , D(1-k)=1/4 (P2) AND 1*p + 4*(1-p) = 3*p + 0*(1-p) => 4 - 3*p = 3*p => A(p)=2/3 , B(1-p)=1/3 (P1)'
AS explanation;
INSERT INTO mixed_strategies (player_id, strategy, probability) VALUES
(1,'A',0.6667),
(1,'B',0.3333),
(2,'C',0.7500),
(2,'D',0.2500);
select * from mixed_strategies;
CREATE TABLE possibilities (
    AC_p1 DECIMAL(5,4),
    AD_p1 DECIMAL(5,4),
    BC_p1 DECIMAL(5,4),
    BD_p1 DECIMAL(5,4),
    CA_p2 DECIMAL(5,4),
    CB_p2 DECIMAL(5,4),
    DA_p2 DECIMAL(5,4),
    DB_P2 DECIMAL(5,4)
);
INSERT INTO possibilities VALUES
(
  0.6667 * 0.7500,  -- AC_p1
  0.6667 * 0.2500,  -- AD_p1
  0.3333 * 0.7500,  -- BC_p1
  0.3333 * 0.2500,  -- BD_p1
  0.7500 * 0.6667,  -- CA_p2
  0.7500 * 0.3333,  -- CB_p2
  0.2500 * 0.6667,  -- DA_p2
  0.2500 * 0.3333   -- DB_p2
);
select * from possibilities;
SELECT
  CONCAT(ROUND(AC_p1 * 100, 2), '%') AS AC_p1,
  CONCAT(ROUND(AD_p1 * 100, 2), '%') AS AD_p1,
  CONCAT(ROUND(BC_p1 * 100, 2), '%') AS BC_p1,
  CONCAT(ROUND(BD_p1 * 100, 2), '%') AS BD_p1,
  CONCAT(ROUND(CA_p2 * 100, 2), '%') AS CA_p2,
  CONCAT(ROUND(CB_p2 * 100, 2), '%') AS CB_p2,
  CONCAT(ROUND(DA_p2 * 100, 2), '%') AS DA_p2,
  CONCAT(ROUND(DB_p2 * 100, 2), '%') AS DB_p2
FROM possibilities;