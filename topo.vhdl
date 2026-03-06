library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity topo is
    port (
        ----------------------------------------------------------------------
        -- Controle
        ----------------------------------------------------------------------
        clk         : in  std_logic;   -- clock
        rst         : in  std_logic;   -- reset síncrono ou assíncrono
        se_value    : in  std_logic_vector(15 downto 0);   -- valor do símbolo a ser binarizado
        se_type     : in  std_logic_vector(8 downto 0);   -- tipo do símbolo a ser binarizado
        nPbW        : in  std_logic_vector(7 downto 0);   -- largura do código  (para custom2)
        nPbH        : in  std_logic_vector(7 downto 0);
        intra_chroma_pred_mode : in std_logic_vector(2 downto 0);

        se_value_f  : out std_logic_vector(31 downto 0);
        number_bin  : out std_logic_vector(15 downto 0);

        seletor : in std_logic;

        -- componentes do dec
        coeff   : in std_logic_vector(15 downto 0);
        escolha : in std_logic_vector(3 downto 0);
        sk      : in std_logic_vector(1 downto 0);

        deck_abs_level_out : out std_logic_vector(15 downto 0);
        reg0_neibor  : out std_logic_vector(15 downto 0);
        reg1_neibor  : out std_logic_vector(15 downto 0);
        reg2_neibor  : out std_logic_vector(15 downto 0);
        reg3_neibor  : out std_logic_vector(15 downto 0);
        reg4_neibor  : out std_logic_vector(15 downto 0);
        reg5_neibor  : out std_logic_vector(15 downto 0);
        reg6_neibor  : out std_logic_vector(15 downto 0);
        reg7_neibor  : out std_logic_vector(15 downto 0);
        reg8_neibor  : out std_logic_vector(15 downto 0);
        reg9_neibor  : out std_logic_vector(15 downto 0);
        reg10_neibor : out std_logic_vector(15 downto 0);
        reg11_neibor : out std_logic_vector(15 downto 0);
        reg12_neibor : out std_logic_vector(15 downto 0);
        reg13_neibor : out std_logic_vector(15 downto 0);
        reg14_neibor : out std_logic_vector(15 downto 0);
        reg15_neibor : out std_logic_vector(15 downto 0)
    );
end entity topo;

architecture Behavioral of topo is

    ----------------------------------------------------------------------
    -- Sinais internos
    ----------------------------------------------------------------------
    signal cMax_topo              : std_logic_vector(5 downto 0)  := (others => '0');
    signal formato_topo           : std_logic_vector(3 downto 0)  := (others => '0');
    signal se_value_a_topo        : std_logic_vector(15 downto 0) := (others => '0');
    signal se_value_b_topo        : std_logic_vector(15 downto 0) := (others => '0');
    signal se_value_c_topo        : std_logic_vector(15 downto 0) := (others => '0');
    signal se_value_d_topo        : std_logic_vector(15 downto 0) := (others => '0');
    signal se_value_f_topo        : std_logic_vector(31 downto 0) := (others => '0');
    signal number_bins_topo       : std_logic_vector(15 downto 0) := (others => '0');
    signal deck_abs_level_out_internal : std_logic_vector(15 downto 0) := (others => '0');
    signal se_value_bin_topo      : std_logic_vector(15 downto 0) := (others => '0');

    -- Saídas das binarizações
    signal se_value_f_fl, se_value_f_egk, se_value_f_tr, se_value_f_tb : std_logic_vector(31 downto 0);
    signal se_value_f_custom1, se_value_f_custom2, se_value_f_custom3  : std_logic_vector(31 downto 0);

    signal number_bins_fl, number_bins_egk, number_bins_tb : std_logic_vector(7 downto 0);
    signal number_bins_tr, number_bins_topo_mux            : std_logic_vector(15 downto 0);
    signal number_bins_custom1, number_bins_custom2, number_bins_custom3 : std_logic_vector(7 downto 0);

    ----------------------------------------------------------------------
    -- Componentes
    ----------------------------------------------------------------------

    component mux_ES is
        port (
            clk         : in std_logic;
            rst         : in std_logic;
            se_value    : in std_logic_vector(15 downto 0);
            se_value_d  : in std_logic_vector(15 downto 0);
            seletor     : in std_logic;
            se_value_bin : out std_logic_vector(15 downto 0)
        );
    end component;

    component dec is
        port (
            clock : in std_logic;
            reset : in std_logic;
            escolha : in std_logic_vector(3 downto 0);
            coeff   : in std_logic_vector(15 downto 0);
            deck_abs_level_out : out std_logic_vector(15 downto 0);
            reg0_neibor  : out std_logic_vector(15 downto 0);
            reg1_neibor  : out std_logic_vector(15 downto 0);
            reg2_neibor  : out std_logic_vector(15 downto 0);
            reg3_neibor  : out std_logic_vector(15 downto 0);
            reg4_neibor  : out std_logic_vector(15 downto 0);
            reg5_neibor  : out std_logic_vector(15 downto 0);
            reg6_neibor  : out std_logic_vector(15 downto 0);
            reg7_neibor  : out std_logic_vector(15 downto 0);
            reg8_neibor  : out std_logic_vector(15 downto 0);
            reg9_neibor  : out std_logic_vector(15 downto 0);
            reg10_neibor : out std_logic_vector(15 downto 0);
            reg11_neibor : out std_logic_vector(15 downto 0);
            reg12_neibor : out std_logic_vector(15 downto 0);
            reg13_neibor : out std_logic_vector(15 downto 0);
            reg14_neibor : out std_logic_vector(15 downto 0);
            reg15_neibor : out std_logic_vector(15 downto 0);
            sk : in std_logic_vector(1 downto 0)
        );
    end component;

    component main is
        port (
            clk  : in  std_logic;
            rst  : in  std_logic;
            se_type  : in  std_logic_vector(8 downto 0);
            formato  : out std_logic_vector(3 downto 0);
            cMax     : out std_logic_vector(5 downto 0);
            se_value_a : out std_logic_vector(15 downto 0);
            se_value_b : out std_logic_vector(15 downto 0);
            se_value_c : out std_logic_vector(15 downto 0);
            se_value_d : out std_logic_vector(15 downto 0)
        );
    end component;

    component FL is
        port (
            clk, rst : in std_logic;
            se_value : in std_logic_vector(15 downto 0);
            cMax : in std_logic_vector(5 downto 0);
            se_value_f : out std_logic_vector(31 downto 0);
            number_bins : out std_logic_vector(7 downto 0)
        );
    end component;

    component TB is
        port (
            clk, rst : in std_logic;
            symbol : in std_logic_vector(15 downto 0);
            numSymbols : in std_logic_vector(5 downto 0);
            se_value_f : out std_logic_vector(31 downto 0);
            number_bins : out std_logic_vector(7 downto 0)
        );
    end component;

    component EGK is
        port (
            clk, rst : in std_logic;
            se_value : in std_logic_vector(15 downto 0);
            k_value  : in std_logic_vector(2 downto 0);
            se_value_f : out std_logic_vector(31 downto 0);
            number_bins : out std_logic_vector(7 downto 0)
        );
    end component;

    component TR is
        port (
            clk, rst : in std_logic;
            bins, goRicePar, cutoff : in std_logic_vector(15 downto 0);
            se_value_f  : out std_logic_vector(31 downto 0);
            number_bins : out std_logic_vector(15 downto 0)
        );
    end component;

    component intra_chroma is
        port (
            clk, rst : in std_logic;
            intra_chroma_pred_mode : in std_logic_vector(2 downto 0);
            se_value_f : out std_logic_vector(31 downto 0);
            number_bins : out std_logic_vector(7 downto 0)
        );
    end component;

    component custom2 is
        port (
            clk, rst : in std_logic;
            se_value : in std_logic_vector(15 downto 0);
            nPbW, nPbH : in std_logic_vector(7 downto 0);
            se_value_f : out std_logic_vector(31 downto 0);
            number_bins : out std_logic_vector(7 downto 0)
        );
    end component;

    component cu_qp_delta_abs is
        port (
            clk, rst : in std_logic;
            se_value : in std_logic_vector(15 downto 0);
            se_value_f : out std_logic_vector(31 downto 0);
            number_bins : out std_logic_vector(7 downto 0)
        );
    end component;

    component mux is
        port (
            formato : in std_logic_vector(3 downto 0);
            se_value_f_mux_fl, se_value_f_mux_egk, se_value_f_mux_tr, se_value_f_mux_tb : in std_logic_vector(31 downto 0);
            se_value_f_mux_custom3, se_value_f_mux_custom2, se_value_f_custom1 : in std_logic_vector(31 downto 0);
            number_bins_mux_fl, number_bins_mux_egk, number_bins_mux_tb, number_bins_mux_custom3, number_bins_mux_custom2, number_bins_custom1 : in std_logic_vector(7 downto 0);
            number_bins_mux_tr : in std_logic_vector(15 downto 0);
            se_value_f : out std_logic_vector(31 downto 0);
            number_bins : out std_logic_vector(15 downto 0)
        );
    end component;

begin
    ----------------------------------------------------------------------
    -- Saídas do topo
    ----------------------------------------------------------------------
    number_bin <= number_bins_topo;
    se_value_f <= se_value_f_topo;
    deck_abs_level_out <= deck_abs_level_out_internal;  -- correção aplicada aqui ✅

    ----------------------------------------------------------------------
    -- Instanciações
    ----------------------------------------------------------------------
    mux_ES_inst : mux_ES
        port map (
            clk => clk,
            rst => rst,
            se_value => se_value,
            se_value_d => deck_abs_level_out_internal,
            seletor => seletor,
            se_value_bin => se_value_bin_topo
        );

    Dec_inst : dec
        port map (
            clock => clk,
            reset => rst,
            escolha => escolha,
            coeff => coeff,
            deck_abs_level_out => deck_abs_level_out_internal,  -- usa interno ✅
            reg0_neibor => reg0_neibor,
            reg1_neibor => reg1_neibor,
            reg2_neibor => reg2_neibor,
            reg3_neibor => reg3_neibor,
            reg4_neibor => reg4_neibor,
            reg5_neibor => reg5_neibor,
            reg6_neibor => reg6_neibor,
            reg7_neibor => reg7_neibor,
            reg8_neibor => reg8_neibor,
            reg9_neibor => reg9_neibor,
            reg10_neibor => reg10_neibor,
            reg11_neibor => reg11_neibor,
            reg12_neibor => reg12_neibor,
            reg13_neibor => reg13_neibor,
            reg14_neibor => reg14_neibor,
            reg15_neibor => reg15_neibor,
            sk => sk
        );

    Main_inst : main
        port map (
            clk => clk,
            rst => rst,
            se_type => se_type,
            formato => formato_topo,
            cMax => cMax_topo,
            se_value_a => se_value_a_topo,
            se_value_b => se_value_b_topo,
            se_value_c => se_value_c_topo,
            se_value_d => se_value_d_topo
        );

    FL_inst : FL
        port map (
            clk => clk,
            rst => rst,
            se_value => se_value_bin_topo,
            cMax => cMax_topo,
            se_value_f => se_value_f_fl,
            number_bins => number_bins_fl
        );

    TB_inst : TB
        port map (
            clk => clk,
            rst => rst,
            symbol => se_value_bin_topo,
            numSymbols => cMax_topo,
            se_value_f => se_value_f_tb,
            number_bins => number_bins_tb
        );

    EGK_inst : EGK
        port map (
            clk => clk,
            rst => rst,
            se_value => se_value_bin_topo,
            k_value => se_value_a_topo(2 downto 0),
            se_value_f => se_value_f_egk,
            number_bins => number_bins_egk
        );

    TR_inst : TR
        port map (
            clk => clk,
            rst => rst,
            bins => se_value_bin_topo,
            goRicePar => se_value_a_topo,
            cutoff => se_value_b_topo,
            se_value_f => se_value_f_tr,
            number_bins => number_bins_tr
        );

    custom1_inst : intra_chroma
        port map (
            clk => clk,
            rst => rst,
            intra_chroma_pred_mode => intra_chroma_pred_mode,
            se_value_f => se_value_f_custom1,
            number_bins => number_bins_custom1
        );

    custom2_inst : custom2
        port map (
            clk => clk,
            rst => rst,
            se_value => se_value_bin_topo,
            nPbW => nPbW,
            nPbH => nPbH,
            se_value_f => se_value_f_custom2,
            number_bins => number_bins_custom2
        );

    custom3_inst : cu_qp_delta_abs
        port map (
            clk => clk,
            rst => rst,
            se_value => se_value_bin_topo,
            se_value_f => se_value_f_custom3,
            number_bins => number_bins_custom3
        );

    mux_inst : mux
        port map (
            formato => formato_topo,
            se_value_f_mux_fl => se_value_f_fl,
            se_value_f_mux_egk => se_value_f_egk,
            se_value_f_mux_tr => se_value_f_tr,
            se_value_f_mux_tb => se_value_f_tb,
            se_value_f_mux_custom3 => se_value_f_custom3,
            se_value_f_mux_custom2 => se_value_f_custom2,
            se_value_f_custom1 => se_value_f_custom1,
            se_value_f => se_value_f_topo,
            number_bins => number_bins_topo,
            number_bins_mux_fl => number_bins_fl,
            number_bins_mux_egk => number_bins_egk,
            number_bins_mux_tr => number_bins_tr,
            number_bins_mux_tb => number_bins_tb,
            number_bins_mux_custom3 => number_bins_custom3,
            number_bins_mux_custom2 => number_bins_custom2,
            number_bins_custom1 => number_bins_custom1
        );

end Behavioral;
