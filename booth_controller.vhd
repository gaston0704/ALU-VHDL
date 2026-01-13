library ieee;
use ieee.std_logic_1164.all;

entity booth_controller is
    generic (
        N : integer := 8
    );
    port (
        clk, rst   : in  std_logic;
        start      : in  std_logic;
        q0         : in  std_logic;
        q_minus1   : in  std_logic;

        alu_sub    : out std_logic;  -- 0 = add, 1 = sub
        load_A     : out std_logic;  -- incarca rezultatul ALU in A
        shift_en   : out std_logic;  -- face shift pe (A,Q,q(-1))
        done       : out std_logic   -- 1 cand operatia s-a terminat
    );
end booth_controller;

architecture behavioral of booth_controller is

    type state_type is (IDLE, CHECK_BITS, DO_ADD, DO_SUB, DO_SHIFT, FINISH);
    signal state, next_state : state_type;

    signal count : integer range 0 to N := 0;

begin

    -- Registru de stare + contor (secvential)
    process(clk, rst)
    begin
        if rst = '1' then
            state <= IDLE;
            count <= 0;
        elsif rising_edge(clk) then
            state <= next_state;

            -- initializam numarul de pasi la pornire
            if state = IDLE and start = '1' then
                count <= N;
            elsif state = DO_SHIFT and count > 0 then
                count <= count - 1;
            end if;
        end if;
    end process;

    -- Logica de tranzitie + iesiri (combinational)
    process(state, start, q0, q_minus1, count)
    begin
        -- valori implicite (safe)
        alu_sub  <= '0';
        load_A   <= '0';
        shift_en <= '0';
        done     <= '0';
        next_state <= state;

        case state is
            when IDLE =>
                if start = '1' then
                    next_state <= CHECK_BITS;
                else
                    next_state <= IDLE;
                end if;

            when CHECK_BITS =>
                if count = 0 then
                    next_state <= FINISH;
                else
                    -- decizia Booth:
                    --  q0 q(-1) = 01 -> A = A + M
                    --  q0 q(-1) = 10 -> A = A - M
                    --  altfel      -> doar shift
                    if (q0 = '0' and q_minus1 = '1') then
                        next_state <= DO_ADD;
                    elsif (q0 = '1' and q_minus1 = '0') then
                        next_state <= DO_SUB;
                    else
                        next_state <= DO_SHIFT;
                    end if;
                end if;

            when DO_ADD =>
                alu_sub  <= '0';  -- adunare
                load_A   <= '1';  -- incarcam rezultatul in A
                next_state <= DO_SHIFT;

            when DO_SUB =>
                alu_sub  <= '1';  -- scadere
                load_A   <= '1';  -- incarcam rezultatul in A
                next_state <= DO_SHIFT;

            when DO_SHIFT =>
                shift_en <= '1';  -- permitem shift-ul (A,Q,q-1)
                next_state <= CHECK_BITS;

            when FINISH =>
                done <= '1';
                -- ramane in FINISH pana cand start revine la 0, apoi poate porni o noua operatie
                if start = '0' then
                    next_state <= IDLE;
                else
                    next_state <= FINISH;
                end if;

        end case;
    end process;

end behavioral;
