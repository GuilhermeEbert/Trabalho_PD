
library ieee;
use ieee.std_logic_1164.all;

entity permutacao is
    port (
        entrada  : in  std_logic_vector(63 downto 0);
        saida : out std_logic_vector(63 downto 0)
    );
end entity permutacao;

architecture behavioral of permutacao is

begin

    permutacaoBit : for nBit in 0 to 63 generate

        bitNormal : if nBit < 63 generate
            saida((16*nBit) mod 63) <= entrada(nBit);
        end generate;

        bitFinal : if nBit = 63 generate
            saida(63) <= entrada(63);
        end generate;

    end generate;

end architecture behavioral;

