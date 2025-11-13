library ieee;
use ieee.std_logic_1164.all;

entity divisor_clk_1s is
    port (
        clk_in       : in  std_logic; -- Clock de entrada (assumindo 50MHz)
        rst_n        : in  std_logic; -- Reset assíncrono (ativo em '0')
        segundo_enable : out std_logic  -- Pulso de 1 ciclo de clock a cada segundo
    );
end entity divisor_clk_1s;

architecture rtl of divisor_clk_1s is

    -- Constante para o valor máximo da contagem.
    -- (50.000.000 - 1, pois contamos a partir de 0)
    constant MAX_COUNT : integer := 49_999_999;

    -- Sinal interno para o contador.
    signal contador : integer range 0 to MAX_COUNT;

begin

    -- Processo síncrono que implementa o contador
    process (clk_in, rst_n)
    begin
        -- 1. Lógica de Reset (Assíncrono, ativo em '0')
        if (rst_n = '0') then
            contador       <= 0;
            segundo_enable <= '0';

        -- 2. Lógica de Clock (Síncrona)
        elsif (rising_edge(clk_in)) then
            
            -- Por padrão, o enable fica em '0'
            segundo_enable <= '0';

            -- 3. Lógica do Contador
            -- Verifica se atingiu o valor máximo
            if (contador = MAX_COUNT) then
                contador       <= 0;       -- Reseta o contador
                segundo_enable <= '1'; -- GERA O PULSO!
            else
                -- Se não atingiu, apenas incrementa
                contador <= contador + 1;
            end if;
            
        end if;
    end process;

end architecture rtl;
