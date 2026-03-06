library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity EGK is
    port (
        se_value    : in  std_logic_vector(15 downto 0);
        k_value     : in  std_logic_vector(2 downto 0);   -- 000 = EG0, 101 = EG5
        se_value_f  : out std_logic_vector(31 downto 0);
        number_bins : out std_logic_vector(7 downto 0);
        clk         : in  std_logic;
        rst         : in  std_logic
    );
end entity;

architecture behavior of EGK is
    signal symbol        : unsigned(15 downto 0);

    -- EG0
    signal eg0_pre_ones  : unsigned(7 downto 0);
    signal eg0_prefix_v  : unsigned(31 downto 0);
    signal eg0_prefix_L  : unsigned(7 downto 0);
    signal eg0_suffix_v  : unsigned(31 downto 0);
    signal eg0_suffix_L  : unsigned(7 downto 0);
    signal eg0_total_L   : unsigned(7 downto 0);

    --------------------------------------------------------------------------
    -- EG1 (k=1) - Limited version (abs_mvd_minus2)
    --------------------------------------------------------------------------
    signal eg1_prefix_v  : unsigned(31 downto 0);
    signal eg1_prefix_L  : unsigned(7 downto 0);
    signal eg1_suffix_v  : unsigned(31 downto 0);
    signal eg1_suffix_L  : unsigned(7 downto 0);
    signal eg1_total_L   : unsigned(7 downto 0);


    -- EG5 (até 3 iterações)
    signal eg5_prefix_v  : unsigned(31 downto 0);
    signal eg5_prefix_L  : unsigned(7 downto 0);
    signal eg5_suffix_v  : unsigned(31 downto 0);
    signal eg5_suffix_L  : unsigned(7 downto 0);
    signal eg5_total_L   : unsigned(7 downto 0);

    -- seleção final
    signal prefix_v      : unsigned(31 downto 0);
    signal prefix_L      : unsigned(7 downto 0);
    signal suffix_v      : unsigned(31 downto 0);
    signal suffix_L      : unsigned(7 downto 0);
    signal total_L       : unsigned(7 downto 0);
    signal sfxL_i        : integer;
begin
    --------------------------------------------------------------------------
    -- entrada como unsigned
    --------------------------------------------------------------------------
    symbol <= unsigned(se_value);

    --------------------------------------------------------------------------
    -- EG0 (k=0)
    --------------------------------------------------------------------------
    eg0_pre_ones <=
        "00000000" when (symbol < "0000000000000001") else
        "00000001" when (symbol < "0000000000000011") else
        "00000010" when (symbol < "0000000000000111") else
        "00000011" when (symbol < "0000000000001111") else
        "00000100" when (symbol < "0000000000011111") else
        "00000101" when (symbol < "0000000000111111") else
        "00000110" when (symbol < "0000000001111111") else
        "00000111" when (symbol < "0000000011111111") else
        "00001000" when (symbol < "0000000111111111") else
        "00001001" when (symbol < "0000001111111111") else
        "00001010" when (symbol < "0000011111111111") else
        "00001011" when (symbol < "0000111111111111") else
        "00001100" when (symbol < "0001111111111111") else
        "00001101" when (symbol < "0011111111111111") else
        "00001110" when (symbol < "0111111111111111") else
        "00001111";

    eg0_prefix_L <= eg0_pre_ones + 1;
    eg0_prefix_v <= ( (to_unsigned(1,32) sll to_integer(eg0_prefix_L)) - 2 );
    eg0_suffix_L <= eg0_pre_ones;
    eg0_suffix_v <= resize(symbol - ((to_unsigned(1,16) sll to_integer(eg0_pre_ones)) - 1), 32);
    eg0_total_L  <= eg0_prefix_L + eg0_suffix_L;

    --------------------------------------------------------------------------
    -- EG1 combinacional - mesma estrutura que EG0
    --------------------------------------------------------------------------
    -- Cálculo do número de "uns" (prefixo) limitado a 15 bits
    eg1_prefix_L <=
        "00000001" when (symbol < "0000000000000010") else
        "00000010" when (symbol < "0000000000000100") else
        "00000011" when (symbol < "0000000000001000") else
        "00000100" when (symbol < "0000000000010000") else
        "00000101" when (symbol < "0000000000100000") else
        "00000110" when (symbol < "0000000001000000") else
        "00000111" when (symbol < "0000000010000000") else
        "00001000" when (symbol < "0000000100000000") else
        "00001001" when (symbol < "0000001000000000") else
        "00001010" when (symbol < "0000010000000000") else
        "00001011" when (symbol < "0000100000000000") else
        "00001100" when (symbol < "0001000000000000") else
        "00001101" when (symbol < "0010000000000000") else
        "00001110" when (symbol < "0100000000000000") else
        "00001111" when (symbol < "1000000000000000") else
        "00001111"; -- Limitado a 15 (maxPreExtLen)

    -- Valor binário do prefixo (1 << L) - 2
    eg1_prefix_v <= ( (to_unsigned(1,32) sll to_integer(eg1_prefix_L)) - 2 );

    -- Sufixo limitado a 17 bits (truncSuffixLen)
    eg1_suffix_L <=
        (others => '0') when (symbol = 0) else
        (eg1_prefix_L + 1) when (eg1_prefix_L + 1 <= 17) else
        to_unsigned(17,8);

    -- Valor binário do sufixo: (symbol - (2^prefix_len - 1))
    eg1_suffix_v <= resize(symbol - ((to_unsigned(1,16) sll to_integer(eg1_prefix_L - 1)) - 1), 32);

    -- Comprimento total
    eg1_total_L <= eg1_prefix_L + eg1_suffix_L;


    --------------------------------------------------------------------------
    -- EG5 (k=5, até 3 iterações)
    --------------------------------------------------------------------------
    eg5_prefix_v <=
        to_unsigned( 0, 32) when (symbol < 32)  else  -- "0"
        to_unsigned( 2, 32) when (symbol < 96)  else  -- "10"
        to_unsigned( 6, 32) when (symbol < 224) else  -- "110"
        to_unsigned(14, 32);                          -- "1110"

    eg5_prefix_L <=
        to_unsigned(1,8) when (symbol < 32)  else
        to_unsigned(2,8) when (symbol < 96)  else
        to_unsigned(3,8) when (symbol < 224) else
        to_unsigned(4,8);

    eg5_suffix_v <=
        resize(symbol, 32)       when (symbol < 32)  else
        resize(symbol - 32, 32)  when (symbol < 96)  else
        resize(symbol - 96, 32)  when (symbol < 224) else
        resize(symbol - 224, 32);

    eg5_suffix_L <=
        to_unsigned(5,8) when (symbol < 32)  else
        to_unsigned(6,8) when (symbol < 96)  else
        to_unsigned(7,8) when (symbol < 224) else
        to_unsigned(8,8);

    eg5_total_L <= eg5_prefix_L + eg5_suffix_L;

    --------------------------------------------------------------------------
    -- seleção EG0 / EG5
    --------------------------------------------------------------------------
    prefix_v <= eg0_prefix_v when (k_value = "000") else eg5_prefix_v;
    prefix_L <= eg0_prefix_L when (k_value = "000") else eg5_prefix_L;
    suffix_v <= eg0_suffix_v when (k_value = "000") else eg5_suffix_v;
    suffix_L <= eg0_suffix_L when (k_value = "000") else eg5_suffix_L;
    total_L  <= eg0_total_L  when (k_value = "000") else eg5_total_L;
 
    sfxL_i <= to_integer(suffix_L);

    --------------------------------------------------------------------------
    -- montagem final e número total de bits
    --------------------------------------------------------------------------
    se_value_f  <= std_logic_vector( (prefix_v sll sfxL_i) or
                                     (suffix_v and ((to_unsigned(1,32) sll sfxL_i) - 1)) );
    number_bins <= std_logic_vector(total_L);

end architecture;
