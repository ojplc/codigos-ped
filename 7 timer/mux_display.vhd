library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mux_display is
    port (
        -- Entradas
        clk_in       : in  std_logic; -- Clock principal (50 MHz)
        rst_n        : in  std_logic; -- Reset (ativo-baixo)
        
        -- Dados BCD vindo dos contadores de tempo
        min_in       : in  std_logic_vector(3 downto 0);
        sec_dez_in   : in  std_logic_vector(3 downto 0);
        sec_uni_in   : in  std_logic_vector(3 downto 0);
        
        -- Saídas
        anodos_out   : out std_logic_vector(2 downto 0); -- Etapa 3 (Ativo-Baixo)
        bcd_out      : out std_logic_vector(3 downto 0)  -- Etapa 4
    );
end entity mux_display;

architecture rtl of mux_display is

    -- Divisor de clock para a multiplexação (50MHz / 25.000 = 2.000 Hz)
    constant REFRESH_COUNT_MAX : integer := 24_999;
    
    signal refresh_counter : integer range 0 to REFRESH_COUNT_MAX;
    
    -- Seletor de display ("00"=Min, "01"=Dez, "10"=Uni)
    signal sel_display : std_logic_vector(1 downto 0);

begin

    -- Processo 1: Lógica Síncrona (Controla o ciclo)
    process (clk_in, rst_n)
    begin
        if (rst_n = '0') then
            refresh_counter <= 0;
            sel_display     <= "00";
            
        elsif (rising_edge(clk_in)) then
            
            if (refresh_counter = REFRESH_COUNT_MAX) then
                refresh_counter <= 0;
                
                -- Avança para o próximo display
                if (sel_display = "10") then
                    sel_display <= "00";
                elsif (sel_display = "01") then
                    sel_display <= "10";
                else -- era "00"
                    sel_display <= "01";
                end if;
                
            else
                refresh_counter <= refresh_counter + 1;
            end if;
            
        end if;
    end process;
    

    -- Processo 2: Lógica Combinacional (Define as saídas)
    process (sel_display, min_in, sec_dez_in, sec_uni_in)
    begin
        case sel_display is
        
            when "00" => -- Display de MINUTOS
                bcd_out    <= min_in;
                anodos_out <= "011"; -- Ativa Anodo 2 (Min)
                
            when "01" => -- Display de DEZENA DE SEGUNDO
                bcd_out    <= sec_dez_in;
                anodos_out <= "101"; -- Ativa Anodo 1 (Dez)
                
            when "10" => -- Display de UNIDADE DE SEGUNDO
                bcd_out    <= sec_uni_in;
                anodos_out <= "110"; -- Ativa Anodo 0 (Uni)
                
            when others => -- Estado "11" (não usado)
                bcd_out    <= "1111";
                anodos_out <= "111"; -- Todos anodos desligados
                
        end case;
    end process;

end architecture rtl;
