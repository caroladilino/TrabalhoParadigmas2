:- use_module(library(clpfd)).

% ==========================================
% 1. ESTRUTURA BÁSICA E CRIAÇÃO DO TABULEIRO
% ==========================================
cria_tabuleiro(Tamanho, Tabuleiro) :- 
    length(Tabuleiro, Tamanho), 
    maplist(cria_linha(Tamanho), Tabuleiro).
    
cria_linha(Tamanho, Linha) :- 
    length(Linha, Tamanho),
    Linha ins 0..Tamanho. % O valor 0 será usado para as células pretas
    
celula(Tabuleiro, L, C, Valor) :- 
    nth1(L, Tabuleiro, Linha), 
    nth1(C, Linha, Valor).

% ==========================================
% 2. DADOS DO ENIGMA (Células Pretas, Dicas, Salas)
% ==========================================

% Formato: celula_preta(Linha, Coluna, Direcao).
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

% Dicas (Números Azuis)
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

% Salas (Quartos Delimitados)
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

% ==========================================
% 3. REGRAS DE RESTRIÇÃO E LÓGICA
% ==========================================

% Força todas as células pretas conhecidas a assumirem o valor 0
preenche_celulas_pretas(Tabuleiro) :-
    forall(celula_preta(L, C, _), celula(Tabuleiro, L, C, 0)).

prenche_dicas(Tabuleiro) :-
    findall(dica(L, C, V), dica(L, C, V), Dicas),
    aplica_dicas(Tabuleiro, Dicas).

aplica_dicas(_, []).
aplica_dicas(Tabuleiro, [dica(L, C, Valor) | Resto]) :-
    celula(Tabuleiro, L, C, Valor),
    aplica_dicas(Tabuleiro, Resto).

aplica_regras_salas(Tabuleiro) :-
    findall(Coords, sala(_, Coords), TodasSalas),
    maplist(restringe_sala(Tabuleiro), TodasSalas).
    
restringe_sala(Tabuleiro, Coordenadas) :-
    length(Coordenadas, N),
    maplist(extrai_valor(Tabuleiro), Coordenadas, ValoresDaSala),
    % Garante que os valores válidos da sala desconsiderem o 0 (célula preta) se ela existir na sala
    ValoresDaSala ins 1..N,
    all_distinct(ValoresDaSala).
    
extrai_valor(Tabuleiro, (L,C), Valor) :-
    celula(Tabuleiro, L, C, Valor).
    
aplica_regras_adjacencia(Tabuleiro) :-
    loop_adjacencia(Tabuleiro, 1, 1).

loop_adjacencia(Tabuleiro, L, _) :-
    L > 8, !. 
loop_adjacencia(Tabuleiro, L, C) :-
    C > 8, !, 
    ProxL is L + 1, 
    loop_adjacencia(Tabuleiro, ProxL, 1). 
loop_adjacencia(Tabuleiro, L, C) :-
    aplica_diferenca_vizinhos(Tabuleiro, L, C),
    ProxC is C + 1,
    loop_adjacencia(Tabuleiro, L, ProxC).
    
aplica_diferenca_vizinhos(Tabuleiro, L, C) :-
    ( celula_preta(L, C, _) ->
        true
    ;
        celula(Tabuleiro, L, C, ValorAtual),
        
        ( (C_Prox is C + 1, C_Prox =< 8, \+ celula_preta(L, C_Prox, _)) ->
            celula(Tabuleiro, L, C_Prox, VizinhoDireita),
            ValorAtual #\= VizinhoDireita
        ; 
            true 
        ),
        
        ( (L_Prox is L + 1, L_Prox =< 8, \+ celula_preta(L_Prox, C, _)) ->
            celula(Tabuleiro, L_Prox, C, VizinhoBaixo),
            ValorAtual #\= VizinhoBaixo
        ; 
            true 
        )
    ).

% ==========================================
% 4. PREDICADO PRINCIPAL DE RESOLUÇÃO
% ==========================================
resolver(Tabuleiro) :-
    cria_tabuleiro(8, Tabuleiro),
    preenche_celulas_pretas(Tabuleiro), % Define as células pretas como 0 primeiro
    prenche_dicas(Tabuleiro),            % Aplica os números fixos conhecidos
    aplica_regras_salas(Tabuleiro),       % Restringe o tamanho e repetição nas salas
    aplica_regras_adjacencia(Tabuleiro),  % Vizinhos brancos ortogonais mudam de valor
    
    term_variables(Tabuleiro, Variaveis),
    label(Variaveis).