library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity booth_top is
    generic (
        N : integer := 8
    );
    port (
        clk, rst  : in  std_logic;
        start     : in  std_logic;
        A_in      : in  std_logic_vector(N-1 downto 0); -- multiplicand (M)
        B_in      : in  std_logic_vector(N-1 downto 0); -- multiplier  (Q)
        P_out     : out std_logic_vector(2*N-1 downto 0);
        done      : out std_logic
    );
end booth_top;

architecture structural of booth_top is

    -- semnale registre
    signal A_reg : std_logic_vector(N-1 downto 0);
    signal Q_reg : std_logic_vector(N-1 downto 0);
    signal q_minus1 : std_logic := '0';

    -- ALU
    signal alu_res  : std_logic_vector(N-1 downto 0);
    signal alu_sub  : std_logic;

    -- control
    signal load_A, shift_en : std_logic;

begin
    -- REGISTRUL A (partial product)
    AREG : entity work.shift_reg
        generic map (N => N)
        port map (
            clk    => clk,
            rst    => rst,
            load   => load_A,
            shift  => shift_en,
            din    => alu_res,
            msb_in => A_reg(N-1),     -- bitul de semn dublat la shift
            dout   => A_reg
        );

    -- REGISTRUL Q (multiplier)
    QREG : entity work.shift_reg
        generic map (N => N)
        port map (
            clk    => clk,
            rst    => rst,
            load   => start,
            shift  => shift_en,
            din    => B_in,
            msb_in => A_reg(0),       -- lsb al A merge in Q
            dout   => Q_reg
        );

    -- BITUL Q(-1)
    process(clk, rst)
    begin
        if rst = '1' then
            q_minus1 <= '0';
        elsif rising_edge(clk) then
            if shift_en = '1' then
                q_minus1 <= Q_reg(0);
            elsif start = '1' then
                q_minus1 <= '0';
            end if;
        end if;
    end process;


    -- ALU (A +- M)
    ALU: entity work.alu_addsub
        generic map (N => N)
        port map (
            a   => A_reg,
            b   => A_in,
            sub => alu_sub,
            res => alu_res
        );

    -- CONTROLLER Booth (FSM)
    CTRL: entity work.booth_controller
        generic map (N => N)
        port map (
            clk        => clk,
            rst        => rst,
            start      => start,
            q0         => Q_reg(0),
            q_minus1   => q_minus1,
            alu_sub    => alu_sub,
            load_A     => load_A,
            shift_en   => shift_en,
            done       => done
        );

    -- OUTPUT FINAL
    P_out <= A_reg & Q_reg;

end structural;
