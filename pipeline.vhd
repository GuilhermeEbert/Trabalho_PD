
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pipeline is
    port (
        clk          : in  std_logic;
        reset        : in  std_logic;
        textoInicial : in  std_logic_vector(63 downto 0);
        chaveInicial : in  std_logic_vector(79 downto 0);
        textoFinal   : out std_logic_vector(63 downto 0)
    );
end entity pipeline;
architecture behavioral of pipeline is
    component rodada is
        port (
            entrada     : in  std_logic_vector(63 downto 0);
            chaveRodada : in  std_logic_vector(63 downto 0);
            saida       : out std_logic_vector(63 downto 0)
        );
    end component;
    component processaChaveCombinacional is
        port (
            entrada      : in  std_logic_vector(79 downto 0);
            nRodada      : in  std_logic_vector(4 downto 0);
            chaveRodada  : out std_logic_vector(63 downto 0);
            proximaChave : out std_logic_vector(79 downto 0)
        );
    end component;
    component registradorPipeline is
        port (
            clk           : in  std_logic;
            reset         : in  std_logic;
            enable        : in  std_logic;

            estadoEntrada : in  std_logic_vector(63 downto 0);
            chaveEntrada  : in  std_logic_vector(79 downto 0);

            estadoSaida   : out std_logic_vector(63 downto 0);
            chaveSaida    : out std_logic_vector(79 downto 0)
        );
    end component;
    type vetorEstados is array (0 to 31) of std_logic_vector(63 downto 0);
    type vetorChaves is array (0 to 31) of std_logic_vector(79 downto 0);
    type vetorChavesRodadas is array (0 to 30) of std_logic_vector(63 downto 0);
    type vetorProximasChaves is array (0 to 30) of std_logic_vector(79 downto 0);
    type vetorSaidasRodadas is array (0 to 30) of std_logic_vector(63 downto 0);
    signal estados : vetorEstados;
    signal chaves : vetorChaves;
    signal chaveRodadas : vetorChavesRodadas;
    signal proximasChaves : vetorProximasChaves;
    signal saidasRodadas : vetorSaidasRodadas;
begin
    estados(0) <= textoInicial;
    chaves(0) <= chaveInicial;
    rodadas : for r in 0 to 30 generate
        processadorChaveCombinacional : processaChaveCombinacional
            port map (
                entrada      => chaves(r),
                nRodada      => std_logic_vector(to_unsigned(r + 1, 5)),
                chaveRodada  => chaveRodadas(r),
                proximaChave => proximasChaves(r)
            );
        processadorRodada : rodada
            port map (
                entrada     => estados(r),
                chaveRodada => chaveRodadas(r),
                saida       => saidasRodadas(r)
            );
        registrador : registradorPipeline
            port map (
                clk           => clk,
                reset         => reset,
                enable        => '1',

                estadoEntrada => saidasRodadas(r),
                chaveEntrada  => proximasChaves(r),

                estadoSaida   => estados(r + 1),
                chaveSaida    => chaves(r + 1)
            );
    end generate rodadas;
    textoFinal <= estados(31) xor chaves(31)(79 downto 16);
end architecture behavioral;
