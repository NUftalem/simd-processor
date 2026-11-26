library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

------------------------------------------------------------
-- 1-BIT ARITHMETIC UNIT
------------------------------------------------------------
entity AU_1bit is
    Port (
        A         : in  STD_LOGIC;
        B         : in  STD_LOGIC;
        S1        : in  STD_LOGIC;
        S0        : in  STD_LOGIC;
        Cin       : in  STD_LOGIC;
        Carry_In  : in  STD_LOGIC;
        F         : out STD_LOGIC;
        Carry_Out : out STD_LOGIC
    );
end AU_1bit;


architecture Behavioral of AU_1bit is

    signal SEL : STD_LOGIC_VECTOR(2 downto 0);

    signal X : STD_LOGIC;
    signal Y : STD_LOGIC;

begin

    --------------------------------------------------------
    -- Selection
    --------------------------------------------------------
    SEL <= S1 & S0 & Cin;


    --------------------------------------------------------
    -- Select the two inputs going into the full adder
    --------------------------------------------------------
    process(A, B, SEL)
    begin

        case SEL is

            ------------------------------------------------
            -- 000 : A + B
            ------------------------------------------------
            when "000" =>
                X <= A;
                Y <= B;


            ------------------------------------------------
            -- 001 : A - B
            -- A + NOT(B) + 1
            ------------------------------------------------
            when "001" =>
                X <= A;
                Y <= NOT B;


            ------------------------------------------------
            -- 010 : NOT(A) + B
            ------------------------------------------------
            when "010" =>
                X <= NOT A;
                Y <= B;


            ------------------------------------------------
            -- 011 : B - A
            -- NOT(A) + B + 1
            ------------------------------------------------
            when "011" =>
                X <= NOT A;
                Y <= B;


            ------------------------------------------------
            -- 100 : A - 1
            ------------------------------------------------
            when "100" =>
                X <= A;
                Y <= '1';


            ------------------------------------------------
            -- 101 : A + 1
            ------------------------------------------------
            when "101" =>
                X <= A;
                Y <= '0';


            ------------------------------------------------
            -- 110 : NOT(A)
            ------------------------------------------------
            when "110" =>
                X <= NOT A;
                Y <= '0';


            ------------------------------------------------
            -- 111 : NOT(A) + 1
            -- 2's complement of A
            ------------------------------------------------
            when "111" =>
                X <= NOT A;
                Y <= '0';


            when others =>
                X <= '0';
                Y <= '0';

        end case;

    end process;


    --------------------------------------------------------
    -- Full Adder
    --------------------------------------------------------
    F <= X XOR Y XOR Carry_In;

    Carry_Out <= (X AND Y) OR
                 (X AND Carry_In) OR
                 (Y AND Carry_In);

end Behavioral;



------------------------------------------------------------
-- 4-BIT ARITHMETIC UNIT
------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity AU is
    Port (
        A    : in  STD_LOGIC_VECTOR(3 downto 0);
        B    : in  STD_LOGIC_VECTOR(3 downto 0);

        S1   : in  STD_LOGIC;
        S0   : in  STD_LOGIC;
        Cin  : in  STD_LOGIC;

        F    : out STD_LOGIC_VECTOR(3 downto 0);
        Cout : out STD_LOGIC
    );
end AU;


architecture Structural of AU is

    --------------------------------------------------------
    -- Ripple-carry signals
    --------------------------------------------------------
    signal C : STD_LOGIC_VECTOR(4 downto 0);

    --------------------------------------------------------
    -- Internal result
    --------------------------------------------------------
    signal F_internal : STD_LOGIC_VECTOR(3 downto 0);

    --------------------------------------------------------
    -- Raw carry coming from the final full adder
    --------------------------------------------------------
    signal Raw_Cout : STD_LOGIC;

    --------------------------------------------------------
    -- Signed overflow signals
    --------------------------------------------------------
    signal Overflow_AB : STD_LOGIC;
    signal Overflow_BA : STD_LOGIC;

begin

    --------------------------------------------------------
    -- Initial carry
    --
    -- Cin is also the least significant selection bit.
    -- Operations requiring +1 have Cin = 1.
    --------------------------------------------------------
    C(0) <= Cin;


    --------------------------------------------------------
    -- BIT 0
    --------------------------------------------------------
    AU0 : entity work.AU_1bit
        port map (
            A         => A(0),
            B         => B(0),
            S1        => S1,
            S0        => S0,
            Cin       => Cin,
            Carry_In  => C(0),
            F         => F_internal(0),
            Carry_Out => C(1)
        );


    --------------------------------------------------------
    -- BIT 1
    --------------------------------------------------------
    AU1 : entity work.AU_1bit
        port map (
            A         => A(1),
            B         => B(1),
            S1        => S1,
            S0        => S0,
            Cin       => Cin,
            Carry_In  => C(1),
            F         => F_internal(1),
            Carry_Out => C(2)
        );


    --------------------------------------------------------
    -- BIT 2
    --------------------------------------------------------
    AU2 : entity work.AU_1bit
        port map (
            A         => A(2),
            B         => B(2),
            S1        => S1,
            S0        => S0,
            Cin       => Cin,
            Carry_In  => C(2),
            F         => F_internal(2),
            Carry_Out => C(3)
        );


    --------------------------------------------------------
    -- BIT 3
    --------------------------------------------------------
    AU3 : entity work.AU_1bit
        port map (
            A         => A(3),
            B         => B(3),
            S1        => S1,
            S0        => S0,
            Cin       => Cin,
            Carry_In  => C(3),
            F         => F_internal(3),
            Carry_Out => C(4)
        );


    --------------------------------------------------------
    -- Send internal result to output
    --------------------------------------------------------
    F <= F_internal;


    --------------------------------------------------------
    -- Raw carry from most significant bit
    --------------------------------------------------------
    Raw_Cout <= C(4);


    --------------------------------------------------------
    -- OVERFLOW FOR A - B
    --
    -- Overflow occurs when A and B have different signs
    -- and the result has a different sign from A.
    --------------------------------------------------------
    Overflow_AB <= (A(3) XOR B(3)) AND
                   (F_internal(3) XOR A(3));


    --------------------------------------------------------
    -- OVERFLOW FOR B - A
    --
    -- Overflow occurs when B and A have different signs
    -- and the result has a different sign from B.
    --------------------------------------------------------
    Overflow_BA <= (B(3) XOR A(3)) AND
                   (F_internal(3) XOR B(3));


    --------------------------------------------------------
    -- COUT OUTPUT
    --
    -- 001 = A - B
    --       Show signed overflow instead of raw carry
    --
    -- 011 = B - A
    --       Show signed overflow instead of raw carry
    --
    -- All other operations use normal raw carry.
    --------------------------------------------------------
    process(S1, S0, Cin, Overflow_AB, Overflow_BA, Raw_Cout)
    begin

        if (S1 = '0' AND S0 = '0' AND Cin = '1') then

            -- A - B
            Cout <= Overflow_AB;

        elsif (S1 = '0' AND S0 = '1' AND Cin = '1') then

            -- B - A
            Cout <= Overflow_BA;

        else

            -- Other operations use normal carry
            Cout <= Raw_Cout;

        end if;

    end process;

end Structural;
