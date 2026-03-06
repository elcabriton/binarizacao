library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity intra_chroma is
    port (
        clk         : in  std_logic;
        rst         : in  std_logic;
       intra_chroma_pred_mode    : in  std_logic_vector(2 downto 0);
        se_value_f  : out std_logic_vector(31 downto 0);
        number_bins : out std_logic_vector(7 downto 0)
    );
end entity intra_chroma;

architecture behavior of intra_chroma is
begin

    se_value_f <= (others => '0') when rst = '1' else
                  "00000000000000000000000000000000" when intra_chroma_pred_mode = "100" else  -- 4 → "0"
                  "00000000000000000000000000000111" when intra_chroma_pred_mode = "011" else  -- 0 → "100"
                  "00000000000000000000000000000110" when intra_chroma_pred_mode = "010" else  -- 1 → "101"
                  "00000000000000000000000000000101" when intra_chroma_pred_mode = "001" else  -- 2 → "110"
                  "00000000000000000000000000000100" when intra_chroma_pred_mode = "000" else  -- 3 → "111"
                  (others => '0');                                                           -- default

    ----------------------------------------------------------------------
    -- number_bins → quantidade de bins válidos (em binário literal)
    ----------------------------------------------------------------------
        number_bins <= (others => '0') when rst = '1' else
                   "00000001" when se_value_f = "00000000000000000000000000000000" else  -- código "0" → 1 bit
                   "00000011" when (se_value_f = "00000000000000000000000000000100" or   -- códigos "100–111" → 3 bits
                                   se_value_f = "00000000000000000000000000000101" or
                                   se_value_f = "00000000000000000000000000000110" or
                                   se_value_f = "00000000000000000000000000000111") else
                   (others => '0');  -- default
end architecture behavior;
