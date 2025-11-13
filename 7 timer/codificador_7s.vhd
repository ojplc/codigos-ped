library ieee;
use ieee.std_logic_1164.all;

entity codificador_7seg is
    port (
        -- Entrada: Um número de 4 bits (de 0000 a 1001)
        bcd_in        : in  std_logic_vector(3 downto 0); 
        
        -- Saída: Os 7 sinais para os segmentos (ativo-baixo)
        -- Mapeamento: (g, f, e, d, c, b, a)
        segmentos_out : out std_logic_vector(6 downto 0)  
    );
end entity codificador_7seg;

architecture rtl of codificador_7seg is
begin

    -- Processo combinacional (usando 'case')
    process (bcd_in)
    begin
        case bcd_in is
            
            -- "gfedcba" -> '0' = ACESO, '1' = APAGADO
            
            when "0000" => segmentos_out <= "1000000"; -- 0
            when "0001" => segmentos_out <= "1111001"; -- 1
            when "0010" => segmentos_out <= "0100100"; -- 2
            when "0011" => segmentos_out <= "0110000"; -- 3
            when "0100" => segmentos_out <= "0011001"; -- 4
            when "0101" => segmentos_out <= "0010010"; -- 5
            when "0110" => segmentos_out <= "0000010"; -- 6
            when "0111" => segmentos_out <= "1111000"; -- 7
            when "1000" => segmentos_out <= "0000000"; -- 8
            when "1001" => segmentos_out <= "0010000"; -- 9
            
            when others => segmentos_out <= "1111111"; -- Apagado
                
        end case;
    end process;

end architecture rtl;
