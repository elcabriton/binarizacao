library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
--cu_qp_delta_abs
entity cu_qp_delta_abs is
    port (
        se_value    : in  std_logic_vector(15 downto 0);
        se_value_f  : out std_logic_vector(31 downto 0);
        number_bins : out std_logic_vector(7 downto 0);
        clk         : in  std_logic; -- não usado (combinacional)
        rst         : in  std_logic  -- não usado (combinacional)
    );
end entity;

architecture behavior of cu_qp_delta_abs is
    -- Entrada como unsigned
    signal se_u : unsigned(15 downto 0);

    -- Saídas internas
    signal code_final : unsigned(31 downto 0);
    signal bins_final : unsigned(7 downto 0);

    -- TR para 0..5
    signal tr_code_0_5 : unsigned(31 downto 0);
    signal tr_bins_0_5 : unsigned(7 downto 0);

    -- Sinais para se >= 6
    signal x_u         : unsigned(15 downto 0); -- x = se - 5
    signal n_plus1     : unsigned(15 downto 0); -- x + 1
    signal M_floor     : unsigned(7 downto 0);  -- floor(log2(n_plus1))
    signal suf_len     : unsigned(7 downto 0);  -- L = 2*M
    signal suf_val     : unsigned(31 downto 0); -- (x+1) alinhado em LSB (com L bits)
    signal pre_fixed   : unsigned(31 downto 0); -- prefixo 111110 deslocado por L
    signal code_ge6    : unsigned(31 downto 0);
begin
    ----------------------------------------------------------------------
    -- Conversão da entrada
    ----------------------------------------------------------------------
    se_u <= unsigned(se_value);

    ----------------------------------------------------------------------
    -- Tabela TR (cMax=5, RiceParam=0) para 0..5
    ----------------------------------------------------------------------
    tr_code_0_5 <=
        to_unsigned(0,32)  when se_u = to_unsigned(0,16) else   -- "0"
        to_unsigned(2,32)  when se_u = to_unsigned(1,16) else   -- "10"
        to_unsigned(6,32)  when se_u = to_unsigned(2,16) else   -- "110"
        to_unsigned(14,32) when se_u = to_unsigned(3,16) else   -- "1110"
        to_unsigned(30,32) when se_u = to_unsigned(4,16) else   -- "11110"
        to_unsigned(31,32);                                     -- "11111" (se_u=5)

    tr_bins_0_5 <=
        to_unsigned(1,8) when se_u = to_unsigned(0,16) else
        to_unsigned(2,8) when se_u = to_unsigned(1,16) else
        to_unsigned(3,8) when se_u = to_unsigned(2,16) else
        to_unsigned(4,8) when se_u = to_unsigned(3,16) else
        to_unsigned(5,8); -- se_u = 4 ou 5 (ambos têm 5 bits)

    ----------------------------------------------------------------------
    -- Para se >= 6: EG0(k=0) "completo" com 1 zero inicial removido
    -- x = se - 5 ; n_plus1 = x + 1
    ----------------------------------------------------------------------
    x_u     <= se_u - to_unsigned(5,16);
    n_plus1 <= x_u + to_unsigned(1,16);

    -- M = floor(log2(n_plus1))
    M_floor <=
        to_unsigned(0,8) when (n_plus1 <= to_unsigned(1,16)) else
        to_unsigned(1,8) when (n_plus1 <= to_unsigned(3,16)) else
        to_unsigned(2,8) when (n_plus1 <= to_unsigned(7,16)) else
        to_unsigned(3,8) when (n_plus1 <= to_unsigned(15,16)) else
        to_unsigned(4,8) when (n_plus1 <= to_unsigned(31,16)) else
        to_unsigned(5,8) when (n_plus1 <= to_unsigned(63,16)) else
        to_unsigned(6,8) when (n_plus1 <= to_unsigned(127,16)) else
        to_unsigned(7,8); -- amplia se precisar

    -- Comprimento do sufixo: L = 2*M  (remoção de 1 zero do EG0 completo)
    suf_len <= M_floor sll 1;

    -- Valor do sufixo: (x+1) em L bits (LSB). O 'resize' já mantém zeros à esquerda.
    suf_val <= resize(n_plus1, 32);

    -- Prefixo fixo = "111110" (6 bits) deslocado por L
    -- "111110" = 62 decimal
    pre_fixed <= to_unsigned(62,32) sll to_integer(suf_len);

    -- Concatenação prefixo ++ sufixo
    code_ge6 <= pre_fixed or suf_val;

    ----------------------------------------------------------------------
    -- Seleção final (combinacional, sem process/with)
    ----------------------------------------------------------------------
    code_final <= code_ge6 when se_u >= to_unsigned(6,16) else tr_code_0_5;
    bins_final <= (to_unsigned(6,8) + suf_len) when se_u >= to_unsigned(6,16) else tr_bins_0_5;

    se_value_f  <= std_logic_vector(code_final);
    number_bins <= std_logic_vector(bins_final);
end architecture;
