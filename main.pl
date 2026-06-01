:- use_module(library(clpfd)).

% estrutura básica 
%letra maiscula variavel
%letra minuscula atomo , funcao

%Se é verdade tem que funcionar

cria_tabuleiro(Tamanho , Tabuleiro):- %sera verdade se
    length(Tabuleiro,Tamanho) % O Prolog, brilhantemente, cria uma lista vazia com 8 posições para satisfazer a regra., % and 
    maplist(cria_linha(Tamanho),Tabuleiro).
    
cria_linha(Tamanho , Linha) :- %sera verdade se
    length(Linha , Tamanho). % o tamnho da linha deve ser o de tamanho
    
%em Prolog, os índices começam em 1, e não em 0.

celula(Tabuleiro , L , C , Valor) :- %sera verdade se

    nth1(L , Tabuleiro , Linha), %Serve para acessar um elemento específico dentro de uma lista com base no seu índice.
    nth1(C, Linha , Valor).%"Pegue o elemento na posição L do Tabuleiro e chame de Linha"
    
%Formato: celula_preta(Linha, Coluna, Direcao).
% Direções: cima, baixo, esquerda, direita, vazia.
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

% 2. DICAS (NÚMEROS AZUIS)
% Formato: dica(Linha, Coluna, Valor).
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

% 3. SALAS (QUARTOS DELIMITADOS)
% Formato: sala(ID_da_Sala, [(L, C), (L, C)...]).
% Mapeadas acompanhando as linhas grossas da imagem.
sala(1,  [(1,1), (1,2),]).  
sala(2,  [(1,3), (2,2),(2,3),(3,3),]).
sala(3,  [(2,4), (3,4),(3,5),]).
sala(4,  [(1,5), (2,5),(2,6),]).
sala(5,  [(1,7), (2,7),(3,7),(2,8),]).
sala(6,  [(3,1), (3,2),]).
sala(7,  [(4,3), (4,4),]).
sala(8,  [(3,6), (4,6),(5,6), (5,5),(5,4),]).
sala(9,  [(3,8), (4,8),(5,8),]).
sala(10, [(4,2), (5,2),]).
sala(11, [(4,7), (5,7),]).
sala(12, [(5,1), (6,1),]).
sala(13, [(6,5), (7,5),]).
sala(14, [(6,6), (7,6),]).
sala(15, [(6,2), (6,3),(7,3),]).
sala(16, [(7,1), (8,1),(8,2),]).
sala(17, [(6,7), (6,8),(7,8),(8,8),]).
sala(18, [(8,4), (8,5),(8,6),(8,7),]).

%regas de preenchimento

%Para toda dica que você achar, vá lá e defina o valor da celula no tabuleiro".
%1. A Busca: dica(L, C, Valor)
%Como L, C e Valor começam com letras maiúsculas, o Prolog entende que são variáveis vazias. Ele vai olhar para todos os fatos dica que você digitou no código e vai "pescar" o primeiro.

%Exemplo: Ele acha dica(1, 2, 2). e automaticamente diz: "Beleza, L vira 1, C vira 2 e Valor vira 2".
prenche_dicas(Tabuleiro) :-
    forall(dica(L,C, Valor) , celula(Tabuleiro,L ,C ,Valor))

%busca , acao
aplica_regras_salas(Tabuleiro) :-
    forall(sala(_ID,Coordenadas), restringe_sala(Tabuleiro,Coordenadas)).
    
restringe_sala(Tabuleiro,Coordenadas) :-
    length(Coordenadas, N),
    %O que faz: Olha para a lista de Coordenadas (ex: a Sala 6 tem 2 coordenadas) e guarda o valor do tamanho na variável N (Neste caso, N vira 2).
    
    %pega a variavel do Tabuleiro
    maplist(extrai_valor(Tabuleiro) , Coordenadas , ValoresDaSala),
    %É o equivalente ao nosso loop for no Python. Ele pega as Coordenadas da sala, vai lá no Tabuleiro gigante, recorta só as variáveis que pertencem àquela sala e guarda tudo numa nova sub-lista chamada ValoresDaSala.
    
    %diz que os valores devem estar entre 1 e N
    ValoresDaSala ins 1..N,
    %Diz que todos os valores dentro da sala devem ser diferentes 
    all_different(ValoresDaSala).
    
extrai_valor(Tabuleiro, (L,C) , Valor) :-
    celula(Tabuleiro, L, C , Valor).
    
aplica_regras_adjacencia(Tabuleiro) :- 

    forall(
    %como um range(1, 9) no Python
        (between(1,8, L), between(1,8,C)),
        aplica_diferenca_vizinhos(Tabuleiro, L , C)
    ).
    
aplica_diferenca_vizinhos(Tabuleiro , L , C) :-
    % % Se a célula atual for preta, não fazemos comparações matemáticas (ignora) 
    ( celula_preta(L,C, _) ->
        true
    ;
    % SENÃO (é branca), pegamos o valor numérico dela
        celula(Tabueleiro,L,C,ValorAtual),
        
    % 1. Compara com o vizinho da DIREITA (se existir e não for preto)
        ( (C_Prox is C + 1, C_Prox =< 8, \+ celula_preta(L, C_Prox, _)) ->
            celula(Tabuleiro, L, C_Prox, VizinhoDireita),
            ValorAtual #\= VizinhoDireita
        ; 
            true % Se for borda ou célula preta, segue a vida
        ),
        
        % 2. Compara com o vizinho de BAIXO (se existir e não for preto)
        ( (L_Prox is L + 1, L_Prox =< 8, \+ celula_preta(L_Prox, C, _)) ->
            celula(Tabuleiro, L_Prox, C, VizinhoBaixo),
            ValorAtual #\= VizinhoBaixo
        ; 
            true % Se for borda ou célula preta, segue a vida
        )
    ).
    
% FALTA RESOLVER A QUESTAO DAS SETAS A regra do Makaro diz que a célula preta com uma seta deve apontar para o número que é estritamente maior do que todos os outros vizinhos (brancos) dessa mesma célula preta.

% COMANDO DE EXECUTAR No Prolog, aplicar as regras (como fizemos até agora) não preenche o tabuleiro. As regras apenas definem os "limites" (domínios) de cada variável. Quem faz a força bruta inteligente para preencher os números é um comando da biblioteca clpfd chamado label.
    
