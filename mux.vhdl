library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity mux is
    port (
        
        formato     : in std_logic_vector(3 downto 0);  -- tipo de binarização (FL, EGK, TR, TB, Custom...)
        -- todas as saidas das minhas binarizações
        se_value_f_mux_fl : in std_logic_vector(31 downto 0);
        se_value_f_mux_egk : in std_logic_vector(31 downto 0);
        se_value_f_mux_tr : in std_logic_vector(31 downto 0);
        se_value_f_mux_tb : in std_logic_vector(31 downto 0);
        se_value_f_mux_custom3 : in std_logic_vector(31 downto 0);
        se_value_f_mux_custom2 : in std_logic_vector(31 downto 0);
        se_value_f_custom1 : in std_logic_vector(31 downto 0);

        number_bins_mux_fl : in std_logic_vector(7 downto 0);
        number_bins_mux_egk : in std_logic_vector(7 downto 0);
        number_bins_mux_tr : in std_logic_vector(15 downto 0);
        number_bins_mux_tb : in std_logic_vector(7 downto 0);
        number_bins_mux_custom3 : in std_logic_vector(7 downto 0);
        number_bins_mux_custom2 : in std_logic_vector(7 downto 0);
        number_bins_custom1 : in std_logic_vector(7 downto 0);
        -- saída selecionada
        se_value_f : out std_logic_vector(31 downto 0);
        number_bins : out std_logic_vector(15 downto 0)



        
    );

end entity mux;

architecture behavior of mux is
    begin
    -- Sinais internos para seleção do formato
    se_value_f<= 
        se_value_f_mux_fl       when formato = "0001" else  -- FL
        se_value_f_mux_tb       when formato = "0010" else  -- TB
        se_value_f_mux_tr       when formato = "0011" else  -- TR
        se_value_f_mux_egk      when formato = "0100" else  -- EGK
        se_value_f_custom1      when formato = "0101" else  -- Custom1
        se_value_f_mux_custom2  when formato = "0110" else  -- Custom2
        se_value_f_mux_custom3  when formato = "0111" else  -- Custom3
        (others => '0');                                     -- default

    number_bins <=
    ("00000000" & number_bins_mux_fl)       when formato = "0001" else  -- FL
    ("00000000" & number_bins_mux_tb)       when formato = "0010" else  -- TB
    number_bins_mux_tr                      when formato = "0011" else  -- TR (já tem 16 bits)
    ("00000000" & number_bins_mux_egk)      when formato = "0100" else  -- EGK
    ("00000000" & number_bins_custom1)      when formato = "0101" else  -- Custom1
    ("00000000" & number_bins_mux_custom2)  when formato = "0110" else  -- Custom2
    ("00000000" & number_bins_mux_custom3)  when formato = "0111" else  -- Custom3
    (others => '0');

end architecture behavior;