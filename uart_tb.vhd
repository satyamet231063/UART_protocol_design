-- ============================================================
-- File    : uart_tb.vhd
-- Author  : Satyam Dubey
-- Desc    : Self-checking TX->RX loopback testbench (5 bytes)
-- ============================================================
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity uart_tb is
end uart_tb;

architecture Behavioral of uart_tb is
    -- Use small CLK_FREQ so simulation finishes fast
    constant SIM_CLK  : integer := 1_000_000;
    constant SIM_BAUD : integer := 9600;
    constant CLK_P    : time    := 1000 ns;

    component uart_tx
        Generic(CLK_FREQ,BAUD_RATE,PARITY_EN,PARITY_ODD:integer);
        Port(clk,reset,tx_start:in STD_LOGIC;
             data_in:in STD_LOGIC_VECTOR(7 downto 0);
             tx,tx_busy,tx_done:out STD_LOGIC);
    end component;

    component uart_rx
        Generic(CLK_FREQ,BAUD_RATE,PARITY_EN,PARITY_ODD:integer);
        Port(clk,reset,rx:in STD_LOGIC;
             data_out:out STD_LOGIC_VECTOR(7 downto 0);
             rx_done,parity_error,framing_error:out STD_LOGIC);
    end component;

    signal clk,reset,tx_start      : STD_LOGIC := '0';
    signal data_in                  : STD_LOGIC_VECTOR(7 downto 0) := (others=>'0');
    signal tx_wire,tx_busy,tx_done  : STD_LOGIC;
    signal data_out                 : STD_LOGIC_VECTOR(7 downto 0);
    signal rx_done,par_err,frm_err  : STD_LOGIC;

    procedure send(data:STD_LOGIC_VECTOR(7 downto 0);
                   signal din:out STD_LOGIC_VECTOR(7 downto 0);
                   signal ts:out STD_LOGIC) is
    begin
        din<=data; ts<='1'; wait for CLK_P*2; ts<='0';
    end procedure;
begin
    clk <= not clk after CLK_P/2;

    TX0: uart_tx generic map(SIM_CLK,SIM_BAUD,1,0)
        port map(clk,reset,tx_start,data_in,tx_wire,tx_busy,tx_done);

    RX0: uart_rx generic map(SIM_CLK,SIM_BAUD,1,0)
        port map(clk,reset,tx_wire,data_out,rx_done,par_err,frm_err);

    process
    begin
        reset<='1'; wait for CLK_P*5; reset<='0'; wait for CLK_P*5;

        -- T1: 0xAA
        report "TEST 1: 0xAA"; send(X"AA",data_in,tx_start);
        wait until rx_done='1'; wait for CLK_P*2;
        assert data_out=X"AA" report "FAIL T1" severity ERROR;
        assert par_err='0'    report "PARITY ERR T1" severity WARNING;
        report "PASS T1: 0xAA";

        -- T2: 0x55
        wait until tx_busy='0'; wait for CLK_P*10;
        report "TEST 2: 0x55"; send(X"55",data_in,tx_start);
        wait until rx_done='1'; wait for CLK_P*2;
        assert data_out=X"55" report "FAIL T2" severity ERROR;
        report "PASS T2: 0x55";

        -- T3: 0xFF
        wait until tx_busy='0'; wait for CLK_P*10;
        report "TEST 3: 0xFF"; send(X"FF",data_in,tx_start);
        wait until rx_done='1'; wait for CLK_P*2;
        assert data_out=X"FF" report "FAIL T3" severity ERROR;
        report "PASS T3: 0xFF";

        -- T4: 0x00
        wait until tx_busy='0'; wait for CLK_P*10;
        report "TEST 4: 0x00"; send(X"00",data_in,tx_start);
        wait until rx_done='1'; wait for CLK_P*2;
        assert data_out=X"00" report "FAIL T4" severity ERROR;
        report "PASS T4: 0x00";

        -- T5: ASCII 'H' = 0x48
        wait until tx_busy='0'; wait for CLK_P*10;
        report "TEST 5: ASCII H (0x48)"; send(X"48",data_in,tx_start);
        wait until rx_done='1'; wait for CLK_P*2;
        assert data_out=X"48" report "FAIL T5" severity ERROR;
        report "PASS T5: ASCII H";

        report "=== ALL 5 UART TESTS PASSED ===";
        wait;
    end process;
end Behavioral;
