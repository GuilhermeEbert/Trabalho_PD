library ieee;
use ieee.std_logic_1164.all;

entity tb_presentinterativo is
end entity tb_presentinterativo;

architecture simulacao of tb_presentinterativo is

    component presentIterativo is
        port (
            clk          : in  std_logic;
            reset        : in  std_logic;
            textoInicial : in  std_logic_vector(63 downto 0);
            chaveInicial : in  std_logic_vector(79 downto 0);
            textoFinal   : out std_logic_vector(63 downto 0);
            finalizado   : out std_logic
        );
    end component;

    signal tb_clk          : std_logic := '0';
    signal tb_reset        : std_logic := '1';
    signal tb_finalizado   : std_logic;
    signal tb_textoInicial : std_logic_vector(63 downto 0);
    signal tb_chaveInicial : std_logic_vector(79 downto 0);
    signal tb_texto_final  : std_logic_vector(63 downto 0);

begin

    instanciacao : presentIterativo
        port map (
            clk          => tb_clk,
            reset        => tb_reset,
            textoInicial => tb_textoInicial,
            chaveInicial => tb_chaveInicial,
            textoFinal   => tb_texto_final,
            finalizado   => tb_finalizado
        );

    clk_proc : process
    begin
        tb_clk <= '0';
        wait for 10 ns;
        tb_clk <= '1';
        wait for 10 ns;
    end process;

    stim_proc : process
    begin

        -- TESTE 1: chave zero e texto zero
        tb_textoInicial <= x"0000000000000000";
        tb_chaveInicial <= x"00000000000000000000";

        tb_reset <= '1';
        wait for 20 ns;
        tb_reset <= '0';

        wait until tb_finalizado = '1' for 2 us;

        assert tb_finalizado = '1'
            report "ERRO: a criptografia nao terminou!"
            severity failure;

        wait for 1 ns;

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

        tb_reset <= '1';
        wait for 20 ns;
        tb_reset <= '0';

        wait until tb_finalizado = '1' for 2 us;

        assert tb_finalizado = '1'
            report "ERRO: a criptografia nao terminou!"
            severity failure;

        wait for 1 ns;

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

        tb_reset <= '1';
        wait for 20 ns;
        tb_reset <= '0';

        wait until tb_finalizado = '1' for 2 us;

        assert tb_finalizado = '1'
            report "ERRO: a criptografia nao terminou!"
            severity failure;

        wait for 1 ns;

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

        tb_reset <= '1';
        wait for 20 ns;
        tb_reset <= '0';

        wait until tb_finalizado = '1' for 2 us;

        assert tb_finalizado = '1'
            report "ERRO: a criptografia nao terminou!"
            severity failure;

        wait for 1 ns;

        assert tb_texto_final = x"E72C46C0F5945049"
            report "ERRO: resultado incorreto!"
            severity failure;

        report "Chave: " & to_hstring(tb_chaveInicial) &
            ", Texto: " & to_hstring(tb_textoInicial) &
            ", Resultado obtido: " & to_hstring(tb_texto_final)
            severity note;


        report "TODOS OS TESTES DO PRESENT-80 ITERATIVO PASSARAM!"
            severity note;

        wait;

    end process;

end architecture simulacao;
