--------------------------------------------------------------------------------
-- Company: <Name>
--
-- File: TB_P8_UPPER.vhd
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


library ieee;
use ieee.std_logic_1164.all;

entity TB_P8_UPPER is
end TB_P8_UPPER;

architecture behavioral of TB_P8_UPPER is

    constant SYSCLK_PERIOD : time := 20 ns; -- 50MHZ
    constant PRNCLK_PERIOD : time := 244.3792766 ns; -- 4.092MHZ


    signal SYSCLK : std_logic := '0';
    signal NSYSRESET : std_logic := '0';
    
    signal PCLK : std_logic;
    signal PRNCLKx4 : std_logic := '0';
    signal PRESETN  : std_logic;

	-- signal, component etc. declarations
	-- APB interface signals
	signal write_en     :   std_logic;

	signal reg_enable   : std_logic_vector(31 downto 0);
	signal reg_doppler  : std_logic_vector(31 downto 0);
	signal reg_sat_id   : std_logic_vector(31 downto 0);
	signal reg_debug    : std_logic_vector(31 downto 0);


	signal enable_sig   : std_logic; 
	signal doppler_sig  : std_logic_vector(5 downto 0);
	signal sat_id_sig   : std_logic_vector(4 downto 0);
	signal debug_sig    : std_logic_vector(31 downto 0);

	-- MAX2771 signals
	signal I_OUT        : std_logic_vector(1 downto 0);
	signal Q_OUT        : std_logic_vector(1 downto 0);
	signal VALID_OUT    : std_logic;

	-- Acquisition signals and registers
	signal CA_CLK           :   std_logic;
	signal MAX_INPUT_CLK    :   std_logic;
	signal MAX_INPUT_I      :   std_logic_vector(1 downto 0);
	signal MAX_INPUT_Q      :   std_logic_vector(1 downto 0);
	signal OUT_DATA_READY   :   std_logic;
	signal ABS_OUT_DATA     :   std_logic_vector(31 downto 0);
	signal F_Doppler_DATA   :   std_logic_vector(5 downto 0);
	signal SAT_ID_DATA_O    :   std_logic_vector(4 downto 0);
	signal CODE_DELAY_DATA  :   std_logic_vector(15 downto 0);
	signal ACQ_OUT_READY_REG:   std_logic_vector(31 downto 0);
	signal ACQ_ABS_OUT_REG  :   std_logic_vector(31 downto 0);
	signal ACQ_Doppler_REG  :   std_logic_vector(31 downto 0);
	signal ACQ_SAT_ID_REG   :   std_logic_vector(31 downto 0);
	signal CODE_DELAY_REG   :   std_logic_vector(31 downto 0);

	-- tracking signals and registers
	signal TRACKING_EN_REG      :  std_logic_vector(31 downto 0);
	signal TRACK_DOPPLER_REG    :  std_logic_vector(31 downto 0);
	signal TRACK_SAT_ID_REG     :  std_logic_vector(31 downto 0);
	signal E_I_corr_reg         :  std_logic_vector(31 downto 0);
	signal E_Q_corr_reg         :  std_logic_vector(31 downto 0);
	signal P_I_corr_reg         :  std_logic_vector(31 downto 0);
	signal P_Q_corr_reg         :  std_logic_vector(31 downto 0);
	signal L_I_corr_reg         :  std_logic_vector(31 downto 0);
	signal L_Q_corr_reg         :  std_logic_vector(31 downto 0);    
    
	component MAX2771_DDS_signal is
	port (
		--<port_name> : <direction> <type>;
		CLK             : in std_logic;
		OSC_CLK_x4      : in std_logic;
		NRST            : in std_logic;
		PLL_LOCK        : in std_logic;

		enable          : in std_logic;

		Doppler_step    : in std_logic_vector(5 downto 0);    
		SAT_int         : in std_logic_vector(4 downto 0);

		-- Debug
		Debug_port		: out std_logic_vector(31 downto 0);

		I_OUT           : out std_logic_vector(1 downto 0);
		Q_OUT           : out std_logic_vector(1 downto 0);

		VALID_OUT       : out std_logic
	);
	end component;
    
	component Acquisition_V3
	port (
		CLK             : IN  std_logic; 
		CA_CLK          : IN  std_logic;
		NRST            : IN  std_logic;
		MAX_INPUT_I     : IN  std_logic_vector(1 downto 0); 
		MAX_INPUT_Q     : IN  std_logic_vector(1 downto 0); 
		MAX_INPUT_CLK   : IN  std_logic;   
		OUT_DATA_READY  : OUT std_logic;
		ABS_OUT_DATA    : OUT std_logic_vector(31 downto 0);
		F_Doppler_DATA  : OUT std_logic_vector(5 downto 0);
		SAT_ID_DATA_O   : OUT std_logic_vector(4 downto 0);
		CODE_DELAY_DATA : OUT std_logic_vector(15 downto 0)
	);
	end component;
    
	component Tracking_Core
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

begin

    process
        variable vhdl_initial : BOOLEAN := TRUE;

    begin
        if ( vhdl_initial ) then
            -- Assert Reset
            NSYSRESET <= '0';
            wait for ( SYSCLK_PERIOD * 10 );
            
            NSYSRESET <= '1';
            wait;
        end if;
    end process;

    -- Clock Driver
    SYSCLK <= not SYSCLK after (SYSCLK_PERIOD / 2.0 );
    PCLK   <= SYSCLK;
    PRNCLKx4 <= not PRNCLKx4 after (PRNCLK_PERIOD/2.0);
    
    MAX_INPUT_CLK 		<= VALID_OUT; 
    MAX_INPUT_I			<= I_OUT;
    MAX_INPUT_Q			<= Q_OUT;
    
    --------------------------------------------------
    --- MAX2771 signal emulator
    --------------------------------------------------
    U_MAX2771: MAX2771_DDS_signal
    port map(
        CLK             => PCLK,
        OSC_CLK_x4      => PRNCLKx4,
        NRST            => PRESETN,
        PLL_LOCK        => '1',
        enable          => enable_sig,
        Doppler_step    => doppler_sig,
        SAT_int         => sat_id_sig,
        Debug_port	=> debug_sig,
        I_OUT           => I_OUT,
        Q_OUT           => Q_OUT,
        VALID_OUT       => VALID_OUT
    );
    
    --------------------------------------------------
    --- Acquisition Core
    --------------------------------------------------
    U_Acquisition_DSP: Acquisition_V3
        port map(
            CLK             => PCLK,
            CA_CLK          => CA_CLK,
            NRST            => PRESETN,
            MAX_INPUT_I     => MAX_INPUT_I,
            MAX_INPUT_Q     => MAX_INPUT_Q,
            MAX_INPUT_CLK   => MAX_INPUT_CLK,
            OUT_DATA_READY  => OUT_DATA_READY,
            ABS_OUT_DATA    => ABS_OUT_DATA,
            F_Doppler_DATA  => F_Doppler_DATA,
            SAT_ID_DATA_O   => SAT_ID_DATA_O,
            CODE_DELAY_DATA => CODE_DELAY_DATA 
        );
        
    U_PRN_CLK: 
        Freq_divider
            generic map (DIV => 4)
            port map (
                clk_in  => PRNCLKx4,
                rstn    => PRESETN,
                clk_out => CA_CLK
            );    
            
    --------------------------------------------------
    --- Trancking Core
    --------------------------------------------------
    U_Tracking: Tracking_Core
    port map
    (
        PCLK            => PCLK,
        PRESETN         => PRESETN,
        CA_CLKx4        => PRNCLKx4,
        MAX_INPUT_I     => MAX_INPUT_I,
        MAX_INPUT_Q     => MAX_INPUT_Q,
        MAX_INPUT_CLK   => MAX_INPUT_CLK, 
        ENABLE_APB      => TRACKING_EN_REG,
        F_Doppler_APB   => TRACK_DOPPLER_REG,
        SAT_ID_APB      => TRACK_SAT_ID_REG,
        E_I_corr_APB    => E_I_corr_reg,
        E_Q_corr_APB    => E_Q_corr_reg,
        P_I_corr_APB    => P_I_corr_reg,
        P_Q_corr_APB    => P_Q_corr_reg,
        L_I_corr_APB    => L_I_corr_reg,
        L_Q_corr_APB    => L_Q_corr_reg
    );
    
    ---------------------------------------------------
    --- OUTPUTS
    ---------------------------------------------------
    enable_sig  <= reg_enable(0);
    doppler_sig <= reg_doppler(doppler_sig'high downto doppler_sig'low);
    sat_id_sig  <= reg_sat_id(sat_id_sig'high downto sat_id_sig'low);
    reg_debug   <= debug_sig;
    
    ACQ_OUT_READY_REG(0)            <=  OUT_DATA_READY;
    ACQ_OUT_READY_REG(31 downto 1)  <= (others => '0');
    ACQ_ABS_OUT_REG <=  ABS_OUT_DATA;
    ACQ_Doppler_REG(F_Doppler_DATA'high downto F_Doppler_DATA'low)      <=  F_Doppler_DATA;
    ACQ_Doppler_REG(ACQ_Doppler_REG'high downto F_Doppler_DATA'high+1)  <=  (others => '0');
    ACQ_SAT_ID_REG(SAT_ID_DATA_O'high downto SAT_ID_DATA_O'low)         <=  SAT_ID_DATA_O;
    ACQ_SAT_ID_REG(ACQ_SAT_ID_REG'high downto SAT_ID_DATA_O'high+1)     <=  (others => '0');
    CODE_DELAY_REG(CODE_DELAY_DATA'high downto CODE_DELAY_DATA'low)     <=  CODE_DELAY_DATA;
    CODE_DELAY_REG(CODE_DELAY_REG'high downto CODE_DELAY_DATA'high+1)   <=  (others => '0');

end behavioral;

