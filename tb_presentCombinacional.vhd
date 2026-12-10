library ieee;
use ieee.std_logic_1164.all;
entity tb_presentCombinacional is
end entity tb_presentCombinacional;
architecture simulacao of tb_presentCombinacional is

    component presentCombinacional is
        port (
            textoInicial : in  std_logic_vector(63 downto 0);
            chaveInicial : in  std_logic_vector(79 downto 0);
            textoFinal   : out std_logic_vector(63 downto 0)
        );
    end component;

    signal tb_textoInicial : std_logic_vector(63 downto 0);
    signal tb_chaveInicial : std_logic_vector(79 downto 0);
    signal tb_texto_final  : std_logic_vector(63 downto 0);

begin

    instanciacao : presentCombinacional
        port map (
            textoInicial => tb_textoInicial,
            chaveInicial => tb_chaveInicial,
            textoFinal   => tb_texto_final
        );

    stim_proc : process
    begin

        -- TESTE 1: chave zero e texto zero
        tb_textoInicial <= x"0000000000000000";
        tb_chaveInicial <= x"00000000000000000000";

        wait for 10 ns;

        assert tb_texto_final = x"5579C1387B228445"
            report "ERRO: resultado incorreto!"
            severity failure;

        report "Chave: " & to_hstring(tb_chaveInicial) &
            ", Texto: " & to_hstring(tb_textoInicial) &
            ", Resultado obtido: " & to_hstring(tb_texto_final)
            severity note;


        -- TESTE 2: chave e texto com todos os bits em 1
        tb_textoInicial <= x"FFFFFFFFFFFFFFFF";
        tb_chaveInicial <= x"FFFFFFFFFFFFFFFFFFFF";

        wait for 10 ns;

        assert tb_texto_final = x"3333DCD3213210D2"
            report "ERRO: resultado incorreto!"
            severity failure;

        report "Chave: " & to_hstring(tb_chaveInicial) &
            ", Texto: " & to_hstring(tb_textoInicial) &
            ", Resultado obtido: " & to_hstring(tb_texto_final)
            severity note;


        -- TESTE 3: chave zero e texto com todos os bits em 1
        tb_textoInicial <= x"FFFFFFFFFFFFFFFF";
        tb_chaveInicial <= x"00000000000000000000";

        wait for 10 ns;

        assert tb_texto_final = x"A112FFC72F68417B"
            report "ERRO: resultado incorreto!"
            severity failure;

        report "Chave: " & to_hstring(tb_chaveInicial) &
            ", Texto: " & to_hstring(tb_textoInicial) &
            ", Resultado obtido: " & to_hstring(tb_texto_final)
            severity note;
        -- TESTE 4: chave com todos os bits em 1 e texto zero
        tb_textoInicial <= x"0000000000000000";
        tb_chaveInicial <= x"FFFFFFFFFFFFFFFFFFFF";

        wait for 10 ns;

        assert tb_texto_final = x"E72C46C0F5945049"
            report "ERRO: resultado incorreto!"
            severity failure;
        report "Chave: " & to_hstring(tb_chaveInicial) &
            ", Texto: " & to_hstring(tb_textoInicial) &
            ", Resultado obtido: " & to_hstring(tb_texto_final)
            severity note;
        report "TODOS OS TESTES DO PRESENT-80 COMBINACIONAL PASSARAM!"
            severity note;

        wait;

    end process;

end architecture simulacao;
