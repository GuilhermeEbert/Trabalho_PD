library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity contador is
    port (
        clk   : in  std_logic;
        reset : in  std_logic;
        enable : in std_logic;

        acumulador : out std_logic_vector(4 downto 0);
        finalizado  : out std_logic
    );
end entity contador;

architecture behavioral of contador is
    signal atual : unsigned(4 downto 0) := (others => '0');
begin

    process(clk)
    begin
        if rising_edge(clk) then

            if reset = '1' then
                atual <= (others => '0');

            elsif enable = '1' then

                if atual < 31 then
                    atual <= atual + 1;
                end if;

            end if;

        end if;
    end process;

    acumulador <= std_logic_vector(atual);

    finalizado <= '1' when atual = 31 else '0';

end architecture behavioral;
