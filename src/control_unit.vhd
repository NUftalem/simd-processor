library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity control_unit is
    Port (
        CLK         : in  STD_LOGIC;
        RESET       : in  STD_LOGIC;

        -- One pulse for each START/NEXT button press
        STEP        : in  STD_LOGIC;

        -- Current instruction from switches
        INSTRUCTION : in  STD_LOGIC_VECTOR(2 downto 0);

        -- 1 = paused, 0 = running
        PAUSED      : in  STD_LOGIC;

        -- Instruction sent to BOTH ALUs
        ALU_SEL     : out STD_LOGIC_VECTOR(2 downto 0);

        -- One pulse tells address to move forward
        ADVANCE     : out STD_LOGIC;

        BUSY        : out STD_LOGIC
    );
end control_unit;


architecture Behavioral of control_unit is

    type STATE_TYPE is (
        IDLE,
        RUNNING
    );

    signal state : STATE_TYPE := IDLE;

    signal instruction_reg :
        STD_LOGIC_VECTOR(2 downto 0) := "000";

begin

    --------------------------------------------------------
    -- CONTROL UNIT
    --------------------------------------------------------

    process(CLK)
    begin

        if rising_edge(CLK) then

            if RESET = '1' then

                state <= IDLE;

                instruction_reg <= "000";


            else

                ------------------------------------------------
                -- Every NEXT/START press:
                --
                -- Save current instruction
                -- Keep SIMD system running
                ------------------------------------------------

                if STEP = '1' and PAUSED = '0' then

                    instruction_reg <= INSTRUCTION;

                    state <= RUNNING;

                end if;

            end if;

        end if;

    end process;


    --------------------------------------------------------
    -- SAME INSTRUCTION TO BOTH ALUs
    --------------------------------------------------------

    ALU_SEL <= INSTRUCTION;


    --------------------------------------------------------
    -- MOVE ADDRESS ONLY WHEN USER PRESSES STEP
    --------------------------------------------------------

    ADVANCE <= '1'
               when (
                    STEP = '1'
                    and PAUSED = '0'
               )
               else '0';


    --------------------------------------------------------
    -- BUSY
    --------------------------------------------------------

    BUSY <= '0'
            when state = IDLE
            else '1';

end Behavioral;