library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity main is
    port (
        ----------------------------------------------------------------------
        -- Controle
        ----------------------------------------------------------------------
        clk  : in  std_logic;   -- clock
        rst  : in  std_logic;   -- reset síncrono ou assíncrono

        ----------------------------------------------------------------------
        -- Entradas principais
        ----------------------------------------------------------------------
        se_type  : in  std_logic_vector(8 downto 0);   -- identifica o elemento sintático (até 512 tipos)
        -- varaivel auxilian : in 
        ----------------------------------------------------------------------
        -- Saídas de controle para o núcleo de binarização
        ----------------------------------------------------------------------
        formato     : out std_logic_vector(3 downto 0);  -- tipo de binarização (FL, EGK, TR, TB, Custom...)
        cMax        : out std_logic_vector(5 downto 0);  -- valor máximo (até 60 decimal)

        ----------------------------------------------------------------------
        -- Saídas auxiliares (opcionais para cálculos de cMax ou parâmetros)
        ----------------------------------------------------------------------
        se_value_a  : out std_logic_vector(15 downto 0); -- parâmetro auxiliar A (ex: goRicePar)
        se_value_b  : out std_logic_vector(15 downto 0); -- parâmetro auxiliar B (ex: cutoff)
        se_value_c  : out std_logic_vector(15 downto 0); -- parâmetro auxiliar C (reserva)
        se_value_d  : out std_logic_vector(15 downto 0)  -- parâmetro auxiliar D (reserva)
    );
end entity main;


architecture behavior of main is
begin
    process(se_type)
    begin

            case se_type is
                ------------------------------------------------------------------
                -- EXEMPLO: FL (Fixed Length)
                -- A maioria dos elementos sintáticos simples cai aqui flag cmax=1.
                ------------------------------------------------------------------
                when "000000001" | "000000010" | "000000011" | "000000100" | "000000101" | 
                    "000001011" | "000001100" | "000010000" | "000010100" | "000010101" |
                    "000010110" | "000010111" | "000011000" | "000011001" | "000011010" |
                    "000011011" | "000011100" | "000011101" | "000011110" | "000011111" |
                    "000100000" | "000100001" | "000100100" | "000100101" | "000100110" |
                    "000100111" | "000101010" | "000101011" | "000101100" | "000101111" |
                    "000110001" | "000110010" | "000110011" | "000110101" | "000110111" |
                    "000111000" | "000111011" | "000111100" | "000111101" | "000111110" |
                    "000111111" | "001000101" | "001000111" | "001001000" | "001001001" |
                    "001001011" | "001001100" | "001001101" | "001010000" | "001010001" |
                    "001010111" | "001011000" | "001011010" | "001011011" | "001011100" |
                    "001011101" | "001011111" | "001100000" | "001100010" | "001100011" |
                    "001101000" | "001101001" | "001101010" | "001101011" | "001101110" =>
                    formato    <= "0001";   -- FL
                    cMax       <= "000001";   -- cMax = 1 (valor máximo = 1) FLAG
                    se_value_a <= (others => '0');-- CRICEPARAM 
                    se_value_b <= (others => '0');--CUTOFF
                    se_value_c <= (others => '0');
                    se_value_d <= (others => '0');
                

                    --CMAX=31
                when "000010001"=>
                    formato    <= "0001";   -- FL
                    cMax       <= "011111";   -- cMax = 31 (valor máximo = 31)
                    se_value_a <= (others => '0');-- CRICEPARAM 
                    se_value_b <= (others => '0');--CUTOFF
                    se_value_c <= (others => '0');
                    se_value_d <= (others => '0');
                ------------------------------------------------------------------
                    --CMAX=3
                when "000010010"|"000010011"|"001001111" =>
                    formato    <= "0011";   -- TR
                    cMax       <= "000011";   -- cMax = 3 (valor máximo = 3)
                    se_value_a <= (others => '0');
                    se_value_b <= (others => '0');
                    se_value_c <= (others => '0');
                    se_value_d <= (others => '0');

                ------------------------------------------------------------------
                    --CMAX = 63
                when "001010011" =>-- 83
                    formato    <= "0001";   -- FL
                    cMax       <= "111111";   -- cMax = 63 (valor máximo = 63)
                    se_value_a <= (others => '0');-- CRICEPARAM 
                    se_value_b <= (others => '0');--CUTOFF
                    se_value_c <= (others => '0');
                    se_value_d <= (others => '0');

                
                ------------------------------------------------------------------
                -- TB (Truncated Binary)
                ------------------------------------------------------------------
                when "000000110" | "000000111" | "000100010" | "000101001" =>
                    formato    <= "0010";   --TB
                    cmax       <= "111101";   -- cMax = 61 (valor máximo = 61)
                    se_value_a <= (others => '0');-- CRICEPARAM
                    se_value_b <= (others => '0');--CUTOFF
                    se_value_c <= (others => '0');
                    se_value_d <= (others => '0');
            ----------------------------------------------------------------------
                -- EGK (Exponential-Golomb-K) eg0
                ----------------------------------------------------------------------
                when "001000011" | "001000010" =>
                    formato    <= "0100";   -- EGK
                    cMax       <= "000000";   -- cMax = 63 (valor máximo = 63)
                    se_value_a <= "0000000000000000";-- CRICEPARAM k=0
                    se_value_b <= (others => '0');--CUTOFF
                    se_value_c <= (others => '0');
                    se_value_d <= (others => '0');
                    --eg5
                when "001001010" =>-- 74
                    formato    <= "0100";   -- EGK
                    cMax       <= "000000";   -- cMax = 63 (valor máximo = 63)
                    se_value_a <= "0000000000000101";-- CRICEPARAM k=5
                    se_value_b <= (others => '0');--CUTOFF
                    se_value_c <= (others => '0');
                    se_value_d <= (others => '0');

                ------------------------------------------------------------------
                --TR (Truncated Rice)
                ------------------------------------------------------------------
                when "000001000" | "000001001" | "000001010" | "000001101" | "000001110" | "000001111" | "000100011" |
                     "000101000" | "000101101" | "000110100" | "000110110" | "000111001" | "000111010" | "001000000" | "001000001" |
                     "001001110" | "001010010" | "001010100" | "001010101" | "001010110" | "001100001" | "001100100" | "001100101" =>
                    formato    <= "0011";   -- TR
                    cMax       <= "000000";   -- cMax = 63 (valor máximo = 63)
                    se_value_a <= "0000000000000000";-- CRICEPARAM 
                    se_value_b <= "0000000000000101";--CUTOFF 5
                    se_value_c <= (others => '0');
                    se_value_d <= (others => '0');
                ------------------------------------------------------------------
                -- CUSTOM 1 (intra_chroma_pred_mode)
                ------------------------------------------------------------------
                -- manda somente o Elemento Sintático específico para binarização customizada
                when "000101110"=>
                    formato    <= "0101";   -- CUSTOM 1
                    cMax       <= "000000";   -- cMax = 3 (valor máximo = 3)
                    se_value_a <= (others => '0');
                    se_value_b <= (others => '0');
                    se_value_c <= (others => '0');
                    se_value_d <= (others => '0');
                ------------------------------------------------------------------
                -- CUSTOM 2 (inter_pred_idc)  PRECISO REVER POIS ALTERA O VALOR 
                ------------------------------------------------------------------
                when "000110000"=>
                    formato    <= "0110";   -- CUSTOM 2
                    cMax       <= "000000";   -- cMax = 2 (valor máximo = 2)
                    se_value_a <= (others => '0');--cbWidth
                    se_value_b <= (others => '0');--cbHeight
                    se_value_c <= (others => '0');
                    se_value_d <= (others => '0');

                ------------------------------------------------------------------
                -- custom 3 (cu_qp_delta_abs)
                when "001011110"=>
                    formato    <= "0111";   -- CUSTOM 3
                    cMax       <= "000000";   -- cMax = 15 (valor máximo = 15)
                    se_value_a <= (others => '0');
                    se_value_b <= (others => '0');
                    se_value_c <= (others => '0');
                    se_value_d <= (others => '0');
                ------------------------------------------------------------------
                -- custom 9.3.3.11 e 9.3.3.12  abs e dec
                when "001101100" | "001101101" =>
                    formato    <= "0011";   -- utiliza tr 
                    cMax       <= "000000";   -- cMax = 15 (valor máximo = 15)
                    se_value_a <= "0000000000000011";-- CRICEPARAM 
                    se_value_b <= "0000000000000101";--CUTOFF 5
                    se_value_c <= (others => '0');
                    se_value_d <= (others => '0');
                ------------------------------------------------
                --9.3.3.13
                when "001000110"=>
                    formato    <= "0010";   -- CUSTOM 4 /TB
                    cMax       <= "111101";   -- cMax = 15 (valor máximo = 15)
                    se_value_a <= (others => '0');
                    se_value_b <= (others => '0');
                    se_value_c <= (others => '0');
                    se_value_d <= (others => '0');
                ------------------------------------------------------------------
                -- 9.3.3.14   

                when "001011001"=>--pergunta pro professor se uso 5 no cutoff ou 0
                    formato    <= "0011";   -- CUSTOM 5/TR
                    cMax       <= "000000";   -- cMax = 15 (valor máximo = 15)
                    se_value_a <= "0000000000000001";--criceParam
                    se_value_b <= "0000000000000101";--CUTOFF
                    se_value_c <= (others => '0');
                    se_value_d <= (others => '0');
                when others =>
                    formato    <= "0000";   -- Indefinido
                    cMax       <= (others => '0');
                    se_value_a <= (others => '0');
                    se_value_b <= (others => '0');
                    se_value_c <= (others => '0');
                    se_value_d <= (others => '0');
            end case;
           

        end process;

end architecture behavior;