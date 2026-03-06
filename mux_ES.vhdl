library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity mux_ES is    
    Port ( 
         clk : in std_logic;
         rst : in std_logic;
         se_value : in std_logic_vector(15 downto 0);
         se_value_d : in std_logic_vector(15 downto 0);
         seletor : in std_logic;        

         se_value_bin : out std_logic_vector(15 downto 0)
    );

end mux_ES;

architecture Behavioral of mux_ES is

    begin
    se_value_bin <= se_value when seletor = '0' else
                     se_value_d;

end Behavioral;

