library ieee;
use ieee.std_logic_1164.all;

entity shift_reg is
    generic (
        N : integer := 8   -- latimea registrului
    );
    port (
        clk    : in  std_logic;
        rst    : in  std_logic;
        load   : in  std_logic;
        shift  : in  std_logic;
        din    : in  std_logic_vector(N-1 downto 0);
        msb_in : in  std_logic;
        dout   : out std_logic_vector(N-1 downto 0)
    );
end shift_reg;

architecture behavioral of shift_reg is
    signal reg : std_logic_vector(N-1 downto 0);
begin
    process(clk, rst)
    begin
        if rst = '1' then
            reg <= (others => '0');

        elsif rising_edge(clk) then
            if load = '1' then
                reg <= din;

            elsif shift = '1' then
                -- shiftare la dreapta:
                reg <= msb_in & reg(N-1 downto 1);
            end if;
        end if;
    end process;

    dout <= reg;
end behavioral;
