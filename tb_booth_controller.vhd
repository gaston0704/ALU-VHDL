library ieee;
use ieee.std_logic_1164.all;

entity tb_booth_controller is
end tb_booth_controller;

architecture sim of tb_booth_controller is
    constant N : integer := 8;

    -- semnale catre DUT
    signal clk       : std_logic := '0';
    signal rst       : std_logic := '0';
    signal start     : std_logic := '0';
    signal q0        : std_logic := '0';
    signal q_minus1  : std_logic := '0';

    -- semnale de iesire
    signal alu_sub   : std_logic;
    signal load_A    : std_logic;
    signal shift_en  : std_logic;
    signal done      : std_logic;

begin
    -- Instantierea modulului booth_controller
    DUT: entity work.booth_controller
        generic map (N => N)
        port map (
            clk       => clk,
            rst       => rst,
            start     => start,
            q0        => q0,
            q_minus1  => q_minus1,
            alu_sub   => alu_sub,
            load_A    => load_A,
            shift_en  => shift_en,
            done      => done
        );

    -- Clock: 10 ns
    clk <= not clk after 5 ns;

    process
    begin
        -- RESET
        rst <= '1';
        wait for 20 ns;
        rst <= '0';

        -- PORNIREA FSM: start = 1
        start <= '1';
        wait for 10 ns;
        start <= '0';

        -- TEST 1: q0 q(-1) = 01  -> trebuie DO_ADD
        q0 <= '0';
        q_minus1 <= '1';
        wait for 40 ns;

        -- TEST 2: q0 q(-1) = 10  -> trebuie DO_SUB
        q0 <= '1';
        q_minus1 <= '0';
        wait for 40 ns;


        -- TEST 3: q0 q(-1) = 00  -> trebuie doar SHIFT
        q0 <= '0';
        q_minus1 <= '0';
        wait for 40 ns;

        -- TEST 4: terminarea numararii (count = 0)
        -- lasam FSM-ul sa ajunga singur la DONE dupa cativa pasi.
        wait for 200 ns;

        wait;
    end process;

end sim;
