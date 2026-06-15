-- ============================================================
-- Project : UART Protocol Design
-- File    : uart_top.vhd
-- Author  : Satyam Dubey
-- Desc    : Top-level — TX + RX with LED status indicators.
--           Jumper JA1->JA2 for loopback self-test on board.
-- ============================================================
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity uart_top is
    Port (
        clk          : in  STD_LOGIC;
        reset        : in  STD_LOGIC;
        tx_start     : in  STD_LOGIC;
        sw_data      : in  STD_LOGIC_VECTOR(7 downto 0);
        uart_tx_pin  : out STD_LOGIC;
        uart_rx_pin  : in  STD_LOGIC;
        led_tx_busy  : out STD_LOGIC;
        led_tx_done  : out STD_LOGIC;
        led_rx_done  : out STD_LOGIC;
        led_par_err  : out STD_LOGIC;
        led_frm_err  : out STD_LOGIC;
        rx_data_leds : out STD_LOGIC_VECTOR(7 downto 0)
    );
end uart_top;

architecture Behavioral of uart_top is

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

    signal tx_wire : STD_LOGIC;
begin
    TX0: uart_tx generic map(50_000_000,9600,1,0)
        port map(clk,reset,tx_start,sw_data,tx_wire,led_tx_busy,led_tx_done);

    uart_tx_pin <= tx_wire;

    RX0: uart_rx generic map(50_000_000,9600,1,0)
        port map(clk,reset,uart_rx_pin,rx_data_leds,led_rx_done,led_par_err,led_frm_err);
end Behavioral;
