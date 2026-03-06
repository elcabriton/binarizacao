library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use ieee.std_logic_unsigned.all;
use ieee.std_logic_arith.all;
use std.textio.ALL;           
use ieee.std_logic_textio.all;



entity topo_tb is
end entity;

architecture behavior of topo_tb is
    ----------------------------------------------------------------------
    -- DUT (Device Under Test)
    ----------------------------------------------------------------------
    component topo is
        port (
            clk         : in  std_logic;   -- clock
            rst         : in  std_logic;   -- reset síncrono ou assíncrono
            se_value    : in  std_logic_vector(15 downto 0);   -- valor do símbolo a ser binarizado
            se_type    : in  std_logic_vector(8 downto 0);   -- tipo do símbolo a ser binarizado
            nPbH     : in  std_logic_vector(7 downto 0);   -- largura do código  (para custom2)
            nPbW    : in  std_logic_vector(7 downto 0);
            intra_chroma_pred_mode : in std_logic_vector(2 downto 0);
            se_value_f  : out std_logic_vector(31 downto 0);
            number_bin : out std_logic_vector(15 downto 0);


            seletor : in STD_LOGIC;

            --componentes do dec
            escolha: in STD_LOGIC_VECTOR(3 downto 0);
            coeff: in std_logic_vector(15 downto 0);
            sk : in STD_LOGIC_VECTOR(1 downto 0);
            deck_abs_level_out : out  STD_LOGIC_VECTOR(15 downto 0);
            reg0_neibor : out STD_LOGIC_VECTOR(15 downto 0);
            reg1_neibor : out STD_LOGIC_VECTOR(15 downto 0);
            reg2_neibor : out STD_LOGIC_VECTOR(15 downto 0);
            reg3_neibor : out STD_LOGIC_VECTOR(15 downto 0);
            reg4_neibor : out STD_LOGIC_VECTOR(15 downto 0);
            reg5_neibor : out STD_LOGIC_VECTOR(15 downto 0);
            reg6_neibor : out STD_LOGIC_VECTOR(15 downto 0);
            reg7_neibor : out STD_LOGIC_VECTOR(15 downto 0);
            reg8_neibor : out STD_LOGIC_VECTOR(15 downto 0);
            reg9_neibor : out STD_LOGIC_VECTOR(15 downto 0);
            reg10_neibor : out STD_LOGIC_VECTOR(15 downto 0);
            reg11_neibor : out STD_LOGIC_VECTOR(15 downto 0);
            reg12_neibor : out STD_LOGIC_VECTOR(15 downto 0);
            reg13_neibor : out STD_LOGIC_VECTOR(15 downto 0);
            reg14_neibor : out STD_LOGIC_VECTOR(15 downto 0);
            reg15_neibor : out STD_LOGIC_VECTOR(15 downto 0)

        );
    end component;

    ----------------------------------------------------------------------
    -- Sinais internos
    ----------------------------------------------------------------------
    signal clk_sg         : std_logic ;
    signal rst_sg         : std_logic ;
    signal se_value_sg   : std_logic_vector(15 downto 0) := (others => '0');
    signal se_type_sg   : std_logic_vector(8 downto 0) := (others => '0');
    signal se_value_f_sg  : std_logic_vector(31 downto 0):=(others => '0');
    signal number_bin_sg  : std_logic_vector(15 downto 0):=(others => '0');
    signal nPbH_sg : std_logic_vector(7 downto 0):=(others => '0');
    signal nPbW_sg : std_logic_vector(7 downto 0):=(others => '0');
    signal intra_chroma_pred_mode_sg : std_logic_vector(2 downto 0):=(others => '0');


    signal seletor : std_logic := '0';
    signal escolha_sg : STD_LOGIC_VECTOR(3 downto 0):="0000";
    signal coeff_sg : std_logic_vector(15 downto 0):=(others => '0');
    signal sk_sg : STD_LOGIC_VECTOR(1 downto 0):="00";
    signal deck_abs_level_out_sg :  STD_LOGIC_VECTOR(15 downto 0);
    signal reg0_neibor_sg : STD_LOGIC_VECTOR(15 downto 0);
    signal reg1_neibor_sg : STD_LOGIC_VECTOR(15 downto 0);
    signal reg2_neibor_sg : STD_LOGIC_VECTOR(15 downto 0);
    signal reg3_neibor_sg : STD_LOGIC_VECTOR(15 downto 0);
    signal reg4_neibor_sg : STD_LOGIC_VECTOR(15 downto 0);
    signal reg5_neibor_sg : STD_LOGIC_VECTOR(15 downto 0);
    signal reg6_neibor_sg : STD_LOGIC_VECTOR(15 downto 0);
    signal reg7_neibor_sg : STD_LOGIC_VECTOR(15 downto 0);
    signal reg8_neibor_sg : STD_LOGIC_VECTOR(15 downto 0);
    signal reg9_neibor_sg : STD_LOGIC_VECTOR(15 downto 0);
    signal reg10_neibor_sg : STD_LOGIC_VECTOR(15 downto 0);
    signal reg11_neibor_sg : STD_LOGIC_VECTOR(15 downto 0);
    signal reg12_neibor_sg : STD_LOGIC_VECTOR(15 downto 0);
    signal reg13_neibor_sg : STD_LOGIC_VECTOR(15 downto 0);
    signal reg14_neibor_sg : STD_LOGIC_VECTOR(15 downto 0);
    signal reg15_neibor_sg : STD_LOGIC_VECTOR(15 downto 0);


     signal count : integer range 0 to 15 := 0;


    function str_to_stdvec(inp: string) return std_logic_vector is
        variable temp: std_logic_vector(inp'range);
    begin
        for i in inp'range loop
            if (inp(i) = '1') then
                temp(i) := '1';
            elsif (inp(i) = '0') then
                temp(i) := '0';
            end if;
        end loop;
        return temp;
    end function str_to_stdvec;


begin
    ----------------------------------------------------------------------
    -- Instância do DUT
    ----------------------------------------------------------------------



    DUT : topo
        port map (
            clk         => clk_sg,
            rst         => rst_sg,
            se_value    => se_value_sg,
            se_type     => se_type_sg,
            se_value_f  => se_value_f_sg,
            number_bin  => number_bin_sg,
            nPbW       => nPbW_sg,
            nPbH      => nPbH_sg,
            intra_chroma_pred_mode => intra_chroma_pred_mode_sg,
            escolha => escolha_sg,
            coeff => coeff_sg,
            sk => sk_sg,
            seletor => seletor,
            deck_abs_level_out => deck_abs_level_out_sg,
            reg0_neibor => reg0_neibor_sg,
            reg1_neibor => reg1_neibor_sg,
            reg2_neibor => reg2_neibor_sg,
            reg3_neibor => reg3_neibor_sg,
            reg4_neibor => reg4_neibor_sg,
            reg5_neibor => reg5_neibor_sg,
            reg6_neibor => reg6_neibor_sg,
            reg7_neibor => reg7_neibor_sg,
            reg8_neibor => reg8_neibor_sg,
            reg9_neibor => reg9_neibor_sg,
            reg10_neibor => reg10_neibor_sg,
            reg11_neibor => reg11_neibor_sg,
            reg12_neibor => reg12_neibor_sg,
            reg13_neibor => reg13_neibor_sg,
            reg14_neibor => reg14_neibor_sg,
            reg15_neibor => reg15_neibor_sg
        
        );

   clk_process :process
    begin
         clk_sg <= '0';
         wait for 5 ns;
         clk_sg <= '1';
         wait for 5 ns;  
    end process;             

    ----------------------------------------------------------------------
    -- Estímulos
    ----------------------------------------------------------------------
    






   process
    begin
        rst_sg <= '1';
        wait for 10 ns;
        rst_sg <= '0';

        -- Aplica estímulos após reset
        wait for 5 ns;
        --dec test
        se_type_sg   <= "001101100"; -- tipo elemento sintatico dec
        seletor <='1';
        escolha_sg <= "0001"; --escolha 1
        wait for 10 ns;
        escolha_sg <= "0010"; --escolha 2
        wait for 10 ns;
        escolha_sg <= "0011"; --escolha 3
        wait for 10 ns;
        escolha_sg <= "0100"; --escolha 4
        wait for 10 ns;
        escolha_sg <= "0101"; --escolha 5
        wait for 10 ns;
        escolha_sg <= "0110"; --escolha 6
        wait for 10 ns;
        escolha_sg <= "0111"; --escolha 7
        wait for 10 ns;
        escolha_sg <= "1000"; --escolha 8
        wait for 10 ns;
        escolha_sg <= "1001"; --escolha 9
        wait for 10 ns;
        escolha_sg <= "1010"; --escolha 10
        wait for 10 ns;
        escolha_sg <= "1011"; --escolha 11
        wait for 10 ns;
        escolha_sg <= "1100"; --escolha 12
        wait for 10 ns;
        escolha_sg <= "1101"; --escolha 13
        wait for 10 ns;
        escolha_sg <= "1110"; --escolha 14
        wait for 10 ns;
        escolha_sg <= "1111"; --escolha 15

---AQUI VOLTA A CONTA O SE_TYPE
        wait for 10 ns;
        seletor <='0';
        se_value_sg    <= "0000000000000001"; -- 1
        se_type_sg     <= "000000001"; -- 1--FL
        wait for 10 ns;
        se_value_sg     <= "0000000000101101"; -- 45
        se_type_sg     <= "001010011"; -- 83
        wait for 10 ns;
        se_value_sg     <= "0000000000000000"; -- 0
        se_type_sg     <= "000000110"; -- tipo elemento sintatico 6
        wait for 10 ns;--TB 
        se_value_sg     <= "0000000000001000"; -- 8
        se_type_sg     <= "000000111"; -- tipo elemento sintatico 7
        wait for 10 ns;
        se_value_sg     <= "0000000000010111"; -- 15
        se_type_sg     <= "000000111"; -- tipo elemento sintatico 8
        --EGK
        wait for 10 ns;
        se_value_sg     <= "0000000000001000"; -- 8
        se_type_sg     <= "001000011"; -- EG0

        wait for 10 ns;
        se_value_sg     <= "0000000000010000"; -- 16
        se_type_sg     <= "001000011"; -- EG0
        wait for 10 ns;
        se_value_sg     <= "0000000000000100"; -- 4
        se_type_sg     <= "001000010"; -- EG0
        wait for 10 ns;
        se_value_sg     <= "0000000000000100"; -- 4
        se_type_sg     <= "001001010"; -- EG5
        wait for 10 ns;
        se_value_sg     <= "0000000000001000"; -- 8
        se_type_sg     <= "001001010"; -- EG5
        wait for 10 ns;
        se_value_sg     <= "0000000000010000"; -- 16
        se_type_sg     <= "001001010"; -- EG5
        wait for 10 ns;
        se_value_sg     <= "0000000011001000"; -- 200
        se_type_sg     <= "001001010"; -- EG5
        --TR   TR TR TR TR 
        wait for 10 ns;
        se_value_sg     <= "0000000000000000"; -- 0
        se_type_sg     <= "000101000"; -- TR
        wait for 10 ns;
        se_value_sg     <= "0000000000000010"; -- 2
        se_type_sg     <= "000101101"; -- TR

        wait for 10 ns;
        se_value_sg     <= "0000000000000111"; -- 7
        se_type_sg     <= "000101101"; -- TR

        wait for 10 ns;
        se_value_sg     <= "0000000001110000"; -- 112

        se_type_sg     <= "001101100"; -- TR
        wait for 10 ns;
        se_value_sg     <= "0000000000001010"; -- 10
        se_type_sg     <= "000101101"; -- TR

        wait for 10 ns;--CUSTOM 1
        intra_chroma_pred_mode_sg   <= "001"; -- 12
        se_type_sg     <= "000101110"; -- CUSTOM1
        wait for 10 ns;
        nPbH_sg <= "00001000"; -- 8
        nPbW_sg <= "00000100"; -- 4
        se_value_sg     <= "0000000000000001"; -- 1
        se_type_sg     <= "000110000"; -- CUSTOM2

        wait for 10 ns;--CUSTOM 3
        se_type_sg     <= "001011110"; -- CUSTOM3
        se_value_sg     <= "0000000000000001"; -- 1
        wait for 10 ns;
        se_value_sg     <= "0000000000000010"; -- 2
        se_type_sg     <= "001011110"; -- CUSTOM3
        wait for 10 ns;
        se_value_sg     <= "0000000000000011"; -- 3
        se_type_sg     <= "001011110"; -- CUSTOM3
        wait for 10 ns;
        se_value_sg     <= "0000000000000100"; -- 4
        se_type_sg     <= "001011110"; -- CUSTOM3
        wait for 10 ns;
        se_value_sg     <= "0000000000000101"; -- 5
        se_type_sg     <= "001011110"; -- CUSTOM3
        wait for 10 ns;
        se_value_sg     <= "0000000000000110"; -- 6
        se_type_sg     <= "001011110"; -- CUSTOM3
        wait for 10 ns;
        se_value_sg     <= "0000000000000111"; -- 7
        se_type_sg     <= "001011110"; -- CUSTOM3
        wait for 10 ns;
        se_value_sg     <= "0000000000001000"; -- 8
        se_type_sg     <= "001011110"; -- CUSTOM3
        wait for 10 ns;
        se_value_sg     <= "0000000000001001"; -- 9
        se_type_sg     <= "001011110"; -- CUSTOM3
        wait for 10 ns;
        se_value_sg     <= "0000000000001010"; -- 10
        se_type_sg     <= "001011110"; -- CUSTOM3
        wait for 10 ns;
        se_value_sg     <= "0000000000001011"; -- 11
        se_type_sg     <= "001011110"; -- CUSTOM3
        wait for 10 ns;
        se_value_sg     <= "0000000000001100"; -- 12
        se_type_sg     <= "001011110"; -- CUSTOM3
        wait for 10 ns;
        se_value_sg     <= "0000000000001101"; -- 13
        se_type_sg     <= "001011110"; -- CUSTOM3
        wait for 10 ns;
        se_value_sg     <= "0000000000010000"; -- 16
        se_type_sg     <= "001011110"; -- CUSTOM3
        wait for 10 ns;
        se_value_sg     <= "0000000000010001"; -- 17
        se_type_sg     <= "001011110"; -- CUSTOM3
        wait for 10 ns;
        se_value_sg     <= "0000000000100000"; -- 32
        se_type_sg     <= "001011110"; -- CUSTOM3
        wait for 10 ns;
        se_value_sg     <= "0000000000100001"; -- 33
        se_type_sg     <= "001011110"; -- CUSTOM3
        wait for 10 ns;
        se_value_sg     <= "0000000000100011"; -- 35
        se_type_sg     <= "001011110"; -- CUSTOM3
        


        wait;

    end process;
    file_read : process                                                            
          file file_org : text;                                                      
          variable original_line : line;                                             
          variable org_str : string(16 downto 1);                                    
      begin                                                                          
          file_open(file_org, "C:\Users\mchhe\OneDrive\Imagens\Documentos\binarizacoes funcionais\topo\entrada.txt", READ_MODE);
          wait for 10 ns;                                                             
                                                                                     
          while not endfile(file_org) loop                                           
              readline(file_org, original_line);                                     
              read(original_line, org_str);                                          
              coeff_sg <= str_to_stdvec(org_str);                                     
  			wait for 10 ns;                                                                  
          end loop;                                                                  
      end process;    


end architecture behavior;
