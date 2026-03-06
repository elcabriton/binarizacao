library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity TR is 
    port (
        clk         : in  std_logic;
        rst         : in  std_logic;
        bins        : in  std_logic_vector(15 downto 0);
        goRicePar   : in  std_logic_vector(15 downto 0);
        cutoff      : in  std_logic_vector(15 downto 0);
  

        se_value_f  : out std_logic_vector(31 downto 0);
        number_bins : out std_logic_vector(15 downto 0)
    );
end entity TR;

architecture behav of TR is
    ----------------------------------------------------------------------
    -- Sinais internos
    ----------------------------------------------------------------------
    signal threshold        : unsigned(15 downto 0) := (others=>'0');
    signal bitMask          : unsigned(15 downto 0) := (others=>'0');
    signal length           : unsigned(15 downto 0) := (others=>'0');
    --
    signal else_codeValue   : unsigned(15 downto 0) := (others=>'0');
    signal else_temp        : unsigned(15 downto 0) := (others=>'0');
    signal else_prefixLen   : std_logic_vector(5 downto 0) := (others=>'0');
    signal else_bitMask     : unsigned(15 downto 0) := (others=>'0');
    signal else_suffixTmp   : unsigned(15 downto 0) := (others=>'0');
    signal k_safe           : integer range 0 to 15 := 0;
    signal cut_safe         : integer range 0 to 15 := 0;
    signal len_safe         : integer range 0 to 15 := 0;
    signal else_len_safe    : integer range 0 to 15 := 0;
    signal else_shift_limit : integer range 0 to 15 := 0;
begin
    ----------------------------------------------------------------------
    -- Clamps
    ----------------------------------------------------------------------
    k_safe        <= 15 when to_integer(unsigned(goRicePar)) > 15 else to_integer(unsigned(goRicePar));
    cut_safe      <= 15 when to_integer(unsigned(cutoff)) > 15 else to_integer(unsigned(cutoff));
    len_safe      <= 15 when to_integer(length) > 15 else to_integer(length);
    else_len_safe <= 15 when to_integer(unsigned(else_prefixLen)) > 15 else to_integer(unsigned(else_prefixLen));
    else_shift_limit <= 15 when (else_len_safe + cut_safe) > 15 else (else_len_safe + cut_safe);

    ----------------------------------------------------------------------
    -- threshold = cutoff << k_safe
    ----------------------------------------------------------------------
    threshold <= shift_left(unsigned(cutoff), k_safe);

    ----------------------------------------------------------------------
    -- Caminho IF (bins < threshold)
    ----------------------------------------------------------------------
    bitMask <= (shift_left(to_unsigned(1,16), k_safe) - 1)
               when (unsigned(bins) < threshold)
               else (others=>'0');

    length <= (shift_right(unsigned(bins), k_safe) + 1)
              when (unsigned(bins) < threshold)
              else (others=>'0');

    ----------------------------------------------------------------------
    -- Caminho ELSE (bins >= threshold)
    ----------------------------------------------------------------------
    else_codeValue <=
        (shift_right(unsigned(bins), k_safe) - resize(unsigned(cutoff),16))
        when (shift_right(unsigned(bins), k_safe) >= resize(unsigned(cutoff),16))
        else (others => '0');

    -- ✅ Correção: prefixLength = posição do MSB de (codeValue + 1)
    else_temp <= (else_codeValue + 1)
                 when (unsigned(bins) >= threshold)
                 else (others=>'0');

    -- Detecta o MSB
    else_prefixLen <=
        "001111" when else_temp(15)='1' else
        "001110" when else_temp(14)='1' else
        "001101" when else_temp(13)='1' else
        "001100" when else_temp(12)='1' else
        "001011" when else_temp(11)='1' else
        "001010" when else_temp(10)='1' else
        "001001" when else_temp(9)='1'  else
        "001000" when else_temp(8)='1'  else
        "000111" when else_temp(7)='1'  else
        "000110" when else_temp(6)='1'  else
        "000101" when else_temp(5)='1'  else
        "000100" when else_temp(4)='1'  else
        "000011" when else_temp(3)='1'  else
        "000010" when else_temp(2)='1'  else
        "000001" when else_temp(1)='1'  else
        "000000";

    else_bitMask <= (shift_left(to_unsigned(1,16), k_safe) - 1)
                    when (unsigned(bins) >= threshold)
                    else (others=>'0');

    else_suffixTmp <=
        ( shift_left(
              (else_codeValue - (shift_left(to_unsigned(1,16), else_len_safe) - 1)),
              k_safe)
          or (unsigned(bins) and else_bitMask) )
        when (unsigned(bins) >= threshold)
        else (others=>'0');

    ----------------------------------------------------------------------
    -- Saídas padronizadas
    ----------------------------------------------------------------------
    -- Valor (32 bits)
    se_value_f <=
        std_logic_vector(
            ( shift_left(
                  resize( (shift_left(to_unsigned(1,16), len_safe) - 2), 32),
                  k_safe)
              or resize( (unsigned(bins) and bitMask), 32) )
        ) when (unsigned(bins) < threshold)
        else
        std_logic_vector(
            ( shift_left(
                  resize( (shift_left(to_unsigned(1,16), else_shift_limit) - 1), 32),
                  (else_len_safe + k_safe + 1) )
              or resize( else_suffixTmp, 32) )
        );

    ----------------------------------------------------------------------
    -- Tamanho total (prefix + suffix)
    ----------------------------------------------------------------------
    number_bins <=
        std_logic_vector(
            resize(
                resize(length,16) + resize(unsigned(goRicePar),16), 16)
        ) when (unsigned(bins) < threshold)
        else
        std_logic_vector(
            resize(
                ( resize(unsigned(else_prefixLen),16) + resize(unsigned(cutoff),16) )
              + ( resize(unsigned(else_prefixLen),16) + resize(unsigned(goRicePar),16) + 1 ),
              16)
        );
end architecture behav;
