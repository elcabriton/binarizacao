library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity FL is
    port (
        ----------------------------------------------------------------------
        -- Entradas principais
        ----------------------------------------------------------------------
        clk         : in  std_logic;
        rst         : in  std_logic;
        se_value    : in  std_logic_vector(15 downto 0);
        cMax        : in  std_logic_vector(5 downto 0);  -- valor máximo do símbolo

        ----------------------------------------------------------------------
        -- Saídas padronizadas
        ----------------------------------------------------------------------
        se_value_f  : out std_logic_vector(31 downto 0);
        number_bins : out std_logic_vector(7 downto 0)
    );
end entity FL;


architecture behavior of FL is
    signal cmax_u       : unsigned(6 downto 0);  -- 7 bits
    signal cmax_plus1   : unsigned(6 downto 0);
    signal fixedLength  : unsigned(4 downto 0);
begin
    -- cMax → +1
    cmax_u     <= resize(unsigned(cMax), 7);
    cmax_plus1 <= cmax_u + 1;

    -- Detector de bit mais significativo em '1'
process(cmax_u)
begin
    if    cmax_u >= 128 then
        fixedLength <= to_unsigned(8, 5);
    elsif cmax_u >= 64 then
        fixedLength <= to_unsigned(7, 5);
    elsif cmax_u >= 32 then
        fixedLength <= to_unsigned(6, 5);
    elsif cmax_u >= 16 then
        fixedLength <= to_unsigned(5, 5);
    elsif cmax_u >= 8 then
        fixedLength <= to_unsigned(4, 5);
    elsif cmax_u >= 4 then
        fixedLength <= to_unsigned(3, 5);
    elsif cmax_u >= 2 then
        fixedLength <= to_unsigned(2, 5);
    else
        fixedLength <= to_unsigned(1, 5);
    end if;
end process;


    number_bins <= std_logic_vector(resize(fixedLength, 8));
    se_value_f  <= (31 downto 16 => '0') & se_value;
end architecture behavior;
