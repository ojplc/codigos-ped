library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all; -- Para to_unsigned

entity TIMER is
    port (
        -- Entradas
        clk_in        : in  std_logic;
        btn_start     : in  std_logic;
        btn_stop      : in  std_logic;
        btn_reset     : in  std_logic;
        
        -- Saídas
        anodos_out    : out std_logic_vector(2 downto 0);
        segmentos_out : out std_logic_vector(6 downto 0)
    );
end entity TIMER;

architecture rtl of TIMER is

    -- 2. DECLARAÇÃO DE "SINAIS" (Os "fios" internos)
    
    -- Sinais para conectar os módulos
    signal s_enable_1s : std_logic;
    signal s_minutos   : std_logic_vector(3 downto 0);
    signal s_sec_dez   : std_logic_vector(3 downto 0);
    signal s_sec_uni   : std_logic_vector(3 downto 0);
    signal s_bcd_muxed : std_logic_vector(3 downto 0);
    signal s_anodos    : std_logic_vector(2 downto 0);
    signal s_segmentos : std_logic_vector(6 downto 0);
    
    -- CORREÇÃO AQUI: Sinais para os registradores do contador

    signal r_minutos : integer range 0 to 9 := 0;
    signal r_sec_dez : integer range 0 to 5 := 0;
    signal r_sec_uni : integer range 0 to 9 := 0;
    signal r_running : std_logic := '0';

begin

    -- 3. LÓGICA DO CRONÔMETRO (O "CÉREBRO")
    
    -- As declarações "signal r_..." foram REMOVIDAS daqui
    process (clk_in, btn_reset)
    begin
        if (btn_reset = '0') then -- Reset assíncrono
            r_minutos <= 0;
            r_sec_dez <= 0;
            r_sec_uni <= 0;
            r_running <= '0';
            
        elsif (rising_edge(clk_in)) then -- Lógica síncrona
            
            -- Lógica de Controle (sem debouncer)
            if (btn_start = '0') then
                r_running <= '1';
            elsif (btn_stop = '0') then
                r_running <= '0';
            end if;
            
            -- Lógica do Contador (só atualiza se r_running='1' e s_enable_1s='1')
            if (r_running = '1' and s_enable_1s = '1') then
                if (r_sec_uni = 9) then
                    r_sec_uni <= 0;
                    if (r_sec_dez = 5) then
                        r_sec_dez <= 0;
                        if (r_minutos = 9) then
                            r_minutos <= 0;
                        else
                            r_minutos <= r_minutos + 1;
                        end if;
                    else
                        r_sec_dez <= r_sec_dez + 1;
                    end if;
                else
                    r_sec_uni <= r_sec_uni + 1;
                end if;
            end if;
        end if;
    end process; -- Fim do processo principal
    
    
    -- Processo Combinacional de Conversão (executa sempre que 'r_' mudar)
    -- Converte os contadores para BCD (para o multiplexador)
    s_minutos <= std_logic_vector(to_unsigned(r_minutos, 4));
    s_sec_dez <= std_logic_vector(to_unsigned(r_sec_dez, 4));
    s_sec_uni <= std_logic_vector(to_unsigned(r_sec_uni, 4));
        


    -- 4. INSTANCIAÇÃO (MONTAGEM DOS COMPONENTES)

    -- Instância 1: Divisor de Clock para 1Hz
    U1_Divisor_1s : entity work.divisor_clk_1s
        port map (
            clk_in         => clk_in,
            rst_n          => btn_reset,
            segundo_enable => s_enable_1s
        );

    -- Instância 2: Multiplexador de Display
    U2_Mux_Display : entity work.mux_display
        port map (
            clk_in       => clk_in,
            rst_n        => btn_reset,
            min_in       => s_minutos,
            sec_dez_in   => s_sec_dez,
            sec_uni_in   => s_sec_uni,
            anodos_out   => s_anodos,
            bcd_out      => s_bcd_muxed
        );

    -- Instância 3: Codificador 7 Segmentos
    U3_Codificador_7seg : entity work.codificador_7seg
        port map (
            bcd_in        => s_bcd_muxed,
            segmentos_out => s_segmentos
        );

    -- Conexão final das saídas
    anodos_out    <= s_anodos;
    segmentos_out <= s_segmentos;

end architecture rtl;