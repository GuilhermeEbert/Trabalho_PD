library ieee;
use ieee.std_logic_1164.all;

entity sboxAninhada is
    port (
        entradaTotal  : in  std_logic_vector(63 downto 0);
        saidaTotal 	 : out std_logic_vector(63 downto 0)
    );
end entity sboxAninhada;

architecture behavioral of sboxAninhada is

    component sbox is
        port 
        (
            entrada  : in  std_logic_vector(3 downto 0);
            saida : out std_logic_vector(3 downto 0)
        );
    end component;

begin
    sbox0 : sbox
	port map(entrada =>entradaTotal(3 downto 0),saida => saidaTotal(3 downto 0));
    sbox1 : sbox
	port map(entrada =>entradaTotal(7 downto 4),saida => saidaTotal(7 downto 4));
    sbox2 : sbox
	port map(entrada =>entradaTotal(11 downto 8),saida => saidaTotal(11 downto 8));
    sbox3 : sbox
	port map(entrada =>entradaTotal(15 downto 12),saida => saidaTotal(15 downto 12));
    sbox4 : sbox
	port map(entrada =>entradaTotal(19 downto 16),saida => saidaTotal(19 downto 16));
    sbox5 : sbox
	port map(entrada =>entradaTotal(23 downto 20),saida => saidaTotal(23 downto 20));
    sbox6 : sbox
	port map(entrada =>entradaTotal(27 downto 24),saida => saidaTotal(27 downto 24));
    sbox7 : sbox
	port map(entrada =>entradaTotal(31 downto 28),saida => saidaTotal(31 downto 28));
    sbox8 : sbox
	port map(entrada =>entradaTotal(35 downto 32),saida => saidaTotal(35 downto 32));
    sbox9 : sbox
	port map(entrada =>entradaTotal(39 downto 36),saida => saidaTotal(39 downto 36));
    sbox10 : sbox
	port map(entrada =>entradaTotal(43 downto 40),saida => saidaTotal(43 downto 40));
    sbox11 : sbox
	port map(entrada =>entradaTotal(47 downto 44),saida => saidaTotal(47 downto 44));
    sbox12 : sbox
	port map(entrada =>entradaTotal(51 downto 48),saida => saidaTotal(51 downto 48));
    sbox13 : sbox
	port map(entrada =>entradaTotal(55 downto 52),saida => saidaTotal(55 downto 52));
    sbox14 : sbox
	port map(entrada =>entradaTotal(59 downto 56),saida => saidaTotal(59 downto 56));
    sbox15 : sbox
	port map(entrada =>entradaTotal(63 downto 60),saida => saidaTotal(63 downto 60));
end architecture behavioral;

