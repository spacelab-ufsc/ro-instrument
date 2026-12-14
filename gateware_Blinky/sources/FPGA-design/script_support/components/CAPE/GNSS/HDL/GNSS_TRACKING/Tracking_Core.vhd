--------------------------------------------------------------------------------
-- Company: <Name>
--
-- File: Tracking_Core.vhd
-- File history:
--      <Revision number>: <Date>: <Comments>
--      <Revision number>: <Date>: <Comments>
--      <Revision number>: <Date>: <Comments>
--
-- Description: 
--
-- <Description here>
--
-- Targeted device: <Family::PolarFireSoC> <Die::MPFS025T> <Package::FCVG484>
-- Author: <Name>
--
--------------------------------------------------------------------------------

library IEEE;

use IEEE.std_logic_1164.all;

entity Tracking_Core is
port (
	PCLK            : IN  std_logic; 
	PRESETN         : IN  std_logic;
	CA_CLKx4        : IN  std_logic;  
	MAX_INPUT_I     : IN  std_logic_vector(1 downto 0); -- MAX INPUT IN PHASE SIGNAL
    MAX_INPUT_Q     : IN  std_logic_vector(1 downto 0); -- MAX INPUT QUADRATURE SIGNAL
    MAX_INPUT_CLK   : IN  std_logic; -- MAX INPUT CLOCK 
        
    ENABLE_APB      : IN  std_logic_vector(31 downto 0);
    F_Doppler_APB   : IN  std_logic_vector(31 downto 0);
    SAT_ID_APB      : IN  std_logic_vector(31 downto 0);
    
    E_I_corr_APB    : OUT std_logic_vector(31 downto 0);
    E_Q_corr_APB    : OUT std_logic_vector(31 downto 0);
    P_I_corr_APB    : OUT std_logic_vector(31 downto 0);
    P_Q_corr_APB    : OUT std_logic_vector(31 downto 0);
    L_I_corr_APB    : OUT std_logic_vector(31 downto 0);
    L_Q_corr_APB    : OUT std_logic_vector(31 downto 0)

);
end Tracking_Core;
architecture architecture_Tracking_Core of Tracking_Core is
    -- Constant declarations
    constant DDS_Width      : integer := 5; -- Datawidth of the DDS
    constant COUNTER_WIDTH  : natural := 16;
   
   -- Early, Prompt and Late signals;
	signal sig_PRN_E        : std_logic; 
	signal sig_PRN_P        : std_logic; 
	signal sig_PRN_L        : std_logic;
	
    -- PRN CLKs
    signal sig_CA_CLKx2     : std_logic;
	signal sig_CA_CLK       : std_logic;  
    signal CA_RST           : std_logic;
    signal reset_sync       : std_logic_vector(1 downto 0);

	
    -- Doppler corrected signals
    signal I_sig            : std_logic_vector(7 downto 0); 
    signal Q_sig            : std_logic_vector(7 downto 0); 
    signal Valid_sig        : std_logic;
    
    -- accumulator signals
    signal sig_corr_dump    : std_logic;
    
    -- DDS configuration
    signal DDS_Frequency    : std_logic_vector(DDS_Width-1 downto 0);
    signal doppler_dir      : std_logic;
    
    -- L1 generator signals
    signal prn_enable       : std_logic;
    signal SAT_ID           : std_logic_vector(4 downto 0);
    
    -- OUTPUT SIGNALS
    signal E_I_CORR        : std_logic_vector(31 downto 0);
    signal E_Q_CORR        : std_logic_vector(31 downto 0);
    signal P_I_CORR        : std_logic_vector(31 downto 0);
    signal P_Q_CORR        : std_logic_vector(31 downto 0);
    signal L_I_CORR        : std_logic_vector(31 downto 0);
    signal L_Q_CORR        : std_logic_vector(31 downto 0);

    -- Control signals
    signal counter_init     : std_logic;
    signal sig_count_value  : std_logic_vector(COUNTER_WIDTH-1 downto 0);
    signal sig_count_comp   : std_logic_vector(COUNTER_WIDTH-1 downto 0);
    
    component GNSS_Input_Chain
    generic (
        -- COREDDS_C0 in the current Libero project has eight-bit outputs.
        DDS_WIDTH       : positive  := 5;
        FREQ_OFFSET_W   : positive  := 5;
        OUT_Width       : natural   := 8
    );
    port (
        -- Clock and reset. Reset is synchronous and active high for registers.
        clk     : in std_logic;
        DDS_clk : in std_logic;
        DDS_rst : in std_logic;
        rst     : in std_logic;

        -- Raw two-bit I/Q samples from MAX2771.
        -- Encoding expected by Multiplier_simplified:
        --   bit 1 = sign, bit 0 = enable/high-amplitude indication.
        MAX_INPUT_I : in std_logic_vector(1 downto 0);
        MAX_INPUT_Q : in std_logic_vector(1 downto 0);
        sample_valid : in std_logic;

        -- Runtime frequency correction of the Libero DDS.
        DDS_FREQUENCY_OFFSET    : in std_logic_vector(FREQ_OFFSET_W-1 downto 0);
        DDS_FREQUENCY_PN : in std_logic;

        -- Registered complex baseband sample for the following block.
        -- Each simplified product has DDS_WIDTH+1 bits. 
        OUTPUT_I    : out std_logic_vector(OUT_Width-1 downto 0);
        OUTPUT_Q    : out std_logic_vector(OUT_Width-1 downto 0);
        OUTPUT_VALID : out std_logic
    );
    end component;
    
    component EPL_IQ_Correlator
    generic (
        input_width : integer := 10;
        acc_width   : integer := 32
    );
    port (
        clk   : in  std_logic;
        rst   : in  std_logic;
        en    : in  std_logic;
        dump  : in  std_logic; -- dump: end-of-coherent-integration strobe

        I_in  : in  std_logic_vector(input_width-1 downto 0);
        Q_in  : in  std_logic_vector(input_width-1 downto 0);

        prn_early  : in  std_logic;
        prn_prompt : in  std_logic;
        prn_late   : in  std_logic;

        I_E : out std_logic_vector(acc_width-1 downto 0);
        Q_E : out std_logic_vector(acc_width-1 downto 0);
        I_P : out std_logic_vector(acc_width-1 downto 0);
        Q_P : out std_logic_vector(acc_width-1 downto 0);
        I_L : out std_logic_vector(acc_width-1 downto 0);
        Q_L : out std_logic_vector(acc_width-1 downto 0)
    );
    end component;
    
    component L1_CA_generator is
	Port (
			clk : in std_logic;
			rst	: in std_logic;		
			PRN : out std_logic;			
			ENABLE : in std_logic;
			valid_out : out std_logic;
			epoch : out std_logic;
			epoch_advce : out std_logic;
			SAT : std_logic_vector(4 downto 0) -- 32 GPS
		);
    end component;
    
    component reg_gen
    generic(
        reg_width : integer := 16
    );
    port (
        clk : in  std_logic;
        rst : in  std_logic;
        en  : in  std_logic;
        D   : in  std_logic_vector(reg_width-1 downto 0);
        Q   : out std_logic_vector(reg_width-1 downto 0)
    );
    end component;
    
    component Flip_Flop_D is
    port(	
        D:	    in std_logic;
        rst:	in std_logic;
        clk:	in std_logic;
        Q:	    out std_logic
    );
    end component;
    
    component Freq_divider 
    generic (
        DIV : positive :=  1
    );
    port (
        --<port_name> : <direction> <type>;
        clk_in      : IN  std_logic; 
        rstn        : IN  std_logic; 
        clk_out     : out std_logic
        --<other_ports>;
    );
    end component;
    
    component contador is
    generic(
        data_width : integer := 6
    );
    port(	
        clk: 	in std_logic;
        init:	in std_logic;
        count:	out std_logic_vector(data_width-1 downto 0)
    );
    end component;
    
    component UAL
    generic(
        data_width : integer := 64
    );
    port(	
        A:	in std_logic_vector(data_width-1 downto 0);
        B:	in std_logic_vector(data_width-1 downto 0);
        Cin:	in std_logic;

        S:	out std_logic_vector(data_width-1 downto 0);
        Cout:	out std_logic
    );
    end component;
    
begin

    -- GNSS INPUT SIGNAL
    -- Doppler correction
    GNSS_IN : GNSS_Input_Chain
    generic map (
        DDS_WIDTH       => DDS_WIDTH,
        FREQ_OFFSET_W   => DDS_WIDTH,
        OUT_Width       => 8
    )
    port map(
        clk                     => PCLK,
        DDS_clk                 => PCLK,
        DDS_rst                 => not CA_RST,
        rst                     => not CA_RST,
        MAX_INPUT_I             => MAX_INPUT_I,
        MAX_INPUT_Q             => MAX_INPUT_Q,
        sample_valid            => MAX_INPUT_CLK,
        DDS_FREQUENCY_OFFSET    => DDS_Frequency,
        DDS_FREQUENCY_PN        => doppler_dir,
        OUTPUT_I                => I_sig,
        OUTPUT_Q                => Q_sig,
        OUTPUT_VALID            => Valid_sig
    );
    
    DDS_Frequency <= F_Doppler_APB(DDS_WIDTH-1 downto 0);
    doppler_dir   <= F_Doppler_APB(DDS_WIDTH);

    EPL_OUT: EPL_IQ_Correlator
    generic map (input_width => 8, acc_width => 32)
    port map(
        clk   => PCLK,
        rst   => not CA_RST,
        en    => Valid_sig,
        dump  => sig_corr_dump, -- dump: end-of-coherent-integration strobe

        I_in  => I_sig,
        Q_in  => Q_sig,

        prn_early  => sig_PRN_E,
        prn_prompt => sig_PRN_P,
        prn_late   => sig_PRN_L,

        I_E => E_I_CORR,
        Q_E => E_Q_CORR,
        I_P => P_I_CORR,
        Q_P => P_Q_CORR,
        I_L => L_I_CORR,
        Q_L => L_Q_CORR
    );
    
    U_E_I_corr_reg: reg_gen generic map (reg_width => 32)
        port map(
            clk => PCLK,
            rst => not PRESETN,
            en  => sig_corr_dump,
            D   => E_I_CORR,
            Q   => E_I_corr_APB
        );
        
    U_E_Q_corr_reg: reg_gen generic map (reg_width => 32)
        port map(
            clk => PCLK,
            rst => not PRESETN,
            en  => sig_corr_dump,
            D   => E_Q_CORR,
            Q   => E_Q_corr_APB
        );
        
    U_P_I_corr_reg: reg_gen generic map (reg_width => 32)
        port map(
            clk => PCLK,
            rst => not PRESETN,
            en  => sig_corr_dump,
            D   => P_I_CORR,
            Q   => P_I_corr_APB
        );
        
    U_P_Q_corr_reg: reg_gen generic map (reg_width => 32)
        port map(
            clk => PCLK,
            rst => not PRESETN,
            en  => sig_corr_dump,
            D   => P_Q_CORR,
            Q   => P_Q_corr_APB
        );
        
    U_L_I_corr_reg: reg_gen generic map (reg_width => 32)
        port map(
            clk => PCLK,
            rst => not PRESETN,
            en  => sig_corr_dump,
            D   => L_I_CORR,
            Q   => L_I_corr_APB
        );
        
    U_L_Q_corr_reg: reg_gen generic map (reg_width => 32)
        port map(
            clk => PCLK,
            rst => not PRESETN,
            en  => sig_corr_dump,
            D   => L_Q_CORR,
            Q   => L_Q_corr_APB
        );
    
    U1_CODE_GEN: L1_CA_generator 
	Port map(
			clk => sig_CA_CLK, 
			rst	=> CA_RST,
			PRN => sig_PRN_E,
			ENABLE => prn_enable,
			valid_out => open,
			epoch => open,
			epoch_advce => open,
			SAT => SAT_ID
		);
        
    prn_enable  <= ENABLE_APB(0);
    SAT_ID      <= SAT_ID_APB(4 downto 0);
    
    U_PRNRST1: Flip_Flop_D port map (clk => sig_CA_CLK, rst => PRESETN, D => prn_enable, Q => reset_sync(0));
    U_PRNRST2: Flip_Flop_D port map (clk => sig_CA_CLK, rst => PRESETN, D => reset_sync(0), Q => reset_sync(1));
    CA_RST <= not(and(reset_sync));

    U2_Freq_divider_C0: Freq_divider
        generic map (DIV => 2)
        port map(clk_in => CA_CLKx4, rstn => PRESETN, clk_out => sig_CA_CLKx2);
        
    U3_Freq_divider_C1: Freq_divider
        generic map (DIV => 4)
        port map(clk_in => CA_CLKx4, rstn => PRESETN, clk_out => sig_CA_CLK);    
    
    U4_PPRN: Flip_Flop_D port map (Q => sig_PRN_P, rst => PRESETN, D => sig_PRN_E, clk => sig_CA_CLKx2);
    U5_LPRN: Flip_Flop_D port map (Q => sig_PRN_L, rst => PRESETN, D => sig_PRN_P, clk => sig_CA_CLKx2);
    
    -- Resets every ms
    U6_Counter: contador generic map (data_width => COUNTER_WIDTH)
        port map(clk => MAX_INPUT_CLK, init => not counter_init, count => sig_count_value);
        
    U7_Comparator: UAL 
        generic map (data_width => 16)
        port map (
            A       =>  sig_count_value,
            B       =>  not sig_count_comp,
            Cin     =>  '1',
            S       =>  open,
            Cout    =>  sig_corr_dump
        );
        
    sig_count_comp <= "1100001101010000";
    U8_Counter_Reset: Flip_Flop_D port map (Q => counter_init, rst => PRESETN, D => not sig_corr_dump, clk => PCLK);

end architecture_Tracking_Core;
