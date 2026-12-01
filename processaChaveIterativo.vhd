
library ieee;
use ieee.std_logic_1164.all;

entity processaChaveIterativo is
    port (
        clk           : in  std_logic;
        reset         : in  std_logic;
        enable        : in  std_logic;

        chaveInicial   : in  std_logic_vector(79 downto 0);
        contadorRodada : in  std_logic_vector(4 downto 0);

        chaveRodada     : out std_logic_vector(63 downto 0);
        chaveAtual   : out std_logic_vector(79 downto 0)
    );
end entity processaChaveIterativo;

architecture behavioral of processaChaveIterativo is

   signal registradorChave : std_logic_vector(79 downto 0);
   signal chaveShiftada 	: std_logic_vector(79 downto 0);
   signal saidaSbox    		: std_logic_vector(3 downto 0);
   signal chaveComSbox  	: std_logic_vector(79 downto 0);
   signal proximaChave    	: std_logic_vector(79 downto 0);
	
	component sbox is
    port (
        entrada  : in  std_logic_vector(3 downto 0);
        saida	  : out std_logic_vector(3 downto 0)
    );
	end component;
	
begin

    -- 1. Extrair a chave da rodada atual
    chaveRodada <= registradorChave(79 downto 16);

    -- 2. Rotacionar a chave 61 bits para a esquerda
    chaveShiftada <= registradorChave(18 downto 0) & registradorChave(79 downto 19);

    -- 3. Aplicar S-box aos quatro bits mais significativos
    sboxChave : sbox
        port map (entrada  => chaveShiftada(79 downto 76), saida => saidaSbox);

    -- 4. Substituir os quatro bits superiores
    chaveComSbox <= saidaSbox & chaveShiftada(75 downto 0);

    -- 5. XOR do contador nos bits 19 ate 15
    proximaChave <= chaveComSbox(79 downto 20) & (chaveComSbox(19 downto 15) xor contadorRodada) & chaveComSbox(14 downto 0);

    process(clk)
    begin

        if rising_edge(clk) then

            if reset = '1' then
                registradorChave <= (others => '0');

            elsif enable = '1' then

                if contadorRodada = "00000" then
                    registradorChave <= chaveInicial;
                else
                    registradorChave <= proximaChave;
                end if;

            end if;

        end if;

    end process;

    chaveAtual <= registradorChave;

end architecture behavioral;


