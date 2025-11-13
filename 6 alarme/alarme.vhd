LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY alarme IS
	PORT(
		Porta: IN STD_LOGIC;
		Ignicao: IN STD_LOGIC;
		Farois: IN STD_LOGIC;
		
		som: OUT STD_LOGIC	
	);
END alarme;


ARCHITECTURE behavior OF alarme IS 
BEGIN 

	PROCESS(Porta, Ignicao, Farois)
	BEGIN
	--- inverter entradas pois 1 é repouso
		som <= (Ignicao AND NOT(Farois)) OR (NOT(Ignicao) AND NOT(Porta));
	END PROCESS;
END behavior;