library ieee;
use ieee.std_logic_1164.all;

entity fsm_demo is
  port (
    clk   : in  std_logic;
    reset : in  std_logic;
    go    : in  std_logic;
    done  : out std_logic
  );
end entity fsm_demo;

architecture rtl of fsm_demo is
  type state_type is (idle, run, finish);
  signal state : state_type;
begin

  process (clk)
  begin
    if rising_edge(clk) then
      if reset = '1' then
        state <= idle;
        done  <= '0';
      else
        case state is
          when idle =>
            done <= '0';
            if go = '1' then
              state <= run;
            end if;
          when run =>
            if go = '0' then
              state <= finish;
            end if;
          when finish =>
            done  <= '1';
            state <= idle;
        end case;
      end if;
    end if;
  end process;

end architecture rtl;
