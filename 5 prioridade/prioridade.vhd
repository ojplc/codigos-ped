LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY prioridade IS
	PORT(
	p0: IN STD_LOGIC;
	p1: IN STD_LOGIC;
	p2: IN STD_LOGIC;
	p3: IN STD_LOGIC;
	
	x1: OUT STD_LOGIC;
	x0: OUT STD_LOGIC;
	int: OUT STD_LOGIC
	);
END prioridade;

ARCHITECTURE behavior OF prioridade IS 
BEGIN 
	PROCESS (p0, p1, p2, p3)
	BEGIN
	-- INVERTE OS SINAIS POIS O NIVEL 1 E O DE REPOUSO
		x1 <= p0 AND p1;
		x0 <= (p0 AND NOT(p1)) OR (p2 AND p0);
		int <= NOT(p1) OR NOT(p2) OR NOT(p3) OR NOT(p0);
	END PROCESS;
END behavior;