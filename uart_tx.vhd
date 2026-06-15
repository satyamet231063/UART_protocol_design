-- ============================================================
-- Project : UART Protocol Design
-- File    : uart_tx.vhd
-- Author  : Satyam Dubey | Nexys A7 | 50 MHz
-- Desc    : Full UART Transmitter FSM with baud generator,
--           parity, start/stop bits, TX busy flag
-- ============================================================
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity uart_tx is
    Generic (
        CLK_FREQ   : integer := 50_000_000;
        BAUD_RATE  : integer := 9600;
        PARITY_EN  : integer := 1;
        PARITY_ODD : integer := 0
    );
    Port (
        clk      : in  STD_LOGIC;
        reset    : in  STD_LOGIC;
        tx_start : in  STD_LOGIC;
        data_in  : in  STD_LOGIC_VECTOR(7 downto 0);
        tx       : out STD_LOGIC;
        tx_busy  : out STD_LOGIC;
        tx_done  : out STD_LOGIC
    );
end uart_tx;

architecture Behavioral of uart_tx is
    constant BAUD_DIV : integer := CLK_FREQ / BAUD_RATE;

    type tx_state_t is (IDLE, START_BIT, DATA_BITS, PARITY_BIT, STOP_BIT);
    signal state : tx_state_t := IDLE;

    signal baud_cnt  : integer range 0 to BAUD_DIV-1 := 0;
    signal baud_tick : STD_LOGIC := '0';
    signal bit_idx   : integer range 0 to 7 := 0;
    signal shift_reg : STD_LOGIC_VECTOR(7 downto 0) := (others=>'0');
    signal par_bit   : STD_LOGIC := '0';
    signal tx_r      : STD_LOGIC := '1';
    signal tx_done_r : STD_LOGIC := '0';
begin
    tx      <= tx_r;
    tx_done <= tx_done_r;

    -- Baud generator
    baud_gen: process(clk)
    begin
        if rising_edge(clk) then
            if reset='1' then baud_cnt<=0; baud_tick<='0';
            elsif baud_cnt=BAUD_DIV-1 then baud_cnt<=0; baud_tick<='1';
            else baud_cnt<=baud_cnt+1; baud_tick<='0';
            end if;
        end if;
    end process;

    -- TX FSM
    tx_fsm: process(clk)
    begin
        if rising_edge(clk) then
            if reset='1' then
                state<=IDLE; tx_r<='1'; tx_busy<='0'; tx_done_r<='0'; bit_idx<=0;
            else
                tx_done_r<='0';
                case state is
                    when IDLE =>
                        tx_r<='1'; tx_busy<='0';
                        if tx_start='1' then
                            shift_reg<=data_in;
                            par_bit<=data_in(7) xor data_in(6) xor data_in(5) xor data_in(4)
                                     xor data_in(3) xor data_in(2) xor data_in(1) xor data_in(0);
                            state<=START_BIT; tx_busy<='1';
                        end if;

                    when START_BIT =>
                        if baud_tick='1' then
                            tx_r<='0'; bit_idx<=0; state<=DATA_BITS;
                        end if;

                    when DATA_BITS =>
                        if baud_tick='1' then
                            tx_r<=shift_reg(bit_idx);
                            if bit_idx=7 then
                                if PARITY_EN=1 then state<=PARITY_BIT;
                                else state<=STOP_BIT; end if;
                            else bit_idx<=bit_idx+1;
                            end if;
                        end if;

                    when PARITY_BIT =>
                        if baud_tick='1' then
                            if PARITY_ODD=1 then tx_r<=not par_bit;
                            else tx_r<=par_bit; end if;
                            state<=STOP_BIT;
                        end if;

                    when STOP_BIT =>
                        if baud_tick='1' then
                            tx_r<='1'; tx_done_r<='1'; tx_busy<='0'; state<=IDLE;
                        end if;
                end case;
            end if;
        end if;
    end process;
end Behavioral;
