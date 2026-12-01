
library ieee;
use ieee.std_logic_1164.all;

entity registradorEstado is
    port (
        clk      : in  std_logic;
        reset    : in  std_logic;
        enable   : in  std_logic;
        entrada  : in  std_logic_vector(63 downto 0);
        saida	  : out std_logic_vector(63 downto 0)
    );
end entity registradorEstado;

architecture behavioral of registradorEstado is

    signal estado : std_logic_vector(63 downto 0);

begin

    process(clk)
    begin

        if rising_edge(clk) then

            if reset = '1' then
                estado <= (others => '0');

            elsif enable = '1' then
                estado <= entrada;

            end if;

        end if;

    end process;

    saida <= estado;

end architecture behavioral;
