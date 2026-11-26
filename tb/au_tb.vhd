library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity AU_tb is
end AU_tb;

architecture Behavioral of AU_tb is

    signal A    : STD_LOGIC_VECTOR(3 downto 0);
    signal B    : STD_LOGIC_VECTOR(3 downto 0);

    signal S1   : STD_LOGIC;
    signal S0   : STD_LOGIC;
    signal Cin  : STD_LOGIC;

    signal F    : STD_LOGIC_VECTOR(3 downto 0);
    signal Cout : STD_LOGIC;

begin

    --------------------------------------------------------
    -- DEVICE UNDER TEST
    --------------------------------------------------------

    DUT : entity work.AU
        port map (
            A    => A,
            B    => B,
            S1   => S1,
            S0   => S0,
            Cin  => Cin,
            F    => F,
            Cout => Cout
        );


    --------------------------------------------------------
    -- TEST CASES
    --------------------------------------------------------

    process
    begin

        ----------------------------------------------------
        -- TEST 1: A + B
        -- (-7) + 5 = -2
        --
        -- -7 = 1001
        --  5 = 0101
        -- -2 = 1110
        ----------------------------------------------------

        A <= "1001";
        B <= "0101";

        S1  <= '0';
        S0  <= '0';
        Cin <= '0';

        wait for 20 ns;

        assert F = "1110"
            report "ERROR: -7 + 5"
            severity error;


        ----------------------------------------------------
        -- TEST 2: A + B
        -- 5 + 7 = 12
        -- 12 = 1100
        ----------------------------------------------------

        A <= "0101";
        B <= "0111";

        S1  <= '0';
        S0  <= '0';
        Cin <= '0';

        wait for 20 ns;

        assert F = "1100"
            report "ERROR: 5 + 7"
            severity error;


        ----------------------------------------------------
        -- TEST 3: A - B
        -- 2 - 6 = -4
        -- -4 = 1100
        ----------------------------------------------------

        A <= "0010";
        B <= "0110";

        S1  <= '0';
        S0  <= '0';
        Cin <= '1';

        wait for 20 ns;

        assert F = "1100"
            report "ERROR: 2 - 6"
            severity error;


        ----------------------------------------------------
        -- TEST 4: A - B
        -- 5 - 2 = 3
        ----------------------------------------------------

        A <= "0101";
        B <= "0010";

        S1  <= '0';
        S0  <= '0';
        Cin <= '1';

        wait for 20 ns;

        assert F = "0011"
            report "ERROR: 5 - 2"
            severity error;


        ----------------------------------------------------
        -- TEST 5: B - A
        -- Board case: (4,6)
        -- B - A = 6 - 4 = 2
        ----------------------------------------------------

        A <= "0100";
        B <= "0110";

        S1  <= '0';
        S0  <= '1';
        Cin <= '1';

        wait for 20 ns;

        assert F = "0010"
            report "ERROR: 6 - 4"
            severity error;


        ----------------------------------------------------
        -- TEST 6: B - A
        -- Board case: (3,2)
        -- B - A = 2 - 3 = -1
        -- -1 = 1111
        ----------------------------------------------------

        A <= "0011";
        B <= "0010";

        S1  <= '0';
        S0  <= '1';
        Cin <= '1';

        wait for 20 ns;

        assert F = "1111"
            report "ERROR: 2 - 3"
            severity error;


        ----------------------------------------------------
        -- TEST 7: 2's Complement of A
        -- A = 5
        -- NOT(5) + 1 = -5
        -- -5 = 1011
        ----------------------------------------------------

        A <= "0101";
        B <= "0011";

        S1  <= '1';
        S0  <= '1';
        Cin <= '1';

        wait for 20 ns;

        assert F = "1011"
            report "ERROR: 2's complement of A"
            severity error;


        ----------------------------------------------------
        -- TEST 8: Increment A
        -- 5 + 1 = 6
        ----------------------------------------------------

        A <= "0101";
        B <= "0011";

        S1  <= '1';
        S0  <= '0';
        Cin <= '1';

        wait for 20 ns;

        assert F = "0110"
            report "ERROR: Increment A"
            severity error;


        ----------------------------------------------------
        -- TEST 9: Decrement A
        -- 5 - 1 = 4
        ----------------------------------------------------

        A <= "0101";
        B <= "0011";

        S1  <= '1';
        S0  <= '0';
        Cin <= '0';

        wait for 20 ns;

        assert F = "0100"
            report "ERROR: Decrement A"
            severity error;


        ----------------------------------------------------
        -- END
        ----------------------------------------------------

        wait;

    end process;

end Behavioral;
