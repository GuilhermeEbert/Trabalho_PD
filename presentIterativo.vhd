
library ieee;
use ieee.std_logic_1164.all;

entity presentIterativo is
    port (
        clk    : in std_logic;
        reset  : in std_logic;

        textoInicial : in std_logic_vector(63 downto 0);
        chaveInicial : in std_logic_vector(79 downto 0);

        textoFinal  : out std_logic_vector(63 downto 0);
        finalizado  : out std_logic
    );
end entity presentIterativo;


architecture behavioral of presentIterativo is

    component fsm is
        port (
            clk   : in std_logic;
            reset : in std_logic;

            contadorRodada : in std_logic_vector(4 downto 0);

            carregarEstado         : out std_logic;
            enableMudarEstado : out std_logic;

            enableChave     : out std_logic;
            enableContador : out std_logic;
            resetContador  : out std_logic;

            contadorChaveRodada : out std_logic_vector(4 downto 0);

            finalizar : out std_logic;
            terminado     : out std_logic
        );
    end component;

    component contador is
        port (
            clk    : in std_logic;
            reset  : in std_logic;
            enable : in std_logic;

            acumulador : out std_logic_vector(4 downto 0);
            finalizado  : out std_logic
        );
    end component;

    component processaChaveIterativo is
        port (
            clk           : in std_logic;
            reset         : in std_logic;
            enable        : in std_logic;
            chaveInicial   : in std_logic_vector(79 downto 0);
            contadorRodada : in std_logic_vector(4 downto 0);

            chaveRodada   : out std_logic_vector(63 downto 0);
            chaveAtual : out std_logic_vector(79 downto 0)
        );
    end component;

    component registradorEstado is
        port (
            clk      : in std_logic;
            reset    : in std_logic;
            enable   : in std_logic;
            entrada  : in std_logic_vector(63 downto 0);
            saida    : out std_logic_vector(63 downto 0)
        );
    end component;

    component rodada is
        port (
            entrada  : in std_logic_vector(63 downto 0);
            chaveRodada : in std_logic_vector(63 downto 0);
            saida : out std_logic_vector(63 downto 0)
        );
    end component;


    ------------------------------------------------
    -- DECLARACAO DOS SINAIS INTERNOS
    ------------------------------------------------

    -- Sinais da FSM
    signal carregarEstado         : std_logic;
    signal enableMudarEstado : std_logic;

    signal enableChave     : std_logic;
    signal enableContador : std_logic;
    signal resetContador  : std_logic;

    signal contadorChaveRodada : std_logic_vector(4 downto 0);

    signal finalizar : std_logic;
    signal fsmFinalizado : std_logic;

    -- Sinais do contador
    signal contadorRodada : std_logic_vector(4 downto 0);
    signal resetContadorTotal : std_logic;

    -- Sinais do registrador de estado
    signal estadoAtual : std_logic_vector(63 downto 0);
    signal estadoSeguinte    : std_logic_vector(63 downto 0);
    signal estadoRegistrador : std_logic_vector(63 downto 0);

    -- Sinais do Key Schedule
    signal chaveRodada   : std_logic_vector(63 downto 0);
    signal chaveAtual : std_logic_vector(79 downto 0);

    -- Sinal nao utilizado do contador
    signal contadorFinalizado : std_logic;


begin

    ------------------------------------------------
    -- 1. FSM
    ------------------------------------------------

    controle : fsm
        port map (
            clk => clk,
            reset => reset,

            contadorRodada => contadorRodada,

            carregarEstado => carregarEstado,
            enableMudarEstado => enableMudarEstado,

            enableChave => enableChave,
            enableContador => enableContador,
            resetContador => resetContador,

            contadorChaveRodada => contadorChaveRodada,

            finalizar => finalizar,
            terminado => fsmFinalizado
        );


    ------------------------------------------------
    -- 2. CONTADOR DE RODADAS
    ------------------------------------------------

    resetContadorTotal <= reset or resetContador;

    counter : contador
        port map (
            clk => clk,
            reset => resetContadorTotal,
            enable => enableContador,

            acumulador => contadorRodada,
            finalizado => contadorFinalizado
        );


    ------------------------------------------------
    -- 3. KEY SCHEDULE
    ------------------------------------------------

    geradorChave : processaChaveIterativo
        port map (
            clk => clk,
            reset => reset,
            enable => enableChave,

            chaveInicial => chaveInicial,
            contadorRodada => contadorChaveRodada,

            chaveRodada => chaveRodada,
            chaveAtual => chaveAtual
        );


    ------------------------------------------------
    -- 4. MULTIPLEXADOR DO REGISTRADOR DE ESTADO
    ------------------------------------------------

    estadoRegistrador <= textoInicial
        when carregarEstado = '1'
        else estadoSeguinte;


    ------------------------------------------------
    -- 5. REGISTRADOR DE ESTADO
    ------------------------------------------------

    registrador : registradorEstado
        port map (
            clk => clk,
            reset => reset,
            enable => enableMudarEstado,

            entrada => estadoRegistrador,
            saida => estadoAtual
        );


    ------------------------------------------------
    -- 6. RODADA PRESENT
    ------------------------------------------------

    logicaRodada : rodada
        port map (
            entrada => estadoAtual,
            chaveRodada => chaveRodada,
            saida => estadoSeguinte
        );


    ------------------------------------------------
    -- 7. XOR FINAL COM K32
    ------------------------------------------------

    textoFinal <= estadoAtual xor chaveRodada;


    ------------------------------------------------
    -- 8. SINAL DE CONCLUSAO
    ------------------------------------------------

    finalizado <= fsmFinalizado;

end architecture behavioral;

