
library ieee;
use ieee.std_logic_1164.all;

entity rodada is
    port (
        entrada  : in  std_logic_vector(63 downto 0);
        chaveRodada : in  std_logic_vector(63 downto 0);

        saida : out std_logic_vector(63 downto 0)
    );
end entity rodada;


architecture behavioral of rodada is
    signal saidaXor : std_logic_vector(63 downto 0);
    signal saidaSbox:std_logic_vector(63 downto 0);

    --instanciacao do componente sbox
    component sboxAninhada is
    port (
        entradaTotal  : in  std_logic_vector(63 downto 0);
        saidaTotal : out std_logic_vector(63 downto 0)
    );
    end component;

    --instanciacao do componente xorChave
    component xorChave is
    port
    (
        entrada  : in  std_logic_vector(63 downto 0);
        chave : in  std_logic_vector(63 downto 0);
        saida : out std_logic_vector(63 downto 0)
    );
    end component;

    component permutacao is
    port (
        entrada  : in  std_logic_vector(63 downto 0);
        saida : out std_logic_vector(63 downto 0)
    );
    end component;
begin
    xorChaveRodada : xorChave
    port map(entrada  => entrada,chave => chaveRodada,saida =>saidaXor);
    sboxXor : sboxAninhada
    port map(entradaTotal =>saidaXor,saidaTotal =>saidaSbox);
    permutacaoSbox : permutacao
    port map(entrada  =>saidaSbox,saida => saida);
end architecture behavioral;
