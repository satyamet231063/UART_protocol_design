-- ============================================================
-- Project : UART Protocol Design
-- File    : uart_rx.vhd
-- Author  : Satyam Dubey | Nexys A7 | 50 MHz
-- Desc    : Full UART Receiver with mid-bit sampling,
--           double-flop sync, parity & framing error detection
-- ============================================================
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity uart_rx is
    Generic (
        CLK_FREQ   : integer := 50_000_000;
        BAUD_RATE  : integer := 9600;
        PARITY_EN  : integer := 1;
        PARITY_ODD : integer := 0
    );
    Port (
        clk           : in  STD_LOGIC;
        reset         : in  STD_LOGIC;
        rx            : in  STD_LOGIC;
        data_out      : out STD_LOGIC_VECTOR(7 downto 0);
        rx_done       : out STD_LOGIC;
        parity_error  : out STD_LOGIC;
        framing_error : out STD_LOGIC
    );
end uart_rx;

architecture Behavioral of uart_rx is
    constant BAUD_DIV  : integer := CLK_FREQ / BAUD_RATE;
    constant HALF_DIV  : integer := BAUD_DIV / 2;

    type rx_state_t is (IDLE, START_BIT, DATA_BITS, PARITY_BIT, STOP_BIT);
    signal state : rx_state_t := IDLE;

    signal baud_cnt  : integer range 0 to BAUD_DIV-1 := 0;
    signal baud_tick : STD_LOGIC := '0';
    signal half_tick : STD_LOGIC := '0';
    signal bit_idx   : integer range 0 to 7 := 0;
    signal shift_reg : STD_LOGIC_VECTOR(7 downto 0) := (others=>'0');
    signal rx_meta   : STD_LOGIC := '1';
    signal rx_sync   : STD_LOGIC := '1';
    signal par_calc  : STD_LOGIC := '0';
    signal rx_done_r : STD_LOGIC := '0';
begin
    rx_done <= rx_done_r;

    -- Double-flop synchronizer
    sync_ff: process(clk)
    begin
        if rising_edge(clk) then
            rx_meta<=rx; rx_sync<=rx_meta;
        end if;
    end process;

    -- Baud generator with half-tick
    baud_gen: process(clk)
    begin
        if rising_edge(clk) then
            if reset='1' then baud_cnt<=0; baud_tick<='0'; half_tick<='0';
            else
                baud_tick<='0'; half_tick<='0';
                if baud_cnt=BAUD_DIV-1 then baud_cnt<=0; baud_tick<='1';
                else
                    if baud_cnt=HALF_DIV-1 then half_tick<='1'; end if;
                    baud_cnt<=baud_cnt+1;
                end if;
            end if;
        end if;
    end process;

    -- RX FSM
    rx_fsm: process(clk)
    begin
        if rising_edge(clk) then
            if reset='1' then
                state<=IDLE; data_out<=(others=>'0');
                parity_error<='0'; framing_error<='0'; rx_done_r<='0'; bit_idx<=0; par_calc<='0';
            else
                rx_done_r<='0'; parity_error<='0'; framing_error<='0';
                case state is
                    when IDLE =>
                        if rx_sync='0' then state<=START_BIT; baud_cnt<=0; end if;

                    when START_BIT =>
                        if half_tick='1' then
                            if rx_sync='0' then
                                state<=DATA_BITS; bit_idx<=0; par_calc<='0';
                            else state<=IDLE; end if;
                        end if;

                    when DATA_BITS =>
                        if baud_tick='1' then
                            shift_reg(bit_idx)<=rx_sync;
                            par_calc<=par_calc xor rx_sync;
                            if bit_idx=7 then
                                if PARITY_EN=1 then state<=PARITY_BIT;
                                else state<=STOP_BIT; end if;
                            else bit_idx<=bit_idx+1;
                            end if;
                        end if;

                    when PARITY_BIT =>
                        if baud_tick='1' then
                            if PARITY_ODD=0 then parity_error<=par_calc xor rx_sync;
                            else parity_error<=not(par_calc xor rx_sync); end if;
                            state<=STOP_BIT;
                        end if;

                    when STOP_BIT =>
                        if baud_tick='1' then
                            if rx_sync='1' then
                                data_out<=shift_reg; rx_done_r<='1';
                            else framing_error<='1'; end if;
                            state<=IDLE;
                        end if;
                end case;
            end if;
        end if;
    end process;
end Behavioral;
