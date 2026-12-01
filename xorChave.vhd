library ieee;
use ieee.std_logic_1164.all;

entity xorChave is
    port
    (
        entrada  	: in  std_logic_vector(63 downto 0);
        chave 		: in  std_logic_vector(63 downto 0);
        saida 		: out std_logic_vector(63 downto 0)
    );
end entity xorChave;
architecture behavioral of xorChave is
begin
	saida <= entrada xor chave;
end behavioral;
