--------------------------------------------------------------------------------
-- Company: <Name>
--
-- File: tb_tracking.vhd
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

entity tb_tracking is
end tb_tracking;

architecture behavioral of tb_tracking is

    constant SYSCLK_PERIOD : time := 20 ns; -- 50MHZ
    constant PRNCLK_PERIOD : time := 244.3792766 ns; -- 4.092MHZ

    signal SYSCLK : std_logic := '0';
    signal NSYSRESET : std_logic := '0';
    signal TB_PRN_CLK : std_logic := '0';
    
    signal TB_F_DOPPLER : std_logic_vector(31 downto 0);
    signal TB_SAT_ID    : std_logic_vector(31 downto 0);
    
    signal TB_I_OUT    : std_logic_vector(1 downto 0);
    signal TB_Q_OUT    : std_logic_vector(1 downto 0);
    signal TB_VAL_OUT  : std_logic;
    
    signal TB_EI_CORR  : std_logic_vector(31 downto 0);
    signal TB_EQ_CORR  : std_logic_vector(31 downto 0);
    signal TB_PI_CORR  : std_logic_vector(31 downto 0);
    signal TB_PQ_CORR  : std_logic_vector(31 downto 0);
    signal TB_LI_CORR  : std_logic_vector(31 downto 0);
    signal TB_LQ_CORR  : std_logic_vector(31 downto 0);    

    component MAX2771_DDS_signal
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

begin

    process
        variable vhdl_initial : BOOLEAN := TRUE;

    begin
        if ( vhdl_initial ) then
            -- Assert Reset
            NSYSRESET <= '0';
            wait for ( SYSCLK_PERIOD * 1000 );
            
            NSYSRESET <= '1';
            wait;
        end if;
    end process;

    -- Clock Driver
    SYSCLK <= not SYSCLK after (SYSCLK_PERIOD / 2.0 );
    TB_PRN_CLK <= not TB_PRN_CLK after (PRNCLK_PERIOD / 2.0 );

    -- Instantiate Unit Under Test:  GNSS_ACQ_094187ED0F470C9EB234E
    U_MAX2771 : MAX2771_DDS_signal
        port map( 
        OSC_CLK_x4      => TB_PRN_CLK,
        CLK             => SYSCLK,
        NRST            => NSYSRESET,
        PLL_LOCK        => '1',
        enable          => '1',
        Doppler_step    => TB_F_DOPPLER(5 downto 0),
        SAT_int         => TB_SAT_ID(4 downto 0),
        Debug_port		=> open,
        I_OUT           => TB_I_OUT,
        Q_OUT           => TB_Q_OUT,
        VALID_OUT       => TB_VAL_OUT

        );
        
    U_Tracking : Tracking_Core
    port map( 
        PCLK            => SYSCLK,
        PRESETN         => NSYSRESET,
        CA_CLKx4        => TB_PRN_CLK,  
        MAX_INPUT_I     => TB_I_OUT,
        MAX_INPUT_Q     => TB_Q_OUT,
        MAX_INPUT_CLK   => TB_VAL_OUT,
            
        ENABLE_APB      => "00000000000000000000000000000001",
        F_Doppler_APB   => TB_F_DOPPLER,
        SAT_ID_APB      => TB_SAT_ID,
        
        E_I_corr_APB    => TB_EI_CORR,
        E_Q_corr_APB    => TB_EQ_CORR,
        P_I_corr_APB    => TB_PI_CORR,
        P_Q_corr_APB    => TB_PQ_CORR,
        L_I_corr_APB    => TB_LI_CORR,
        L_Q_corr_APB    => TB_LQ_CORR
    );
    
    TB_F_DOPPLER    <= "00000000000000000000000000000000";
    TB_SAT_ID       <= "00000000000000000000000000000001";

end behavioral;

