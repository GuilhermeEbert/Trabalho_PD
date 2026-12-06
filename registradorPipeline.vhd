library ieee;
use ieee.std_logic_1164.all;
entity registradorPipeline is
    port (
        clk           : in  std_logic;
        reset         : in  std_logic;
        enable        : in  std_logic;

        estadoEntrada : in  std_logic_vector(63 downto 0);
        chaveEntrada  : in  std_logic_vector(79 downto 0);

        estadoSaida   : out std_logic_vector(63 downto 0);
        chaveSaida    : out std_logic_vector(79 downto 0)
    );
end entity registradorPipeline;
architecture behavioral of registradorPipeline is
    signal estado : std_logic_vector(63 downto 0);
    signal chave  : std_logic_vector(79 downto 0);
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                estado <= (others => '0');
                chave  <= (others => '0');
            elsif enable = '1' then
                estado <= estadoEntrada;
                chave  <= chaveEntrada;
            end if;
        end if;
    end process;
    estadoSaida <= estado;
    chaveSaida  <= chave;
end architecture behavioral;
