:- use_module(library(clpfd)).

% ==============================================================================
% 1. ESTRUTURA BÁSICA E CRIAÇÃO DO TABULEIRO
% ==============================================================================

% Cria uma lista de tamanho 'Tamanho' onde cada elemento é uma linha (outra lista).
cria_tabuleiro(Tamanho, Tabuleiro) :- 
    length(Tabuleiro, Tamanho), 
    % O maplist aplica o predicado 'cria_linha' com o parâmetro 'Tamanho' 
    % a cada uma das linhas contidas na lista principal 'Tabuleiro'.
    maplist(cria_linha(Tamanho), Tabuleiro).
    
% Cria uma linha individual com o comprimento especificado.
cria_linha(Tamanho, Linha) :- 
    length(Linha, Tamanho),
    % O operador 'ins' define o domínio numérico de todas as variáveis da lista.
    % Aqui, cada célula pode assumir valores de 0 até o tamanho máximo da matriz.
    % O valor 0 é reservado exclusivamente para representar as células pretas.
    Linha ins 0..Tamanho.
    
% Um utilitário de navegação baseado em índices 1 (indexado em 1, não em 0).
% Busca uma célula específica utilizando coordenadas bidimensionais.
celula(Tabuleiro, L, C, Valor) :- 
    nth1(L, Tabuleiro, Linha), % Extrai a lista correspondente à Linha L do Tabuleiro.
    nth1(C, Linha, Valor).     % Extrai o elemento na posição C daquela Linha.

% ==============================================================================
% 2. DADOS DO ENIGMA (BASE DE CONHECIMENTO FIXA)
% ==============================================================================

% Fatos que definem onde estão os blocos pretos (obstáculos) e para onde apontam.
celula_preta(1, 4, esquerda).
celula_preta(1, 6, esquerda).
celula_preta(1, 8, baixo).
celula_preta(2, 1, vazia).
celula_preta(4, 1, vazia).
celula_preta(4, 5, cima).
celula_preta(5, 3, vazia).
celula_preta(6, 4, vazia).
celula_preta(7, 2, vazia).
celula_preta(7, 4, baixo).
celula_preta(7, 7, cima).
celula_preta(8, 3, direita).

% Fatos que representam as pistas numéricas (números azuis pré-fixados no tabuleiro).
dica(1, 2, 2).
dica(2, 7, 4).
dica(3, 3, 3).
dica(3, 6, 2).
dica(3, 8, 1).
dica(4, 2, 1).
dica(5, 1, 1).
dica(6, 2, 3).
dica(6, 6, 1).
dica(6, 7, 4).
dica(7, 1, 3).
dica(7, 3, 1).
dica(8, 1, 2).
dica(8, 5, 3).
dica(8, 6, 1).
dica(8, 8, 1).

% Agrupamento de células que formam blocos (quartos delimitados) no tabuleiro.
% Cada sala possui regras de tamanho e exclusão de repetição de elementos.
sala(1,  [(1,1), (1,2)]).  
sala(2,  [(1,3), (2,2),(2,3),(3,3)]).
sala(3,  [(2,4), (3,4),(3,5)]).
sala(4,  [(1,5), (2,5),(2,6)]).
sala(5,  [(1,7), (2,7),(3,7),(2,8)]).
sala(6,  [(3,1), (3,2)]).
sala(7,  [(4,3), (4,4)]).
sala(8,  [(3,6), (4,6),(5,6), (5,5),(5,4)]).
sala(9,  [(3,8), (4,8),(5,8)]).
sala(10, [(4,2), (5,2)]).
sala(11, [(4,7), (5,7)]).
sala(12, [(5,1), (6,1)]).
sala(13, [(6,5), (7,5)]).
sala(14, [(6,6), (7,6)]).
sala(15, [(6,2), (6,3),(7,3)]).
sala(16, [(7,1), (8,1),(8,2)]).
sala(17, [(6,7), (6,8),(7,8),(8,8)]).
sala(18, [(8,4), (8,5),(8,6),(8,7)]).

% ==============================================================================
% 3. REGRAS DE RESTRIÇÃO E LÓGICA DO QUEBRA-CABEÇA
% ==============================================================================

% Varre todas as ocorrências de celula_preta/3 na base de dados e força
% que a variável unificada àquela coordenada no Tabuleiro assuma o valor fixo 0.
preenche_celulas_pretas(Tabuleiro) :-
    forall(celula_preta(L, C, _), celula(Tabuleiro, L, C, 0)).

% Encontra todas as dicas cadastradas e delega a aplicação delas para a matriz.
prenche_dicas(Tabuleiro) :-
    % findall/3 coleta todas as estruturas dica(L,C,V) e as armazena na lista 'Dicas'.
    findall(dica(L, C, V), dica(L, C, V), Dicas),
    aplica_dicas(Tabuleiro, Dicas).

% Caso base: Uma lista vazia de dicas não precisa de processamento.
aplica_dicas(_, []).
% Caso recursivo: Retira a primeira dica da lista, unifica seu valor com a célula
% correspondente e processa o restante da lista recursivamente.
aplica_dicas(Tabuleiro, [dica(L, C, Valor) | Resto]) :-
    celula(Tabuleiro, L, C, Valor),
    aplica_dicas(Tabuleiro, Resto).

% Coleta todas as listas de coordenadas das salas e aplica as restrições a cada uma.
aplica_regras_salas(Tabuleiro) :-
    % O caractere '_' ignora o ID numérico da sala, importando apenas as Coordenadas.
    findall(Coords, sala(_, Coords), TodasSalas),
    % Executa o predicado 'restringe_sala' para cada grupo de coordenadas encontrado.
    maplist(restringe_sala(Tabuleiro), TodasSalas).
    
% Aplica as regras matemáticas específicas para uma região (sala).
restringe_sala(Tabuleiro, Coordenadas) :-
    length(Coordenadas, N), % N recebe o número total de células que compõem a sala.
    % Mapeia as tuplas (L,C) para obter uma lista pura contendo apenas as Variáveis/Valores.
    maplist(extrai_valor(Tabuleiro), Coordenadas, ValoresDaSala),
    % Define o domínio numérico daquela sala específica de 1 até N.
    % Isso impede o valor 0 (célula preta) de residir dentro destas salas.
    ValoresDaSala ins 1..N,
    % All_distinct garante que nenhum número se repita dentro da mesma sala.
    all_distinct(ValoresDaSala).
    
% Auxiliar para converter o formato de tupla (Linha, Coluna) no valor real da célula.
extrai_valor(Tabuleiro, (L,C), Valor) :-
    celula(Tabuleiro, L, C, Valor).
    
% Dispara a varredura (loop) pela matriz para impor as regras de vizinhança.
aplica_regras_adjacencia(Tabuleiro) :-
    loop_adjacencia(Tabuleiro, 1, 1). % Inicia na coordenada (Linha 1, Coluna 1).

% Caso de parada da Linha: Se o índice ultrapassar 8, a varredura do tabuleiro acabou.
loop_adjacencia(Tabuleiro, L, _) :-
    L > 8, !. 
% Quebra de Linha: Se o índice da Coluna passar de 8, pula para a próxima linha e reseta a coluna para 1.
loop_adjacencia(Tabuleiro, L, C) :-
    C > 8, !, 
    ProxL is L + 1, 
    loop_adjacencia(Tabuleiro, ProxL, 1). 
% Caso de Processamento: Aplica a lógica de diferença na célula atual e avança para a próxima coluna.
loop_adjacencia(Tabuleiro, L, C) :-
    aplica_diferenca_vizinhos(Tabuleiro, L, C),
    ProxC is C + 1,
    loop_adjacencia(Tabuleiro, L, ProxC).
    
% Aplica a regra de restrição de adjacência ortogonal (células vizinhas brancas não podem ter valores iguais).
aplica_diferenca_vizinhos(Tabuleiro, L, C) :-
    % Se a célula atual for reconhecida como preta, pula a verificação (retorna True).
    ( celula_preta(L, C, _) ->
        true
    ;
        % Caso seja uma célula comum, recupera seu valor.
        celula(Tabuleiro, L, C, ValorAtual),
        
        % --- Verificação do Vizinho da Direita ---
        % Se a próxima coluna estiver dentro do limite (<=8) E não for uma célula preta...
        ( (C_Prox is C + 1, C_Prox =< 8, \+ celula_preta(L, C_Prox, _)) ->
            celula(Tabuleiro, L, C_Prox, VizinhoDireita),
            % Aplica a restrição CLP(FD) '#\=' (Diferente). O Prolog proibirá o casamento de valores iguais.
            ValorAtual #\= VizinhoDireita
        ; 
            true % Se falhar na condição, ignora (ex: borda do tabuleiro ou vizinho preto).
        ),
        
        % --- Verificação do Vizinho de Baixo ---
        % Se a próxima linha estiver dentro do limite (<=8) E não for uma célula preta...
        ( (L_Prox is L + 1, L_Prox =< 8, \+ celula_preta(L_Prox, C, _)) ->
            celula(Tabuleiro, L_Prox, C, VizinhoBaixo),
            % Aplica a restrição de que o valor atual deve ser diferente do vizinho de baixo.
            ValorAtual #\= VizinhoBaixo
        ; 
            true % Se for borda inferior ou vizinho for preto, não faz nada.
        )
    ).

% ==============================================================================
% 4. PREDICADO PRINCIPAL DE RESOLUÇÃO
% ==============================================================================

% Ponto de entrada para executar o programa. 
% Retorna o Tabuleiro completamente preenchido respeitando todas as regras aplicadas.
resolver(Tabuleiro) :-
    cria_tabuleiro(8, Tabuleiro),          % Passo 1: Aloca a matriz 8x8 na memória.
    preenche_celulas_pretas(Tabuleiro),   % Passo 2: Fixa o valor 0 nas posições das paredes/pretas.
    prenche_dicas(Tabuleiro),              % Passo 3: Insere os números estáticos conhecidos.
    aplica_regras_salas(Tabuleiro),         % Passo 4: Conecta as restrições de escopo e distinção por salas.
    aplica_regras_adjacencia(Tabuleiro),    % Passo 5: Amarra as restrições de vizinhos ortogonais diferentes.
    
    % Até o passo 5, nenhum número foi adivinhado por força bruta. O motor do CLP(FD) apenas
    % reduziu drasticamente as possibilidades de cada variável com base nas equações de restrição.
    
    term_variables(Tabuleiro, Variaveis),  % Coleta todas as variáveis não resolvidas da matriz em uma lista linear.
    label(Variaveis).                      % Ativa o algoritmo de atribuição e busca (backtracking) para preencher
                                           % as lacunas restantes de forma eficiente e válida.
