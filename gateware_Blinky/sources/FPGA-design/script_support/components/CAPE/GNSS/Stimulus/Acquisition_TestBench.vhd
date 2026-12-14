----------------------------------------------------------------------
-- Created by Microsemi SmartDesign Tue Sep 30 17:05:28 2025
-- Testbench Template
-- This is a basic testbench that instantiates your design with basic 
-- clock and reset pins connected.  If your design has special
-- clock/reset or testbench driver requirements then you should 
-- copy this file and modify it. 
----------------------------------------------------------------------

--------------------------------------------------------------------------------
-- Company: <Name>
--
-- File: Acquisition_TestBench.vhd
-- File history:
--      <Revision number>: <Date>: <Comments>
--      <Revision number>: <Date>: <Comments>
--      <Revision number>: <Date>: <Comments>
--
-- Description: 
--
-- <Description here>
--
-- Targeted device: <Family::PolarFireSoC> <Die::MPFS025T> <Package::FCSG325>
-- Author: <Name>
--
--------------------------------------------------------------------------------


library ieee;
use ieee.std_logic_1164.all;

entity Acquisition_TestBench is
end Acquisition_TestBench;

architecture behavioral of Acquisition_TestBench is

    constant SYSCLK_PERIOD      : time := 20 ns; -- 10MHZ
    constant PRNCLK_PERIOD : time := 244.3792766 ns; -- 4.092MHZ
    signal PRN_CLK              : std_logic := '0';
    signal SYSCLK               : std_logic := '0';
    signal NSYSRESET            : std_logic := '0';
    signal SYSRESET             : std_logic := '1';
    
    signal TB_F_DOPPLER         : std_logic_vector(31 downto 0);
    signal TB_SAT_ID            : std_logic_vector(31 downto 0);
    signal TB_F_DOPPLER_APB     : std_logic_vector(31 downto 0);
    signal TB_SAT_ID_APB        : std_logic_vector(31 downto 0);
    signal PRN_VALID    : std_logic;
    signal TB_I_OUT             : std_logic_vector(1 downto 0);
    signal TB_Q_OUT             : std_logic_vector(1 downto 0);
    signal TB_DATAO_READY       : std_logic;
    signal TB_ABS_OUT           : std_logic_vector(31 downto 0);
    signal TB_CODE_DELAY        : std_logic_vector(15 downto 0);
    signal pulso                : STD_LOGIC := '0';
    
    component Acquisition_V3
        -- ports
        port( 
            CLK             : IN  std_logic; -- example
            CA_CLK          : IN  std_logic;
            NRST            : IN  std_logic;
            MAX_INPUT_I     : IN  std_logic_vector(1 downto 0); -- MAX INPUT IN PHASE SIGNAL
            MAX_INPUT_Q     : IN  std_logic_vector(1 downto 0); -- MAX INPUT QUADRATURE SIGNAL
            MAX_INPUT_CLK   : IN  std_logic; -- MAX INPUT CLOCK            
            OUT_DATA_READY  : OUT std_logic;
            ABS_OUT_DATA    : OUT std_logic_vector(31 downto 0);
            F_Doppler_DATA  : OUT std_logic_vector(5 downto 0);
            SAT_ID_DATA_O   : OUT std_logic_vector(4 downto 0);
            CODE_DELAY_DATA : OUT std_logic_vector(15 downto 0)
        );
    end component;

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
    
    
begin

    SYSRESET <= '1','0' after 4 us;		-- gera o sinal de resetprocess
    NSYSRESET <= '0', '1' after 4 us;

    -- Clock Driver
    SYSCLK <= not SYSCLK after (SYSCLK_PERIOD / 2.0 );
    PRN_CLK <= not PRN_CLK after (PRNCLK_PERIOD / 2.0 );

    
    -- Entrada do sinal
     U_MAX2771 : MAX2771_DDS_signal
        port map( 
        OSC_CLK_x4      => PRN_CLK,
        CLK             => SYSCLK,
        NRST            => NSYSRESET,
        PLL_LOCK        => '1',
        enable          => '1',
        Doppler_step    => TB_F_DOPPLER(5 downto 0),
        SAT_int         => TB_SAT_ID(4 downto 0),
        Debug_port		=> open,
        I_OUT           => TB_I_OUT,
        Q_OUT           => TB_Q_OUT,
        VALID_OUT       => PRN_VALID

        );
    
    -- Instantiate Unit Under Test:  Acquisition
    Acquisition_0 : Acquisition_V3
        -- port map
        port map( 
            -- Inputs
            CLK             =>  SYSCLK,
            CA_CLK          => PRN_CLK,
            NRST            => not SYSRESET,
            MAX_INPUT_I     => TB_I_OUT,
            MAX_INPUT_Q     => TB_Q_OUT,
            MAX_INPUT_CLK   => PRN_VALID,
            OUT_DATA_READY  => TB_DATAO_READY,
            ABS_OUT_DATA    => TB_ABS_OUT,
            F_Doppler_DATA  => TB_F_DOPPLER_APB(5 downto 0),
            SAT_ID_DATA_O   => TB_SAT_ID_APB(4 downto 0),
            CODE_DELAY_DATA => TB_CODE_DELAY
        );
        
        pulso <= not pulso after (200 ns);
        
        process (pulso, PRN_VALID) is
            variable previous_pulse : std_logic := '0';
        begin
            if pulso'event then
                if pulso = '1' and previous_pulse = '0' then
                    PRN_VALID <= '1';
                    previous_pulse := '1';
                elsif pulso = '1' and previous_pulse = '1' then
                    PRN_VALID <= '0';
                else
                    PRN_VALID <= '0';
                    previous_pulse := '0';
                end if;
            end if;
        end process;

        TB_F_DOPPLER        <= "00000000000000000000000000000001";
        TB_SAT_ID           <= "00000000000000000000000000000000";
        TB_F_DOPPLER_APB(31 downto 6)    <= (others => '0');
        TB_SAT_ID_APB(31 downto 5)    <= (others => '0');
        
end behavioral;

