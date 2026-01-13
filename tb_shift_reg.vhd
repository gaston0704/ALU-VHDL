library ieee;
use ieee.std_logic_1164.all;

entity tb_shift_reg is
end tb_shift_reg;

architecture test of tb_shift_reg is
    constant N : integer := 8;

    signal clk, rst, load, shift : std_logic := '0';
    signal din : std_logic_vector(N-1 downto 0) := (others => '0');
    signal msb_in : std_logic := '0';
    signal dout : std_logic_vector(N-1 downto 0);

begin
    -- instantierea modulului testat
    DUT: entity work.shift_reg
        generic map (N => N)
        port map (
            clk => clk,
            rst => rst,
            load => load,
            shift => shift,
            din => din,
            msb_in => msb_in,
            dout => dout
        );

    -- clock: 10 ns
    clk <= not clk after 5 ns;

    -- secventa de test
    process
    begin
        -- reset
        rst <= '1'; wait for 20 ns;
        rst <= '0';

        -- test load
        din <= "10110011";
        load <= '1'; wait for 10 ns;
        load <= '0';

        -- doua shift-uri
        msb_in <= '1';
        shift <= '1'; wait for 10 ns;
        shift <= '0'; wait for 10 ns;

        shift <= '1'; wait for 10 ns;
        shift <= '0'; wait for 10 ns;

        wait;
    end process;

end test;
