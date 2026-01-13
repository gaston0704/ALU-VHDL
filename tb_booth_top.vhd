library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_booth_top is
end tb_booth_top;

architecture sim of tb_booth_top is
    constant N : integer := 8;

    signal clk, rst  : std_logic := '0';
    signal start     : std_logic := '0';
    signal A_in      : std_logic_vector(N-1 downto 0);   -- multiplicand
    signal B_in      : std_logic_vector(N-1 downto 0);   -- multiplier
    signal P_out     : std_logic_vector(2*N-1 downto 0);
    signal done      : std_logic;
begin
    -- DUT
    DUT: entity work.booth_top
        generic map (N => N)
        port map (
            clk   => clk,
            rst   => rst,
            start => start,
            A_in  => A_in,
            B_in  => B_in,
            P_out => P_out,
            done  => done
        );


    -- clock 10 ns
    clk <= not clk after 5 ns;

    process
    begin
        -- RESET 
        rst <= '1';
        wait for 20 ns;
        rst <= '0';

        -- TEST 1: 7 * 3 = 21
        A_in <= std_logic_vector(to_signed(7,  N));  -- multiplicand
        B_in <= std_logic_vector(to_signed(3,  N));  -- multiplier

        start <= '1';     -- impuls de start
        wait for 10 ns;
        start <= '0';

        -- asteptam sa termine
        wait until done = '1';
        report "TEST1: 7 * 3 = " &
               integer'image(to_integer(signed(P_out)));

        wait for 40 ns;

        -- RESET intre teste
        rst <= '1';
        wait for 20 ns;
        rst <= '0';

        -- TEST 2: -4 * 6 = -24
        A_in <= std_logic_vector(to_signed(-4, N));
        B_in <= std_logic_vector(to_signed( 6, N));

        start <= '1';
        wait for 10 ns;
        start <= '0';

        wait until done = '1';
        report "TEST2: -4 * 6 = " &
               integer'image(to_integer(signed(P_out)));

        wait for 40 ns;

        -- RESET
        rst <= '1';
        wait for 20 ns;
        rst <= '0';

        -- TEST 3: -5 * -5 = 25
        A_in <= std_logic_vector(to_signed(-5, N));
        B_in <= std_logic_vector(to_signed(-5, N));

        start <= '1';
        wait for 10 ns;
        start <= '0';

        wait until done = '1';
        report "TEST3: -5 * -5 = " &
               integer'image(to_integer(signed(P_out)));

        wait;

    end process;

end sim;
