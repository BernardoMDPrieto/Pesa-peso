# Especificação — App de Registro de Treinos (Flutter)

- **Versão:** 0.1 (rascunho)
- **Data:** 15/12/2026
- **Status:** aguardando respostas às questões em aberto (seção 9)

---

## 1. Objetivo

Aplicativo mobile, desenvolvido em **Flutter**, para:

- cadastrar exercícios com mídia de execução (imagem, GIF ou vídeo);
- montar treinos (título + lista de exercícios);
- executar um treino com cronômetro, registrando cada série com carga e repetições;
- acompanhar a evolução de carga por exercício (gráfico);
- visualizar, por semana, os dias treinados e qual treino foi utilizado.

## 2. Convenções deste documento

- Tudo o que está descrito sem marcação foi **definido pelo solicitante**.
- Itens marcados com **[Qn]** dependem da resposta à questão *n* da seção 9 e **não devem ser implementados nem presumidos** até serem respondidos.
- Nenhum comportamento de "senso comum" foi adicionado: lacunas foram transformadas em perguntas.

### Glossário

| Termo | Significado |
|---|---|
| **Exercício** | Item da biblioteca do usuário (ex.: Supino reto), com nome, mídia e "atuações". |
| **Treino** | Modelo nomeado com uma lista de exercícios (ex.: "Treino A"). |
| **Sessão** | Uma execução real de um treino, com início, fim e séries registradas. |
| **Série (set)** | Um registro de carga × repetições de um exercício dentro de uma sessão (ex.: 10 kg × 11). |

## 3. Escopo

### 3.1 Definido

1. Tela de treinos (listar e criar treinos).
2. Tela de exercícios (listar e cadastrar exercícios com mídia, nome e atuações).
3. Tela de detalhe do exercício com gráfico de evolução de carga.
4. Tela de semanas com os dias treinados e o treino utilizado.
5. Tela de execução de treino com cronômetro e registro editável de séries.

### 3.2 Não definido (ver seção 9)

Login/conta, sincronização e backup [Q29], plataformas-alvo [Q28], navegação [Q30], idioma e tema [Q31], notificações [Q16].

## 4. Telas

### 4.1 Treinos (lista)

**Definido**
- Exibe os treinos criados pelo usuário.
- Permite criar um novo treino (→ 4.2).
- Permite selecionar um treino e iniciá-lo (→ 4.5).

**Pendente**
- Informações exibidas em cada item da lista [Q10].
- Editar e excluir treino, e efeito no histórico [Q9].

### 4.2 Criar / editar treino

**Definido**
- Campo **título**.
- **Lista de exercícios**, selecionados entre os exercícios cadastrados (4.3).
- **[Implementado, provisório — confirmar Q6, Q7, Q8 e Q9]**
  - O treino é só a lista: não tem séries, repetições nem carga planejadas.
  - Título e pelo menos um exercício são obrigatórios.
  - A ordem conta: entra na ordem em que o usuário marca e pode ser reordenada arrastando pela alça.
  - O mesmo exercício não se repete no treino.
  - A escolha é feita numa tela com a busca da biblioteca e marcação múltipla. Se o exercício não existir, ele é criado ali mesmo e já vem marcado.
  - O treino pode ser editado e excluído: pelo menu da lista ou pelo botão de excluir no formulário.
  - Ao sair com alterações não salvas, o app pede confirmação.
  - Um exercício excluído da biblioteca deixa de aparecer e de contar nos treinos.

**Pendente**
- Se cada exercício do treino tem séries/repetições/carga planejadas ou se é só a lista [Q6].
- Ordem e reordenação dos exercícios [Q7].
- Se o mesmo exercício pode aparecer mais de uma vez [Q8].
- Validações (título obrigatório, mínimo de exercícios): **não definidas**. Incluídas no [Q6].

### 4.3 Exercícios (biblioteca + cadastro)

**Definido**
- Lista os exercícios cadastrados.
- Cadastro de exercício com:
  - **mídia da execução**: imagem, GIF ou vídeo;
  - **nome** do exercício;
  - **atuações** do exercício.
- Ao tocar em um exercício, abre o detalhe com o gráfico (→ 4.4).
- **[Q1 respondido]** Cada exercício tem **nome** e **ativação** (músculos trabalhados, texto livre), obrigatórios, e **descrição** (como executar), opcional. Nome não pode repetir.
- **[Q2 respondido]** Mídia opcional, uma por exercício: foto (câmera ou galeria), GIF (galeria) ou vídeo (câmera ou galeria). Para não lotar a memória do aparelho, os limites seguem o catálogo (GIFs de 180×180 px, ~94 KB): foto reduzida a 480 px em JPEG (até 300 KB); GIF reduzido a 360 px e 60 quadros (até 1 MB; arquivo de entrada até 10 MB); vídeo de até 15 s e 20 MB, sem recompressão. Arquivos trocados, removidos ou não salvos são apagados.
- **[Q3 respondido]** O app vem com o catálogo do exercises-dataset (1.324 exercícios, nomes, ativação e descrição em inglês, com GIF de cada execução; mídia © Gym visual — https://gymvisual.com/, crédito exibido no app). O catálogo é gerado por `tool/build_exercise_catalog.dart`. A lista é customizável: o usuário cria, edita e exclui (inclusive os do catálogo).
- Por enquanto, tocar num exercício abre um detalhe com mídia, ativação e descrição; o gráfico (4.4) entra quando houver sessões.
- **Músculos trabalhados (mapa do corpo):** cada exercício tem a demarcação dos músculos que atinge, num mapa do corpo (frente e costas) do pacote `muscle_selector`, com 18 grupos:
  - pescoço, trapézio, ombros, peitoral;
  - bíceps, tríceps, antebraços;
  - abdômen, oblíquos;
  - costas (parte alta), dorsais, lombar;
  - glúteos, abdutores, adutores;
  - quadríceps, posteriores da coxa, panturrilhas.

  No cadastro, o usuário marca tocando no mapa ou nos nomes; é opcional. O detalhe do exercício mostra o mapa. No catálogo, os grupos vêm dos músculos-alvo e secundários do dataset; músculos que o mapa não tem, como flexores do quadril e serrátil, ficam só no texto de ativação.
- A biblioteca é pesquisável por nome ou ativação (sem diferenciar acentos). Na tela de criar treino (4.2), o usuário pesquisa nessa lista e, se não achar, cria o exercício ali mesmo.

**Pendente**
- Significado e formato do campo "atuações" [Q1].
- Regras da mídia: obrigatoriedade, quantidade, origem e limites [Q2].
- Exercícios pré-cadastrados ou biblioteca vazia [Q3].
- Tipos de exercício (carga, peso corporal, cardio) [Q4].
- Editar e excluir exercício que já tem histórico [Q5].

### 4.4 Detalhe do exercício — gráfico de evolução de carga

**Definido**
- Exibe um gráfico de evolução de carga do exercício selecionado.
- A fonte de dados são as séries registradas nas sessões (4.5).
- **[Implementado, provisório — confirmar Q21, Q22 e Q23]** Seção "Evolução" no detalhe do exercício, logo abaixo da mídia:
  - **Destaques (todo o histórico):** recorde de carga (série mais pesada, com repetições e data; sem carga, recorde de repetições), último treino e em quantos treinos o exercício foi feito.
  - **Filtro de período:** 1M, 3M, 6M, 1A ou Tudo. Vale para o gráfico e o histórico.
  - **Métricas, uma por vez:**
    - Carga: maior carga da sessão.
    - 1RM estimado: fórmula de Epley, carga × (1 + reps/30).
    - Volume: soma de carga × reps.
    - Reps: mais repetições numa série.

    Abre em Carga, ou em Reps se o exercício nunca teve carga.
  - **Gráfico:**
    - Linha por data, com o espaçamento proporcional ao tempo.
    - Variação no período, por exemplo "+10 kg desde 10 de ago.".
    - Rótulo no último valor e no maior.
    - Tocar ou arrastar mostra o valor e a data do treino.
  - **Histórico:** lista do mais recente ao mais antigo, com data, treino, séries e o valor da métrica. Todo número do gráfico aparece também nesta lista.
  - Sem treinos com o exercício, um aviso explica como a evolução aparece.

**Pendente**
- Métrica plotada [Q21].
- Eixo X e filtros de período [Q22].
- Conteúdo adicional da tela (mídia, histórico em lista, recordes) [Q23].

### 4.5 Execução de treino (sessão ativa)

**Definido**
- O usuário seleciona um treino pronto e o inicia.
- Um **cronômetro** conta o tempo desde o início até a finalização do treino.
- Para cada exercício, o usuário vai marcando as séries conforme as faz, informando **carga** e **repetições**.
- A quantidade de séries é livre, e cada série tem valores próprios. Exemplo: 1ª série 10 kg × 11, 2ª série 15 kg × 8, e assim por diante.
- Enquanto a sessão estiver ativa, **tudo pode ser modificado** (carga, repetições e séries já registradas).
- Ao finalizar, a sessão é salva com início, fim e séries.
- **[Implementado, provisório — confirmar Q11, Q12, Q14, Q18 e Q20]**
  - Exercícios em lista vertical; cada um com uma lista de séries (carga em kg + repetições), começando com 1 e com quantas mais o usuário adicionar ("Adicionar série" repete os valores da anterior). Cada série pode ser removida.
  - Cada série é marcada como feita (✓); só as feitas são salvas. Marcar exige repetições (1–999); carga vazia vale 0 kg (peso do corpo), aceita vírgula ou ponto (ex.: 22,5).
  - Séries já feitas continuam editáveis até finalizar.
  - Ao iniciar, cada exercício sugere as séries da última sessão em que foi feito (valores preenchidos, ainda não marcados); sem histórico, começa com 1 série vazia.
  - Cronômetro sem pausa, calculado pela hora de início.
  - Finalizar pede confirmação (mostra séries feitas, tempo e quantas não marcadas serão descartadas). Sem séries feitas, oferece descartar o treino. Voltar pede confirmação e descarta.
  - O título do treino é copiado para a sessão, para o histórico não mudar se o treino for renomeado ou excluído.
- **Músculos treinados:** no topo da tela, um mapa do corpo começa vazio. A cada série concluída (✓), os músculos do exercício são preenchidos, com a contagem de séries por músculo (ex.: "Peitoral · 3 séries"). Desmarcar a série desfaz o preenchimento.

**Pendente**
- O que significa "marcar o set" (checkbox de um set planejado ou registro direto) [Q11].
- Pré-preenchimento com valores da última sessão [Q12].
- Adicionar, remover ou pular exercícios durante a sessão [Q13].
- Pausa do cronômetro [Q14].
- Timer de descanso [Q15].
- Comportamento com o app fechado ou em segundo plano [Q16].
- Sessões simultâneas [Q17].
- Finalização, descarte, edição posterior e sessões esquecidas abertas [Q18].
- Tipos de série, RPE e observações [Q19].
- Unidade e precisão da carga [Q20].

### 4.6 Semanas (dias treinados)

**Definido**
- Exibe as semanas em que o usuário treinou.
- Para cada dia treinado, informa o **dia da semana** e **qual treino (lista de exercícios)** foi utilizado.
- **[Implementado, provisório — confirmar Q24 a Q27]** Aba "Calendário":
  - Os dias são preenchidos automaticamente pelas sessões finalizadas.
  - A semana vai de segunda a domingo e abre na semana atual. As setas navegam entre as semanas, sem ir para semanas futuras, e "Hoje" volta para a semana atual.
  - No topo, os 7 dias lado a lado: o dia treinado fica preenchido, hoje fica contornado, e cada treino a mais no mesmo dia aparece como um ponto.
  - Abaixo, cada dia com os treinos feitos (título, horário, duração e número de séries) ou "Sem treino".
  - Tocar num treino abre o detalhe da sessão: data, horário, duração, músculos treinados e as séries de cada exercício.

**Pendente**
- Origem dos dados: automática pelas sessões ou marcação manual [Q24].
- Mais de um treino no mesmo dia [Q25].
- Formato de exibição e interação ao tocar em um dia [Q26].
- Primeiro dia da semana [Q27].

### 4.7 Navegação entre telas

Não definida [Q30].

## 5. Regras de negócio (definidas)

| ID | Regra |
|---|---|
| RN01 | Um treino é composto por um título e uma lista de exercícios cadastrados. |
| RN02 | Um exercício possui nome, mídia de execução (imagem, GIF ou vídeo) e atuações. |
| RN03 | Uma sessão começa quando o usuário inicia um treino. O cronômetro conta do início até a finalização. |
| RN04 | Durante uma sessão ativa, o usuário registra séries com carga e repetições, em quantidade livre e com valores independentes por série. |
| RN05 | Séries podem ser modificadas enquanto a sessão estiver ativa. |
| RN06 | O gráfico de evolução de um exercício é gerado a partir das séries registradas nas sessões. |
| RN07 | A tela de semanas exibe, por dia treinado, o dia da semana e o treino utilizado. |

## 6. Modelo de dados (preliminar)

Contém apenas o que os requisitos definidos exigem. Os campos marcados com [Qn] podem mudar.

### Exercicio
| Campo | Tipo | Observação |
|---|---|---|
| id | inteiro / UUID | |
| nome | texto | |
| midia_tipo | enum: imagem, gif, video | [Q2] |
| midia_caminho | texto | origem e armazenamento [Q2] |
| atuacoes | a definir | formato [Q1] |
| tipo | a definir | [Q4] |

### Treino
| Campo | Tipo | Observação |
|---|---|---|
| id | inteiro / UUID | |
| titulo | texto | |

### TreinoExercicio (exercícios de um treino)
| Campo | Tipo | Observação |
|---|---|---|
| treino_id | FK → Treino | |
| exercicio_id | FK → Exercicio | |
| ordem | inteiro | [Q7] |
| valores planejados | a definir | só se [Q6] confirmar |

### Sessao
| Campo | Tipo | Observação |
|---|---|---|
| id | inteiro / UUID | |
| treino_id | FK → Treino | efeito da exclusão do treino [Q9] |
| iniciada_em | data/hora | |
| finalizada_em | data/hora (nulo se ativa) | |
| status | enum | ativa, finalizada; outros estados [Q18] |
| tempo pausado | a definir | só se [Q14] confirmar |

### Serie
| Campo | Tipo | Observação |
|---|---|---|
| id | inteiro / UUID | |
| sessao_id | FK → Sessao | |
| exercicio_id | FK → Exercicio | |
| ordem | inteiro | |
| carga | decimal | unidade e precisão [Q20] |
| repeticoes | inteiro | |
| concluida | booleano | só se [Q11] indicar set planejado + checkbox |
| tipo / rpe / obs | a definir | [Q19] |

A forma de marcar um dia na tela de semanas depende do [Q24]. Se a marcação for manual, será necessária uma entidade adicional.

## 7. Requisitos não funcionais

| Item | Situação |
|---|---|
| Framework | **Flutter** (definido) |
| Plataformas | [Q28] |
| Persistência, conta e sincronização | **[Q29 respondido em parte]** dados salvos só no aparelho (SQLite via Drift); sem conta, sincronização ou backup por enquanto. Exportação ainda em aberto. |
| Funcionamento offline | **Totalmente offline** (nada usa internet) |
| Idioma e tema | [Q31] |
| Sessão em segundo plano | [Q16] |

## 8. Stack técnica

Parcialmente decidida [Q32]. **Adotados:** Drift (SQLite) como banco local; image_picker, video_player e path_provider para mídia; muscle_selector para o mapa do corpo. Os demais itens seguem como sugestão.

**Banco local (`lib/data/database/app_database.dart`):**
- **O que fica no banco:** guarda só o que é do usuário: exercícios criados, exercícios do catálogo editados ou excluídos, treinos (com a ordem dos exercícios) e sessões com as séries.
- **O catálogo não vai para o banco:** ele continua vindo dos assets, e as alterações do usuário são aplicadas por cima ao abrir o app.
- **Caminhos das mídias:** os caminhos das mídias do usuário são gravados relativos à pasta do app.
- **Gravação:** as telas leem os dados da memória, e cada mudança é gravada no banco em seguida, na ordem em que aconteceu.
- **Código gerado:** depois de mudar as tabelas, rode `dart run build_runner build` para gerar `app_database.g.dart`. Mudanças de esquema exigem subir o `schemaVersion` e escrever a migração.

| Necessidade | Sugestão |
|---|---|
| Banco local | Drift (SQLite) — **adotado** |
| Gerência de estado | Riverpod |
| Gráficos | fl_chart |
| Seleção de mídia | image_picker |
| Reprodução de vídeo | video_player |
| Arquivos de mídia | cópia para o diretório do app (path_provider) |

## 9. Questões em aberto

Responda pelo número (ex.: "Q1: músculos trabalhados, lista fixa").

### Exercícios
- **Q1.** O que significa **"atuações"** do exercício? Músculos trabalhados (principal/secundários)? Instruções de execução em texto? Outra coisa? É texto livre ou escolha de uma lista fixa?
- **Q2.** Mídia: é obrigatória? Uma única mídia ou várias por exercício? Vem da galeria, da câmera, de um link (YouTube/URL) ou de todas essas fontes? Há limite de tamanho ou duração para vídeo?
- **Q3.** O app já vem com exercícios cadastrados ou começa vazio?
- **Q4.** Todos os exercícios são carga × repetições? Como registrar exercícios com peso corporal (ex.: barra fixa), carga zero ou cardio (tempo/distância)?
- **Q5.** É permitido editar ou excluir um exercício que já tem histórico ou está em algum treino? Se sim, o que acontece com o histórico e com os treinos?

### Treinos
- **Q6.** Cada exercício dentro do treino tem séries, repetições ou carga planejadas, ou o treino é só a lista de exercícios? O título é obrigatório? Existe um mínimo de exercícios?
- **Q7.** A ordem dos exercícios no treino é relevante? O usuário pode reordená-los?
- **Q8.** O mesmo exercício pode aparecer mais de uma vez no mesmo treino?
- **Q9.** É permitido editar ou excluir um treino que já tem sessões realizadas? O histórico deve ser mantido?
- **Q10.** O que cada item da lista de treinos deve mostrar (ex.: quantidade de exercícios, data da última execução)?

### Execução do treino
- **Q11.** "Marcar o set": o treino tem sets planejados que o usuário marca como feitos (checkbox), ou cada registro de carga × repetições já é o set feito?
- **Q12.** Ao iniciar, os campos de carga e repetições vêm pré-preenchidos com os valores da última sessão daquele exercício, ou vêm vazios?
- **Q13.** Durante a sessão é possível adicionar exercícios que não estão no treino, remover ou pular exercícios e mudar a ordem? Essas mudanças alteram o treino original ou valem só para a sessão?
- **Q14.** O cronômetro pode ser pausado?
- **Q15.** Deve haver timer de descanso entre séries? Se sim, com tempo configurável?
- **Q16.** Se o app for fechado, minimizado ou o celular bloquear, a sessão continua e é retomada ao reabrir? Deve haver uma notificação mostrando o treino em andamento?
- **Q17.** Pode existir mais de uma sessão ativa ao mesmo tempo?
- **Q18.** Ao finalizar: precisa de confirmação? É possível descartar ou cancelar uma sessão sem salvar? Uma sessão finalizada pode ser editada depois (ex.: corrigir carga)? O que fazer com uma sessão esquecida aberta por horas?
- **Q19.** Existem tipos de série (aquecimento, drop set, até a falha)? Deve haver campo de RPE ou observação por série ou por sessão?
- **Q20.** Unidade da carga: só kg, ou kg e lb? Aceita decimais (ex.: 2,5 / 1,25)? A carga informada é o total ou por lado/por halter?

### Gráfico de evolução
- **Q21.** Qual métrica o gráfico mostra: maior carga da sessão, 1RM estimado, volume total (séries × reps × carga) ou outra? Uma só ou várias selecionáveis?
- **Q22.** O eixo X é por data ou por sessão? Há filtro de período (ex.: 1 mês, 3 meses, tudo)?
- **Q23.** Além do gráfico, a tela mostra a mídia do exercício, o histórico em lista ou os recordes pessoais?

### Semanas
- **Q24.** Os dias treinados são preenchidos **automaticamente** a partir das sessões finalizadas, ou o usuário **marca manualmente** (inclusive planejando dias futuros)?
- **Q25.** Pode haver mais de um treino no mesmo dia?
- **Q26.** Qual formato de exibição: lista semana a semana com navegação, calendário mensal ou outro? Tocar em um dia abre o detalhe da sessão?
- **Q27.** A semana começa no domingo ou na segunda?

### Geral
- **Q28.** Plataformas-alvo: Android, iOS ou ambos? Há versão mínima de sistema?
- **Q29.** Os dados ficam só no aparelho ou haverá conta/login com sincronização e backup? Deve haver exportação de dados (ex.: CSV)?
- **Q30.** Como é a navegação (ex.: barra inferior)? Quais abas existem e qual tela abre por padrão?
- **Q31.** Idioma (somente pt-BR?) e tema (claro, escuro ou ambos)?
- **Q32.** A stack técnica sugerida na seção 8 é aceitável, ou você já tem preferências (banco, gerência de estado, biblioteca de gráficos)?
