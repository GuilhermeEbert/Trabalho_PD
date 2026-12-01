library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity fsm is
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

        finalizar  : out std_logic;
        terminado : out std_logic
    );
end entity fsm;

architecture behavioral of fsm is

    type tipoEstado is (
        PARADO,
        CARREGAR,
        RODADA,
        ATUALIZAR,
        FINAL,
        FINALIZADO
    );

    signal estadoAtual : tipoEstado;
    signal estadoSeguinte    : tipoEstado;

begin

    -- Registrador de estados sincrono
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                estadoAtual <= PARADO;
            else
                estadoAtual <= estadoSeguinte;
            end if;
        end if;
    end process;

    -- Logica de proximo estado
    process(estadoAtual, reset, contadorRodada)
    begin
        estadoSeguinte <= estadoAtual;

        case estadoAtual is
            when PARADO =>
                if reset = '0' then
                    estadoSeguinte <= CARREGAR;
                end if;

            when CARREGAR =>
                estadoSeguinte <= RODADA;

            when RODADA =>
                estadoSeguinte <= ATUALIZAR;

            when ATUALIZAR =>
                -- Apos atualizar da rodada 30 para a 31 (contadorRodada = "11111"), vai para FINAL
                if contadorRodada = "11111" then
                    estadoSeguinte <= FINAL;
                else
                    estadoSeguinte <= RODADA;
                end if;

            when FINAL =>
                estadoSeguinte <= FINALIZADO;

            when FINALIZADO =>
                if reset = '1' then
                    estadoSeguinte <= PARADO;
                end if;
        end case;
    end process;

    -- Logica de saidas de controle
    process(estadoAtual)
    begin
        carregarEstado      <= '0';
        enableMudarEstado   <= '0';
        enableChave         <= '0';
        enableContador      <= '0';
        resetContador       <= '0';
        finalizar           <= '0';
        terminado          <= '0';

        case estadoAtual is
            when PARADO =>
                null;

            when CARREGAR =>
                carregarEstado         <= '1';
                enableMudarEstado <= '1';
                enableChave         <= '1';
                resetContador      <= '1';

            when RODADA =>
                null;

            when ATUALIZAR =>
                enableMudarEstado <= '1';
                enableChave         <= '1';
                enableContador     <= '1';

            when FINAL =>
                finalizar <= '1';

            when FINALIZADO =>
                terminado <= '1';
        end case;
    end process;

    -- Indice da rodada (1 a 31) usado na atualizacao do key schedule
    process(estadoAtual, contadorRodada)
    begin
        contadorChaveRodada <= contadorRodada;

        if estadoAtual = CARREGAR then
            contadorChaveRodada <= "00000";
        elsif estadoAtual = ATUALIZAR then
            contadorChaveRodada <= std_logic_vector(unsigned(contadorRodada) + 1);
        end if;
    end process;

end architecture behavioral;