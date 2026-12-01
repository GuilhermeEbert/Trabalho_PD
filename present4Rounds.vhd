library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity present4Rounds is
    port (
        clk    : in std_logic;
        reset  : in std_logic;

        textoInicial : in std_logic_vector(63 downto 0);
        chaveInicial : in std_logic_vector(79 downto 0);

        textoFinal : out std_logic_vector(63 downto 0);
        concluido : out std_logic
    );
end entity present4Rounds;


architecture behavioral of present4Rounds is

    component rodada is
        port (
            entrada     : in std_logic_vector(63 downto 0);
            chaveRodada : in std_logic_vector(63 downto 0);
            saida       : out std_logic_vector(63 downto 0)
        );
    end component;

    component processaChaveCombinacional is
        port (
            entrada      : in std_logic_vector(79 downto 0);
            nRodada      : in std_logic_vector(4 downto 0);
            chaveRodada  : out std_logic_vector(63 downto 0);
            proximaChave : out std_logic_vector(79 downto 0)
        );
    end component;


    type tipoEstado is (
        PARADO,
        CARREGAR,
        EXECUTAR,
        FINALIZADO
    );

    type vetorEstados is array (0 to 4) of std_logic_vector(63 downto 0);
    type vetorChaves is array (0 to 4) of std_logic_vector(79 downto 0);
    type vetorChavesRodadas is array (0 to 3) of std_logic_vector(63 downto 0);
    type vetorContadores is array (0 to 3) of std_logic_vector(4 downto 0);


    signal estadoAtual : tipoEstado;

    signal passo : integer range 0 to 7;

    signal estadoRegistrador : std_logic_vector(63 downto 0);
    signal chaveRegistrador  : std_logic_vector(79 downto 0);

    signal estados : vetorEstados;
    signal chaves : vetorChaves;

    signal chavesRodadas  : vetorChavesRodadas;
    signal contadorChaves : vetorContadores;

    signal estadoSeguinte : std_logic_vector(63 downto 0);
    signal chaveSeguinte  : std_logic_vector(79 downto 0);


begin

    estados(0) <= estadoRegistrador;
    chaves(0) <= chaveRegistrador;
	 
    rodadas : for r in 0 to 3 generate

        contadorChaves(r) <= "11111"
            when (passo = 7 and r = 3)
            else std_logic_vector(to_unsigned(4 * passo + r + 1, 5));


        geradorChave : processaChaveCombinacional
            port map (
                entrada      => chaves(r),
                nRodada      => contadorChaves(r),
                chaveRodada  => chavesRodadas(r),
                proximaChave => chaves(r + 1)
            );


        processadorRodada : rodada
            port map (
                entrada     => estados(r),
                chaveRodada => chavesRodadas(r),
                saida       => estados(r + 1)
            );

    end generate rodadas;

    estadoSeguinte <= estados(3)
        when passo = 7
        else estados(4);

    chaveSeguinte <= chaves(3)
        when passo = 7
        else chaves(4);


    -- logica de fsm e registradores

    process(clk)
    begin

        if rising_edge(clk) then

            if reset = '1' then

                estadoAtual <= PARADO;
                passo <= 0;

                estadoRegistrador <= (others => '0');
                chaveRegistrador <= (others => '0');

            else

                case estadoAtual is

                    when PARADO =>
                        estadoAtual <= CARREGAR;


                    when CARREGAR =>

                        estadoRegistrador <= textoInicial;
                        chaveRegistrador <= chaveInicial;

                        passo <= 0;

                        estadoAtual <= EXECUTAR;


                    when EXECUTAR =>

                        estadoRegistrador <= estadoSeguinte;
                        chaveRegistrador <= chaveSeguinte;

                        if passo < 7 then

                            passo <= passo + 1;

                        else

                            estadoAtual <= FINALIZADO;

                        end if;


                    when FINALIZADO =>
                        null;

                end case;

            end if;

        end if;

    end process;

	 
	-- Ultima rodada

    textoFinal <= estadoRegistrador xor chaveRegistrador(79 downto 16);

    concluido <= '1' when estadoAtual = FINALIZADO else '0';

end architecture behavioral;