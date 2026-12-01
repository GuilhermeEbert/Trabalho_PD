library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity processaChaveCombinacional is
    port (
        entrada    : in  std_logic_vector(79 downto 0);
        nRodada : in  std_logic_vector(4 downto 0);
        chaveRodada : out std_logic_vector(63 downto 0);
        proximaChave  : out std_logic_vector(79 downto 0)
    );
end entity processaChaveCombinacional;

architecture behavioral of processaChaveCombinacional is

    component sbox is
        port (
            entrada  : in  std_logic_vector(3 downto 0);
            saida : out std_logic_vector(3 downto 0)
        );
    end component;

    signal rotacao   : std_logic_vector(79 downto 0);
    signal saidaSbox  : std_logic_vector(3 downto 0);
    signal chaveSbox  : std_logic_vector(79 downto 0);

begin

    -- A subchave da rodada atual sao os 64 bits mais significativos
    chaveRodada <= entrada(79 downto 16);

    -- 1. Rotacao circular de 61 bits para a esquerda
    rotacao <= entrada(18 downto 0) & entrada(79 downto 19);

    -- 2. S-box nos 4 bits mais significativos (79 downto 76)
    rotacaoSbox : sbox
        port map (
            entrada  => rotacao(79 downto 76),
            saida => saidaSbox
        );

    chaveSbox <= saidaSbox & rotacao(75 downto 0);

    -- 3. XOR do contador de rodada (1 a 31) nos bits 19 downto 15
    proximaChave(79 downto 20) <= chaveSbox(79 downto 20);
    proximaChave(19 downto 15) <= chaveSbox(19 downto 15) xor nRodada;
    proximaChave(14 downto 0)  <= chaveSbox(14 downto 0);

end architecture behavioral;