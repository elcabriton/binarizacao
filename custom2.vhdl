library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity custom2 is
    port (
        clk         : in  std_logic;
        rst         : in  std_logic;
        se_value    : in  std_logic_vector(15 downto 0);  -- inter_pred_idc
        nPbW        : in  std_logic_vector(7 downto 0);   -- largura
        nPbH        : in  std_logic_vector(7 downto 0);   -- altura
        se_value_f  : out std_logic_vector(31 downto 0);  -- binarização
        number_bins : out std_logic_vector(7 downto 0)    -- número de bins
    );
end entity custom2;

architecture behavior of custom2 is
    signal soma_pb    : unsigned(7 downto 0);
    signal se_value_u : unsigned(15 downto 0);
begin

    ----------------------------------------------------------------------
    -- Conversões
    ----------------------------------------------------------------------
    soma_pb    <= unsigned(nPbW) + unsigned(nPbH);
    se_value_u <= unsigned(se_value);

    ----------------------------------------------------------------------
    -- Lógica combinacional (Tabela 9-47)
    ----------------------------------------------------------------------
    -- se_value_f = binstring (expandido a 32 bits)
    se_value_f <=
        -- Caso 1: (nPbW + nPbH) ≠ 12
        "00000000000000000000000000000000" when (soma_pb > 12 and se_value_u = 0) else  -- "00"
        "00000000000000000000000000000001" when (soma_pb > 12 and se_value_u = 1) else  -- "01"
        "00000000000000000000000000000001" when (soma_pb > 12 and se_value_u = 2) else  -- "1"
        -- Caso 2: (nPbW + nPbH) = 12
        "00000000000000000000000000000000" when (soma_pb = 12 and se_value_u = 0) else   -- "0"
        "00000000000000000000000000000001" when (soma_pb = 12 and se_value_u = 1) else   -- "1"
        (others => '0');                                                                -- default

    -- number_bins = quantidade de bits usados
    number_bins <=
        "00000010" when (soma_pb /= 12 and (se_value_u = 0 or se_value_u = 1)) else  -- 2 bits
        "00000001" when (soma_pb /= 12 and se_value_u = 2) else                      -- 1 bit
        "00000001" when (soma_pb = 12  and (se_value_u = 0 or se_value_u = 1)) else  -- 1 bit
        "00000000";                                                                  -- default

end architecture;


