library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


------------------------------------------------------------
-- SIMD CORE
------------------------------------------------------------

entity simd_core is
    Port (
        CLK         : in STD_LOGIC;
        RESET       : in STD_LOGIC;

        STEP        : in STD_LOGIC;

        PAUSED      : in STD_LOGIC;

        INSTRUCTION : in STD_LOGIC_VECTOR(2 downto 0);

        RESULT1     : out STD_LOGIC_VECTOR(3 downto 0);
        RESULT2     : out STD_LOGIC_VECTOR(3 downto 0);

        COUT1       : out STD_LOGIC;
        COUT2       : out STD_LOGIC;

        ADDRESS_OUT : out STD_LOGIC_VECTOR(2 downto 0);

        ACTIVE_INSTRUCTION :
            out STD_LOGIC_VECTOR(2 downto 0);

        BUSY_OUT :
            out STD_LOGIC
    );
end simd_core;


architecture Behavioral of simd_core is

    --------------------------------------------------------
    -- MEMORY TYPE
    -- 8 memory locations
    -- Each value is 4 bits
    --------------------------------------------------------

    type MEMORY_TYPE is array (0 to 7)
        of STD_LOGIC_VECTOR(3 downto 0);


    --------------------------------------------------------
    -- ALU 1 MEMORY A
    --------------------------------------------------------

    constant MEM_A1 : MEMORY_TYPE := (

        0 => "0001",   -- 1
        1 => "0010",   -- 2
        2 => "0011",   -- 3
        3 => "0100",   -- 4
        4 => "0101",   -- 5
        5 => "0110",   -- 6
        6 => "0111",   -- 7
        7 => "1000"    -- 8

    );


    --------------------------------------------------------
    -- ALU 1 MEMORY B
    --------------------------------------------------------

    constant MEM_B1 : MEMORY_TYPE := (

        0 => "0001",   -- 1
        1 => "0001",   -- 1
        2 => "0010",   -- 2
        3 => "0010",   -- 2
        4 => "0011",   -- 3
        5 => "0011",   -- 3
        6 => "0100",   -- 4
        7 => "0100"    -- 4

    );


    --------------------------------------------------------
    -- ALU 2 MEMORY A
    --------------------------------------------------------

    constant MEM_A2 : MEMORY_TYPE := (

        0 => "1000",   -- 8
        1 => "0111",   -- 7
        2 => "0110",   -- 6
        3 => "0101",   -- 5
        4 => "0100",   -- 4
        5 => "0011",   -- 3
        6 => "0010",   -- 2
        7 => "0001"    -- 1

    );


    --------------------------------------------------------
    -- ALU 2 MEMORY B
    --------------------------------------------------------

    constant MEM_B2 : MEMORY_TYPE := (

        0 => "0001",   -- 1
        1 => "0010",   -- 2
        2 => "0011",   -- 3
        3 => "0100",   -- 4
        4 => "0101",   -- 5
        5 => "0110",   -- 6
        6 => "0111",   -- 7
        7 => "1000"    -- 8

    );


    --------------------------------------------------------
    -- CURRENT ADDRESS
    --------------------------------------------------------

    signal address :
        UNSIGNED(2 downto 0) := "000";


    --------------------------------------------------------
    -- CURRENT DATA
    --------------------------------------------------------

    signal A1 :
        STD_LOGIC_VECTOR(3 downto 0);

    signal B1 :
        STD_LOGIC_VECTOR(3 downto 0);

    signal A2 :
        STD_LOGIC_VECTOR(3 downto 0);

    signal B2 :
        STD_LOGIC_VECTOR(3 downto 0);


    --------------------------------------------------------
    -- ALU RESULTS
    --------------------------------------------------------

    signal F1 :
        STD_LOGIC_VECTOR(3 downto 0);

    signal F2 :
        STD_LOGIC_VECTOR(3 downto 0);

    signal Carry1 :
        STD_LOGIC;

    signal Carry2 :
        STD_LOGIC;


    --------------------------------------------------------
    -- CONTROL SIGNALS
    --------------------------------------------------------

    signal alu_sel :
        STD_LOGIC_VECTOR(2 downto 0);

    signal advance :
        STD_LOGIC;

    signal busy :
        STD_LOGIC;

begin

    --------------------------------------------------------
    -- CURRENT MEMORY VALUES
    --
    -- ADDRESS chooses which A/B pair is being used
    --------------------------------------------------------

    A1 <= MEM_A1(to_integer(address));

    B1 <= MEM_B1(to_integer(address));


    A2 <= MEM_A2(to_integer(address));

    B2 <= MEM_B2(to_integer(address));


    --------------------------------------------------------
    -- CONTROL UNIT
    --------------------------------------------------------

    CONTROL : entity work.control_unit
        port map (

            CLK         => CLK,

            RESET       => RESET,

            STEP        => STEP,

            INSTRUCTION => INSTRUCTION,

            PAUSED      => PAUSED,

            ALU_SEL     => alu_sel,

            ADVANCE     => advance,

            BUSY        => busy

        );


    --------------------------------------------------------
    -- ADDRESS COUNTER
    --
    -- Only changes when START/NEXT is pressed.
    --
    -- Address loops:
    --
    -- 0 1 2 3 4 5 6 7 0 1 ...
    --------------------------------------------------------

    process(CLK)
    begin

        if rising_edge(CLK) then

            if RESET = '1' then

                address <= "000";


            elsif advance = '1' then

                ------------------------------------------------
                -- LOOP FROM ADDRESS 7 BACK TO 0
                ------------------------------------------------

                if address = "111" then

                    address <= "000";

                else

                    address <= address + 1;

                end if;

            end if;

        end if;

    end process;


    --------------------------------------------------------
    -- ALU 1
    --------------------------------------------------------

    ALU1 : entity work.AU
        port map (

            A    => A1,

            B    => B1,

            S1   => alu_sel(2),

            S0   => alu_sel(1),

            Cin  => alu_sel(0),

            F    => F1,

            Cout => Carry1

        );


    --------------------------------------------------------
    -- ALU 2
    --------------------------------------------------------

    ALU2 : entity work.AU
        port map (

            A    => A2,

            B    => B2,

            S1   => alu_sel(2),

            S0   => alu_sel(1),

            Cin  => alu_sel(0),

            F    => F2,

            Cout => Carry2

        );


    --------------------------------------------------------
    -- OUTPUTS
    --------------------------------------------------------

    RESULT1 <= F1;

    RESULT2 <= F2;


    COUT1 <= Carry1;

    COUT2 <= Carry2;


    ADDRESS_OUT <=
        STD_LOGIC_VECTOR(address);


    ACTIVE_INSTRUCTION <=
        alu_sel;


    BUSY_OUT <=
        busy;


end Behavioral;



library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


------------------------------------------------------------
-- FPGA TOP LEVEL
------------------------------------------------------------

entity simd_top is

    Port (

        ----------------------------------------------------
        -- FPGA CLOCK
        ----------------------------------------------------

        CLK100MHZ :
            in STD_LOGIC;


        ----------------------------------------------------
        -- CONTROL SWITCHES
        --
        -- SW2 = S1
        -- SW1 = S0
        -- SW0 = Cin
        ----------------------------------------------------

        SW :
            in STD_LOGIC_VECTOR(2 downto 0);


        ----------------------------------------------------
        -- BUTTONS
        --
        -- BTNC = NEXT ADDRESS
        -- BTND = RESET
        -- BTNL = PAUSE / CONTINUE
        ----------------------------------------------------

        BTNC :
            in STD_LOGIC;

        BTND :
            in STD_LOGIC;

        BTNL :
            in STD_LOGIC;


        ----------------------------------------------------
        -- SEVEN SEGMENT
        ----------------------------------------------------

        SEG :
            out STD_LOGIC_VECTOR(6 downto 0);

        AN :
            out STD_LOGIC_VECTOR(7 downto 0);

        DP :
            out STD_LOGIC;


        ----------------------------------------------------
        -- CARRY LEDs
        ----------------------------------------------------

        LED :
            out STD_LOGIC_VECTOR(1 downto 0)

    );

end simd_top;


architecture Behavioral of simd_top is

    --------------------------------------------------------
    -- SIMD OUTPUTS
    --------------------------------------------------------

    signal result1 :
        STD_LOGIC_VECTOR(3 downto 0);

    signal result2 :
        STD_LOGIC_VECTOR(3 downto 0);

    signal cout1 :
        STD_LOGIC;

    signal cout2 :
        STD_LOGIC;


    --------------------------------------------------------
    -- ADDRESS / INSTRUCTION
    --------------------------------------------------------

    signal address :
        STD_LOGIC_VECTOR(2 downto 0);

    signal active_instruction :
        STD_LOGIC_VECTOR(2 downto 0);

    signal busy :
        STD_LOGIC;


    --------------------------------------------------------
    -- START/NEXT BUTTON
    --------------------------------------------------------

    signal btnc_sync1 :
        STD_LOGIC := '0';

    signal btnc_sync2 :
        STD_LOGIC := '0';

    signal btnc_previous :
        STD_LOGIC := '0';

    signal step_pulse :
        STD_LOGIC := '0';

    signal start_debounce :
        INTEGER range 0 to 2000000 := 0;


    --------------------------------------------------------
    -- PAUSE BUTTON
    --------------------------------------------------------

    signal btnl_sync1 :
        STD_LOGIC := '0';

    signal btnl_sync2 :
        STD_LOGIC := '0';

    signal btnl_previous :
        STD_LOGIC := '0';

    signal paused :
        STD_LOGIC := '0';

    signal pause_debounce :
        INTEGER range 0 to 2000000 := 0;


    --------------------------------------------------------
    -- DISPLAY
    --------------------------------------------------------

    signal display_counter :
        UNSIGNED(19 downto 0)
        := (others => '0');

    signal digit_select :
        STD_LOGIC_VECTOR(1 downto 0);

    signal display_value :
        STD_LOGIC_VECTOR(3 downto 0);

begin

    --------------------------------------------------------
    -- START / NEXT BUTTON
    --
    -- Creates ONE pulse every time BTNC is pressed.
    --------------------------------------------------------

    process(CLK100MHZ)
    begin

        if rising_edge(CLK100MHZ) then

            ------------------------------------------------
            -- Synchronize button
            ------------------------------------------------

            btnc_sync1 <= BTNC;

            btnc_sync2 <= btnc_sync1;


            ------------------------------------------------
            -- Default = no pulse
            ------------------------------------------------

            step_pulse <= '0';


            if BTND = '1' then

                btnc_previous <= '0';

                start_debounce <= 0;


            else

                ------------------------------------------------
                -- Debounce
                ------------------------------------------------

                if start_debounce > 0 then

                    start_debounce <=
                        start_debounce - 1;


                else

                    ------------------------------------------------
                    -- Detect new BTNC press
                    ------------------------------------------------

                    if btnc_sync2 = '1'
                       and btnc_previous = '0' then

                        step_pulse <= '1';

                        start_debounce <= 1999999;

                    end if;

                end if;


                btnc_previous <= btnc_sync2;

            end if;

        end if;

    end process;


    --------------------------------------------------------
    -- PAUSE / CONTINUE BUTTON
    --
    -- Press once  = PAUSE
    -- Press again = CONTINUE
    --------------------------------------------------------

    process(CLK100MHZ)
    begin

        if rising_edge(CLK100MHZ) then

            ------------------------------------------------
            -- Synchronize button
            ------------------------------------------------

            btnl_sync1 <= BTNL;

            btnl_sync2 <= btnl_sync1;


            if BTND = '1' then

                paused <= '0';

                btnl_previous <= '0';

                pause_debounce <= 0;


            else

                ------------------------------------------------
                -- Debounce
                ------------------------------------------------

                if pause_debounce > 0 then

                    pause_debounce <=
                        pause_debounce - 1;


                else

                    ------------------------------------------------
                    -- Detect new BTNL press
                    ------------------------------------------------

                    if btnl_sync2 = '1'
                       and btnl_previous = '0' then

                        paused <= NOT paused;

                        pause_debounce <= 1999999;

                    end if;

                end if;


                btnl_previous <= btnl_sync2;

            end if;

        end if;

    end process;


    --------------------------------------------------------
    -- SIMD CORE
    --------------------------------------------------------

    SIMD : entity work.simd_core
        port map (

            CLK                => CLK100MHZ,

            RESET              => BTND,

            STEP               => step_pulse,

            PAUSED             => paused,

            INSTRUCTION        => SW,

            RESULT1            => result1,

            RESULT2            => result2,

            COUT1              => cout1,

            COUT2              => cout2,

            ADDRESS_OUT        => address,

            ACTIVE_INSTRUCTION => active_instruction,

            BUSY_OUT           => busy

        );


    --------------------------------------------------------
    -- CARRY LEDs
    --------------------------------------------------------

    LED(0) <= cout1;

    LED(1) <= cout2;


    --------------------------------------------------------
    -- DISPLAY REFRESH COUNTER
    --------------------------------------------------------

    process(CLK100MHZ)
    begin

        if rising_edge(CLK100MHZ) then

            display_counter <=
                display_counter + 1;

        end if;

    end process;


    digit_select <=
        STD_LOGIC_VECTOR(
            display_counter(19 downto 18)
        );


    --------------------------------------------------------
    -- DISPLAY MULTIPLEXER
    --
    -- LEFT ? RIGHT
    --
    -- Instruction | Address | Result1 | Result2
    --------------------------------------------------------

    process(
        digit_select,
        result1,
        result2,
        address,
        active_instruction
    )

    begin

        AN <= "11111111";

        display_value <= "0000";


        case digit_select is


            ------------------------------------------------
            -- RIGHT MOST = ALU2 RESULT
            ------------------------------------------------

            when "00" =>

                AN <= "11111110";

                display_value <= result2;


            ------------------------------------------------
            -- ALU1 RESULT
            ------------------------------------------------

            when "01" =>

                AN <= "11111101";

                display_value <= result1;


            ------------------------------------------------
            -- ADDRESS
            ------------------------------------------------

            when "10" =>

                AN <= "11111011";

                display_value <=
                    '0' & address;


            ------------------------------------------------
            -- INSTRUCTION
            ------------------------------------------------

            when others =>

                AN <= "11110111";

                display_value <=
                    '0' & active_instruction;

        end case;

    end process;


    --------------------------------------------------------
    -- HEX TO 7 SEGMENT DECODER
    --------------------------------------------------------

    process(display_value)
    begin

        case display_value is

            when "0000" =>
                SEG <= "0000001"; -- 0

            when "0001" =>
                SEG <= "1001111"; -- 1

            when "0010" =>
                SEG <= "0010010"; -- 2

            when "0011" =>
                SEG <= "0000110"; -- 3

            when "0100" =>
                SEG <= "1001100"; -- 4

            when "0101" =>
                SEG <= "0100100"; -- 5

            when "0110" =>
                SEG <= "0100000"; -- 6

            when "0111" =>
                SEG <= "0001111"; -- 7

            when "1000" =>
                SEG <= "0000000"; -- 8

            when "1001" =>
                SEG <= "0000100"; -- 9

            when "1010" =>
                SEG <= "0001000"; -- A

            when "1011" =>
                SEG <= "1100000"; -- b

            when "1100" =>
                SEG <= "0110001"; -- C

            when "1101" =>
                SEG <= "1000010"; -- d

            when "1110" =>
                SEG <= "0110000"; -- E

            when "1111" =>
                SEG <= "0111000"; -- F

            when others =>
                SEG <= "1111111";

        end case;

    end process;


    --------------------------------------------------------
    -- DECIMAL POINT OFF
    --------------------------------------------------------

    DP <= '1';


end Behavioral;
