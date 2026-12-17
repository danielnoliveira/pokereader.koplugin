# PokéReader

**Leia algumas páginas. Encontre Pokémon. Complete sua Pokédex.**

PokéReader é um plugin experimental para
[KOReader](https://github.com/koreader/koreader) que transforma o avanço
da leitura em uma jornada de captura de Pokémon. A cada intervalo de
páginas, um novo encontro pode acontecer --- e sua coleção cresce
enquanto você lê.

O progresso é salvo localmente no dispositivo. O código do plugin
analisado não faz chamadas de rede.

## O que ele faz

-   **Encontros durante a leitura.** A cada intervalo configurado de
    páginas avançadas, o PokéReader pode gerar um encontro com um
    Pokémon.
-   **Captura automática.** Quando um Pokémon aparece, ele é registrado
    automaticamente na sua Pokédex. Não é necessário sair do livro para
    confirmar a captura.
-   **Pokédex.** Consulte os Pokémon disponíveis, veja quais já foram
    registrados e abra a ficha de cada um.
-   **Formas alternativas.** O catálogo diferencia espécies e formas,
    permitindo registrar separadamente variantes como formas regionais.
-   **Sprites.** As fichas exibem a imagem do Pokémon quando há um
    sprite correspondente no pacote do plugin.
-   **Atributos e tipos.** Consulte tipos, geração e atributos-base: HP,
    Attack, Defense, Sp. Atk, Sp. Def e Speed.
-   **Encontros com pesos diferentes.** A seleção considera o total dos
    atributos-base como uma aproximação de raridade. Pokémon com totais
    mais altos recebem pesos menores; há também um mecanismo gradual
    para reduzir sequências longas sem encontros de maior raridade.
-   **Cópias duplicadas.** Encontrar um Pokémon que já está na sua
    Pokédex aumenta a quantidade de cópias registrada.
-   **Estatísticas gerais.** Acompanhe páginas contabilizadas, Pokémon
    registrados, capturas, cópias duplicadas, encontros, conquistas e a
    distância até o próximo encontro.
-   **Conquistas.** Desbloqueie conquistas por marcos de captura,
    páginas lidas, conclusão da Pokédex e conclusão das demais
    conquistas.
-   **Configurações.** Ajuste o intervalo entre encontros e escolha uma
    preferência de idioma nas configurações do plugin.

    
## Capturas de tela

Confira o PokéReader em funcionamento:

| Status Geral | Pokédex |
|:---:|:---:|
| ![Status Geral](readme_images/general_status.png) | ![Pokédex](readme_images/pokedex.png) |
| **Detalhes do Pokémon** | **Conquistas** |
| ![Detalhes do Pokémon](readme_images/pokemon_details.png) | ![Conquistas](readme_images/achievements.png) |
| **Tela inicial** | **Configurações** |
| ![Tela Inicial do PokéReader](readme_images/home.png) | ![Configurações](readme_images/settings.png) |


## Como funciona

O PokéReader acompanha os eventos de atualização de página do KOReader
enquanto um documento está aberto.

1.  Ao abrir um livro, o plugin registra a página inicial para começar a
    acompanhar o avanço.
2.  Quando você avança, as páginas contabilizadas são somadas ao
    progresso.
3.  Ao atingir o intervalo configurado, acontece uma tentativa de
    encontro.
4.  Se um Pokémon aparecer, ele é registrado automaticamente na Pokédex.
    Se o encontro não resultar em Pokémon, o progresso do intervalo é
    reiniciado e a leitura continua.

O intervalo padrão é de **20 páginas**. Você pode escolher um valor
entre **10 e 100 páginas**, em incrementos de 10.

### Encontros e raridade

O catálogo contém **1.207 registros**, correspondentes a **1.025
espécies**, incluindo formas alternativas. A seleção de encontros usa o
total dos atributos-base como aproximação de raridade: registros com
totais mais altos têm menor peso na seleção.

O sistema também inclui uma pequena chance inicial de encontro vazio.
Essa chance diminui depois de encontros vazios consecutivos. Para
Pokémon com total de atributos igual ou superior a 550, o peso aumenta
gradualmente depois de encontros sem um Pokémon dessa faixa.

> A raridade é uma regra própria do PokéReader baseada nos atributos do
> catálogo. Ela não representa necessariamente as taxas oficiais dos
> jogos Pokémon.

## Instalação

**Antes de começar:** você precisa ter o KOReader instalado no seu
e-reader. Em um Kindle, isso normalmente exige um dispositivo com
jailbreak e KOReader instalado.

1.  Baixe o pacote do PokéReader na seção [Releases](../../releases) do
    repositório. Se estiver instalando a partir do código-fonte, extraia
    a pasta `pokereader.koplugin` do arquivo ZIP.
2.  Conecte o e-reader ao computador.
3.  Copie a pasta inteira `pokereader.koplugin` para a pasta `plugins`
    do KOReader:
    -   **Kindle:** `koreader/plugins/`
    -   **Kobo:** `.adds/koreader/plugins/`
    -   **Android:** pasta `koreader/plugins/` no armazenamento interno
    -   **Outros dispositivos:** pasta `plugins` dentro do diretório do
        KOReader
4.  Ejete o dispositivo com segurança e reinicie o KOReader.

Depois de reiniciar, abra o menu principal do KOReader e procure
**PokéReader** na seção **Tools/Ferramentas**.

## Usando o PokéReader

Abra **Tools/Ferramentas → PokéReader**. O menu principal oferece:

-   **General status:** resumo da leitura, coleção, capturas,
    duplicatas, encontros, conquistas e páginas restantes até o próximo
    encontro.
-   **Pokédex:** catálogo de Pokémon. A indicação `[OK]` identifica os
    registros que já estão na sua coleção. Selecione uma entrada para
    consultar sua ficha.
-   **Settings:** configurações do plugin.
-   **Achievements:** lista de conquistas disponíveis e seu estado.
    Selecione uma conquista para consultar a condição de desbloqueio.
-   **Help:** explicação resumida do funcionamento e instruções de
    backup.

### Configurar o intervalo de encontros

1.  Abra **PokéReader → Settings**.
2.  Selecione **Encounter interval**.
3.  Escolha um intervalo entre 10 e 100 páginas.

O valor escolhido é salvo automaticamente.

### Consultar a Pokédex

1.  Abra **PokéReader → Pokédex**.
2.  Percorra o catálogo.
3.  Selecione um Pokémon para ver sua ficha, incluindo sprite (quando
    disponível), número, forma, tipos e atributos.
4.  Pokémon já registrados exibem também informações da sua coleção,
    como nível, XP e quantidade de cópias.

### Conquistas

As conquistas incluem marcos de captura (de 1 a 1.000 Pokémon), marcos
de páginas (100, 1.000 e 5.000), registro de toda a Pokédex e
desbloqueio de todas as conquistas.

## Idiomas

O pacote inclui **62 arquivos de localização** na pasta `l10n`. A
interface utiliza o mecanismo de tradução do KOReader.

O menu de configurações também apresenta uma lista de preferências de
idioma. Na versão atual, essa opção salva a escolha do usuário, mas
ainda não aplica a troca de idioma à interface. Para alterar o idioma
efetivo da interface, utilize a configuração de idioma do próprio
KOReader.

## Seus dados

O progresso é armazenado localmente nos arquivos de dados do KOReader:

-   `settings/pokereader.lua` --- configurações do plugin, como
    intervalo de encontros e preferência de idioma.
-   `data/pokereader/pokemon_progress.lua` --- progresso da coleção,
    equipe, páginas, XP, encontros, capturas, duplicatas e conquistas.

O catálogo CSV e os sprites ficam dentro da pasta instalada
`pokereader.koplugin/pokemon_data/`. Esses arquivos são recursos do
plugin e não guardam seu progresso pessoal.

O código do plugin incluído neste pacote não contém chamadas de rede. Os
dados de leitura e da coleção permanecem nos arquivos locais do
KOReader.

## Atualização e backup

Seu progresso não fica dentro da pasta do plugin. Por isso, atualizar os
arquivos do PokéReader não deve exigir apagar seus dados.

**Antes de atualizar, faça um backup destes arquivos:**

-   `koreader/settings/pokereader.lua`
-   `koreader/data/pokereader/pokemon_progress.lua`

Os caminhos podem variar conforme o dispositivo e a organização de
pastas da instalação do KOReader.

**Para atualizar:**

1.  Feche o KOReader.
2.  Copie os dois arquivos de dados acima para um local seguro.
3.  Remova a pasta antiga `pokereader.koplugin` de `plugins/`.
4.  Copie a nova pasta `pokereader.koplugin` para `plugins/`.
5.  Inicie o KOReader.

**Para migrar para outro dispositivo:** instale o PokéReader no novo
dispositivo e, com o KOReader fechado, copie os arquivos de configuração
e progresso para os mesmos diretórios da nova instalação.

**Se algo der errado:** feche o KOReader e restaure os arquivos de
backup.

## Reiniciar o progresso

Para apagar a coleção e começar novamente:

1.  Abra **PokéReader → Settings**.
2.  Selecione **Reset PokéReader**.
3.  Confirme a operação.

Essa ação apaga Pokémon registrados, níveis, XP, equipe e conquistas,
além das estatísticas de progresso salvas pelo plugin. Faça um backup
antes de confirmar, caso queira preservar seus dados.

## Desinstalação

1.  Feche o KOReader.
2.  Apague a pasta `pokereader.koplugin` de `plugins/`.
3.  Para remover também os dados do PokéReader, apague:
    -   `settings/pokereader.lua`
    -   `data/pokereader/`

Se quiser apenas remover o plugin e manter a possibilidade de recuperar
seu progresso depois, não apague os arquivos de dados.

## Compatibilidade

O PokéReader foi desenvolvido como um plugin do KOReader e utiliza sua
API de interface, armazenamento e eventos de leitura.

O pacote fornecido não contém uma matriz de dispositivos ou versões
testadas. A compatibilidade deve ser confirmada no modelo e na versão do
KOReader usados. Se encontrar um problema, abra uma
[Issue](../../issues) e inclua a versão do KOReader, o modelo do
dispositivo e, quando possível, o arquivo `crash.log`.


## Roadmap

O PokéReader é um projeto experimental, e existem muitas possibilidades para expandir a experiência de leitura e coleção. Confira algumas ideias que estão sendo consideradas para futuras atualizações.

### 🎨 Interface e Experiência do Usuário
- [ ] Melhorias na interface e na experiência de navegação pelos menus e telas do plugin.
- [ ] Mais feedback visual durante encontros, capturas e conquistas.
- [ ] Novas opções de personalização.

### ✨ Variantes de Pokémon
- [ ] Encontros com Pokémon Shiny, incluindo sprites próprios e raridade diferenciada.
- [ ] Encontros especiais e novas variantes colecionáveis.

### 🌍 Sistema Dinâmico de Encontros
- [ ] Encontros baseados no horário: diferentes Pokémon dependendo do período do dia.
- [ ] Encontros influenciados pelo clima.
- [ ] Encontros influenciados pelas fases da lua.
- [ ] Encontros especiais durante feriados, eventos sazonais e datas comemorativas.
- [ ] Novas regras e condições para o aparecimento de Pokémon.

### ⚔️ Sistema de Times e Progressão
- [ ] Formação e gerenciamento de times Pokémon.
- [ ] Evolução de níveis e ganho de XP com base nas páginas lidas.
- [ ] Novas mecânicas de progressão e bônus para os times.
- [ ] Mais possibilidades de utilização dos Pokémon coletados.

### 📚 Integração com a Estante
- [ ] Integração com a estante de livros do KOReader.
- [ ] Exibição dos Pokémon favoritos como ornamentos decorativos nas capas dos livros ou elementos da estante.
- [ ] Personalização dos Pokémon exibidos e de suas posições.

### 🏆 Sistema de Batalhas (Ideia de Longo Prazo)
- [ ] Explorar a possibilidade de implementar um sistema de batalhas por turnos.
- [ ] Utilizar Pokémon coletados e a composição do time nas batalhas.
- [ ] Introduzir recompensas e progressão relacionadas às batalhas.

> **Nota:** este roadmap apresenta possíveis direções futuras para o projeto, não funcionalidades confirmadas ou compromissos de lançamento. As prioridades e o escopo podem mudar conforme o desenvolvimento evolui.


## Limitações conhecidas

-   **Contagem de páginas não equivale à leitura efetiva.** O plugin
    acompanha o avanço de página informado pelo KOReader; não consegue
    confirmar se o texto foi realmente lido.
-   **Saltos de página são limitados.** Para reduzir ganhos artificiais,
    cada evento de atualização contabiliza no máximo três páginas
    avançadas.
-   **Navegação também pode contar.** Como a contagem depende do avanço
    de página, navegar pelo livro pode contribuir para o progresso.
-   **Captura automática.** A versão atual registra automaticamente os
    Pokémon encontrados; um sistema de captura manual ainda não está
    disponível.
-   **Equipe e XP.** Há estruturas de dados e rotinas de equipe/XP no
    código, mas o gerenciamento da equipe ainda não está integrado ao
    menu principal. Esses recursos não devem ser considerados parte do
    fluxo normal de uso nesta versão.
-   **Idioma configurável.** A opção de idioma salva uma preferência,
    mas ainda não altera efetivamente o idioma da interface.
-   **Raridade aproximada.** A probabilidade de encontro é calculada com
    base no total dos atributos do catálogo, não em dados oficiais de
    raridade.
-   **Projeto experimental.** O plugin deve ser considerado uma versão
    em desenvolvimento. Faça backups regulares do progresso.

## Suporte e contribuições

Encontrou um erro, tem uma sugestão ou quer contribuir? Abra uma
[Issue](../../issues) no repositório. Ao relatar um problema, informe a
versão do KOReader, o dispositivo utilizado e os passos necessários para
reproduzi-lo.

------------------------------------------------------------------------

Pokémon e os nomes relacionados são marcas de seus respectivos
proprietários. PokéReader é um projeto independente, não oficial e não
afiliado à Nintendo, The Pokémon Company ou Game Freak.
