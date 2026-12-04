
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity present4Rounds is
    port (
        clk          : in  std_logic;
        reset        : in  std_logic;

        textoInicial : in  std_logic_vector(63 downto 0);
        chaveInicial : in  std_logic_vector(79 downto 0);

        textoFinal   : out std_logic_vector(63 downto 0);
        concluido    : out std_logic
    );
end entity present4Rounds;

architecture estrutural of present4Rounds is

    -- Componentes já existentes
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

    -- Estados da máquina de controle
    type tipoEstado is (
        PARADO,
        CARREGAR,
        EXECUTAR,
        FINALIZADO
    );

    signal estadoAtual : tipoEstado;

    -- Contador dos grupos de quatro rodadas
    signal passo : integer range 0 to 7;

    -- Registradores
    signal estadoRegistrador : std_logic_vector(63 downto 0);
    signal chaveRegistrador  : std_logic_vector(79 downto 0);

    -- Estados intermediários
    signal s1, s2, s3, s4 : std_logic_vector(63 downto 0);

    -- Chaves intermediárias
    signal k1, k2, k3, k4 : std_logic_vector(79 downto 0);

    -- Chaves de cada rodada
    signal chavesRodada1 : std_logic_vector(63 downto 0);
    signal chavesRodada2 : std_logic_vector(63 downto 0);
    signal chavesRodada3 : std_logic_vector(63 downto 0);
    signal chavesRodada4 : std_logic_vector(63 downto 0);

    -- Contadores das rodadas
    signal r1, r2, r3, r4 : std_logic_vector(4 downto 0);

begin

    --------------------------------------------------
    -- CONTADORES DAS QUATRO RODADAS
    --------------------------------------------------

    r1 <= std_logic_vector(to_unsigned(4 * passo + 1, 5));
    r2 <= std_logic_vector(to_unsigned(4 * passo + 2, 5));
    r3 <= std_logic_vector(to_unsigned(4 * passo + 3, 5));

    r4 <= "11111" when passo = 7 else
          std_logic_vector(to_unsigned(4 * passo + 4, 5));


    --------------------------------------------------
    -- PRIMEIRA RODADA
    --------------------------------------------------

    chave1 : processaChaveCombinacional
        port map (
            entrada      => chaveRegistrador,
            nRodada      => r1,
            chaveRodada  => chavesRodada1,
            proximaChave => k1
        );

    rodada1 : rodada
        port map (
            entrada     => estadoRegistrador,
            chaveRodada => chavesRodada1,
            saida       => s1
        );


    --------------------------------------------------
    -- SEGUNDA RODADA
    --------------------------------------------------

    chave2 : processaChaveCombinacional
        port map (
            entrada      => k1,
            nRodada      => r2,
            chaveRodada  => chavesRodada2,
            proximaChave => k2
        );

    rodada2 : rodada
        port map (
            entrada     => s1,
            chaveRodada => chavesRodada2,
            saida       => s2
        );


    --------------------------------------------------
    -- TERCEIRA RODADA
    --------------------------------------------------

    chave3 : processaChaveCombinacional
        port map (
            entrada      => k2,
            nRodada      => r3,
            chaveRodada  => chavesRodada3,
            proximaChave => k3
        );

    rodada3 : rodada
        port map (
            entrada     => s2,
            chaveRodada => chavesRodada3,
            saida       => s3
        );


    --------------------------------------------------
    -- QUARTA RODADA
    --------------------------------------------------

    chave4 : processaChaveCombinacional
        port map (
            entrada      => k3,
            nRodada      => r4,
            chaveRodada  => chavesRodada4,
            proximaChave => k4
        );

    rodada4 : rodada
        port map (
            entrada     => s3,
            chaveRodada => chavesRodada4,
            saida       => s4
        );


    --------------------------------------------------
    -- MÁQUINA DE CONTROLE E REGISTRADORES
    --------------------------------------------------

    process(clk)
    begin
        if rising_edge(clk) then

            if reset = '1' then

                estadoAtual       <= PARADO;
                passo             <= 0;
                estadoRegistrador <= (others => '0');
                chaveRegistrador  <= (others => '0');

            else

                case estadoAtual is

                    when PARADO =>

                        estadoAtual <= CARREGAR;


                    when CARREGAR =>

                        estadoRegistrador <= textoInicial;
                        chaveRegistrador  <= chaveInicial;

                        passo <= 0;

                        estadoAtual <= EXECUTAR;


                    when EXECUTAR =>

                        if passo = 7 then

                            -- Último grupo: somente três rodadas
                            estadoRegistrador <= s3;
                            chaveRegistrador  <= k3;

                            estadoAtual <= FINALIZADO;

                        else

                            -- Grava o resultado das quatro rodadas
                            estadoRegistrador <= s4;
                            chaveRegistrador  <= k4;

                            passo <= passo + 1;

                        end if;


                    when FINALIZADO =>

                        estadoAtual <= FINALIZADO;


                end case;

            end if;

        end if;
    end process;


    --------------------------------------------------
    -- RESULTADO FINAL
    --------------------------------------------------

    textoFinal <= estadoRegistrador xor chaveRegistrador(79 downto 16);

    concluido <= '1' when estadoAtual = FINALIZADO else '0';

end architecture estrutural;

