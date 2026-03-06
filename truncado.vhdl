library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity TB is
    port (
        clk         : in  std_logic;
        rst         : in  std_logic;
        symbol      : in  std_logic_vector(15 downto 0);
        numSymbols  : in  std_logic_vector(5 downto 0);
        se_value_f  : out std_logic_vector(31 downto 0);
        number_bins : out std_logic_vector(7 downto 0)
    );
end entity TB;

architecture behavior of TB is
    signal val, b, val_minus_b : unsigned(15 downto 0);
    signal thresh              : unsigned(7 downto 0);
begin
    ----------------------------------------------------------------------
    -- Cálculo de val, b e val_minus_b (combinacional)
    ----------------------------------------------------------------------
    val         <= shift_left(to_unsigned(1, 16), to_integer(thresh));
    b           <= unsigned(numSymbols) - val;
    val_minus_b <= val - b;

    ----------------------------------------------------------------------
    -- Saídas combinacionais (usando WHEN / ELSE)
    ----------------------------------------------------------------------
    se_value_f <= std_logic_vector(resize(unsigned(symbol), 32))
        when (unsigned(symbol) < val_minus_b)
        else std_logic_vector(resize(unsigned(symbol) + val - b, 32));

    number_bins <= std_logic_vector(thresh)
        when (unsigned(symbol) < val_minus_b)
        else std_logic_vector(thresh + 1);

    ----------------------------------------------------------------------
    -- Process síncrono (somente para o cálculo do thresh e reset)
    ----------------------------------------------------------------------
    process (clk)
    begin
        if rst = '1' then
            thresh <= (others => '0');
        elsif rising_edge(clk) then
            if unsigned(numSymbols) > 32 then
                thresh <= to_unsigned(5, 8);
            elsif unsigned(numSymbols) > 16 then
                thresh <= to_unsigned(4, 8);
            elsif unsigned(numSymbols) > 8 then
                thresh <= to_unsigned(3, 8);
            elsif unsigned(numSymbols) > 4 then
                thresh <= to_unsigned(2, 8);
            else
                thresh <= to_unsigned(1, 8);
            end if;
        end if;
    end process;
end architecture behavior;
