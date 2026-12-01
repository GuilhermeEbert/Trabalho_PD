library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity presentCombinacional is
    port (
        textoInicial   : in  std_logic_vector(63 downto 0);
        chaveInicial : in  std_logic_vector(79 downto 0);
        textoFinal  : out std_logic_vector(63 downto 0)
    );
end entity presentCombinacional;

architecture behavioral of presentCombinacional is

    component rodada is
        port (
            entrada  	: in  std_logic_vector(63 downto 0);
            chaveRodada : in  std_logic_vector(63 downto 0);
            saida 		: out std_logic_vector(63 downto 0)
        );
    end component;

    component processaChaveCombinacional is
        port (
            entrada    : in  std_logic_vector(79 downto 0);
            nRodada : in  std_logic_vector(4 downto 0);
            chaveRodada : out std_logic_vector(63 downto 0);
            proximaChave  : out std_logic_vector(79 downto 0)
        );
    end component;

	 -- para instanciar todos estados
    type vetorEstados is array (0 to 31) of std_logic_vector(63 downto 0);
    type vetorChaves  is array (0 to 31) of std_logic_vector(79 downto 0);
    type vetorChavesRodadas is array (0 to 30) of std_logic_vector(63 downto 0);

    signal estados : vetorEstados;
    signal chaves   : vetorChaves;
    signal chaveRodadas : vetorChavesRodadas;

begin

    -- Entradas iniciais da cadeia combinacional
    estados(0) <= textoInicial;
    chaves(0) <= chaveInicial;

    -- 31 rodadas desenroladas em cascata
    rodadas : for r in 0 to 30 generate

        processadorChaveCombinacional : processaChaveCombinacional
            port map (
                entrada    => chaves(r),
                nRodada => std_logic_vector(to_unsigned(r + 1, 5)),
                chaveRodada => chaveRodadas(r),
                proximaChave  => chaves(r + 1)
            );

        processadorRodada : rodada
            port map (
                entrada  => estados(r),
                chaveRodada => chaveRodadas(r),
                saida => estados(r + 1)
            );

    end generate rodadas;

    -- XOR final com K32 (64 bits mais significativos de chaves(31))
    textoFinal <= estados(31) xor chaves(31)(79 downto 16);

end architecture behavioral;