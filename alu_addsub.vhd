library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu_addsub is
    generic (
        N : integer := 8
    );
    port (
        a   : in  std_logic_vector(N-1 downto 0);
        b   : in  std_logic_vector(N-1 downto 0);
        sub : in  std_logic;  -- 0 = add, 1 = subtract
        res : out std_logic_vector(N-1 downto 0)
    );
end alu_addsub;

architecture behavioral of alu_addsub is
begin
    process(a, b, sub)
    begin
        if sub = '1' then
            -- res = a - b  (2's complement)
            res <= std_logic_vector(signed(a) - signed(b));
        else
            -- res = a + b
            res <= std_logic_vector(signed(a) + signed(b));
        end if;
    end process;
end behavioral;
