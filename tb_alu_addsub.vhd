library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_alu_addsub is
end tb_alu_addsub;

architecture test of tb_alu_addsub is
    constant N : integer := 8;

    signal a, b, res : std_logic_vector(N-1 downto 0);
    signal sub : std_logic := '0';
begin

    DUT: entity work.alu_addsub
        generic map (N => N)
        port map (
            a => a,
            b => b,
            sub => sub,
            res => res
        );

    process
    begin
        -- TEST 1: 5 + 3 = 8
        a <= std_logic_vector(to_signed(5, N));
        b <= std_logic_vector(to_signed(3, N));
        sub <= '0';
        wait for 20 ns;

        -- TEST 2: 5 - 3 = 2
        sub <= '1';
        wait for 20 ns;

        -- TEST 3: (-5) + 6 = 1
        a <= std_logic_vector(to_signed(-5, N));
        b <= std_logic_vector(to_signed(6, N));
        sub <= '0';
        wait for 20 ns;

        -- TEST 4: (-5) - 6 = -11
        sub <= '1';
        wait for 20 ns;

        wait;
    end process;
end test;
