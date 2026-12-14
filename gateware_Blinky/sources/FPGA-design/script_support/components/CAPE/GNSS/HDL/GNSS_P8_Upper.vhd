--------------------------------------------------------------------------------
-- Company: <Name>
--
-- File: GPIOP8_Core_U_Custom.vhd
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

entity GNSS_P8_Upper is
port (
	PCLK        : IN  std_logic; 
	PRNCLKx4    : IN  std_logic;
	PRESETN     : IN  std_logic; 

	GPIO_IN     : IN  std_logic_vector(15 downto 0); 
	GPIO_OUT    : OUT std_logic_vector(15 downto 0);
	GPIO_OE     : OUT std_logic_vector(15 downto 0);
	GPIO_INT    : OUT std_logic_vector(15 downto 0);

	-- Interface APB
	PSEL        : in  std_logic;
	PENABLE     : in  std_logic;
	PWRITE      : in  std_logic;

	PADDR       : in  std_logic_vector(7 downto 0);
	PWDATA      : in  std_logic_vector(31 downto 0);

	PRDATA      : out std_logic_vector(31 downto 0);
	PREADY      : out std_logic;
	PSLVERR     : out std_logic
);
end GNSS_P8_Upper;
architecture architecture_GNSS_P8_Upper of GNSS_P8_Upper is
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
  
    -- interrupt test
    signal counter_init_reg     :   std_logic_vector(31 downto 0);
    signal counter_value        :   std_logic_vector(31 downto 0);
    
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

begin
    GPIO_OUT(15 downto 5) 	<= (others => '0');
    GPIO_OE(15 downto 5) 	<= (others => '0');
    GPIO_INT(15 downto 8) 	<= (others => '0');
    GPIO_INT(7) 	        <= counter_value(counter_value'high);
    GPIO_INT(6 downto 0) 	<= (others => '0');
    
    GPIO_OUT(4 downto 0) 	<= VALID_OUT & I_OUT & Q_OUT;
    GPIO_OE(4 downto 0) 	<= (others => enable_sig);
    
    MAX_INPUT_CLK 		<= GPIO_IN(11); 
    MAX_INPUT_I			<= GPIO_IN(13 downto 12);
    MAX_INPUT_Q			<= GPIO_IN(15 downto 14);
    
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
    
    U_COUNTER_INT: contador 
    generic map (data_width => 32);
    port map(	
        clk => PCLK,
        init => counter_init_reg(0),
        count => counter_value
    );
    end component;
    
    --------------------------------------------------
    -- Controle APB
    --------------------------------------------------
    write_en <= PSEL and PENABLE and PWRITE;
    PREADY  <= '1';
    PSLVERR <= '0';
    
    --------------------------------------------------
    -- Registradores
    --------------------------------------------------
    process(PCLK, PRESETN)
    begin
        if PRESETN = '0' then
            reg_enable  	<= (others => '0');
            reg_doppler 	<= (others => '0');
            reg_sat_id  	<= (others => '0');
            TRACKING_EN_REG  	<= (others => '0');
            TRACK_DOPPLER_REG 	<= (others => '0');
            TRACK_SAT_ID_REG  	<= (others => '0');
            counter_init_reg    <= (others => '0');
        elsif rising_edge(PCLK) then
            if write_en = '1' then
                case PADDR is
                    when x"00" =>
                        reg_enable          <= PWDATA;
                    when x"04" =>
                        reg_doppler         <= PWDATA;
                    when x"08" =>
                        reg_sat_id          <= PWDATA;
                    when x"30" =>
                        TRACKING_EN_REG     <= PWDATA;
                    when x"34" =>
                        TRACK_DOPPLER_REG   <= PWDATA;
                    when x"38" =>
                        TRACK_SAT_ID_REG    <= PWDATA;  
                    when x"60" =>
                        counter_init_reg    <= PWDATA;                  
                    when others =>
                        null;
                end case;
            end if;
        end if;
    end process;
    
    --------------------------------------------------
    -- Leitura APB
    --------------------------------------------------
    
    with PADDR select
        PRDATA <=
        reg_enable          when x"00",
        reg_doppler         when x"04",
        reg_sat_id          when x"08",
        reg_debug           when x"0C",
        ACQ_OUT_READY_REG   when x"10",
        ACQ_ABS_OUT_REG     when x"14",
        ACQ_Doppler_REG     when x"18",
        ACQ_SAT_ID_REG      when x"1C",
        CODE_DELAY_REG      when x"20",
        TRACKING_EN_REG     when x"30",
        TRACK_DOPPLER_REG   when x"34",
        TRACK_SAT_ID_REG    when x"38",
        E_I_corr_reg        when x"3C",
        E_Q_corr_reg        when x"40",
        P_I_corr_reg        when x"44",
        P_Q_corr_reg        when x"48",
        L_I_corr_reg        when x"4C",
        L_Q_corr_reg        when x"50",
        counter_init_reg    when x"60",
        counter_value       when x"64",
        x"B11A2026"         when x"FC",
        (others => '0')                     when others;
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
    
end architecture_GNSS_P8_Upper;


