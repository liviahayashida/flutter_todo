# Material Teórico: Notificações e Persistência de Dados em Aplicativos Móveis

## Guia Completo sem Código - Apenas Conceitos

---

## ÍNDICE DO MATERIAL

### PARTE 1: NOTIFICAÇÕES (Slides 1-10)
- Slides 1-7: Conceitos gerais (Local vs Push, como funcionam, comparações)
- **Slide 8: IMPLEMENTAÇÃO NO PROJETO - Notificações Locais** ⭐
- Slide 10: Permissões e Privacidade

### PARTE 2: PERSISTÊNCIA DE DADOS (Slides 11-19)
- **Slide 9: IMPLEMENTAÇÃO NO PROJETO - Persistência de Dados** ⭐
- Slides 11-14: Conceitos gerais (O que é, tipos, métodos)
- Slides 15-19: SQLite em detalhes

### PARTE 3: ARQUITETURA DO PROJETO (Slides 20-33)
- Slides 20-23: Camadas do aplicativo
- Slide 24: Padrões de projeto
- Slides 25-27: Fluxos completos do projeto
- Slides 28-33: Organização, boas práticas, conclusão

**⭐ = Slides com detalhes da implementação real do projeto (sem código)**

---

# PARTE 1: NOTIFICAÇÕES

---

## SLIDE 1: O que são Notificações?

### Mensagens que aparecem na tela do dispositivo

**Notificações são alertas visuais e sonoros que informam o usuário sobre eventos importantes, mesmo quando o aplicativo está fechado.**

### Características principais:

- Aparecem na barra de notificações do celular
- Podem ter som, vibração e luz
- Funcionam mesmo com app fechado
- Usuário pode tocar para abrir o app
- Podem ser agendadas ou instantâneas

### Analogia do mundo real:

Imagine uma campainha:
- **Você está em casa** (app aberto): Ouve a campainha e atende
- **Você saiu** (app fechado): A campainha toca e você é avisado por um vizinho
- As notificações funcionam como essa campainha que funciona sempre

### Por que usar notificações?

1. **Engajamento:** Traz o usuário de volta ao app
2. **Lembretes:** Não deixa esquecer tarefas importantes
3. **Comunicação:** Avisa sobre novidades
4. **Experiência:** Usuário se sente acompanhado

---

## SLIDE 2: Tipos de Notificações

### Existem dois tipos principais

### 1. LOCAL NOTIFICATIONS (Notificações Locais)

**O que são:**
Notificações geradas pelo próprio aplicativo no dispositivo do usuário.

**Como funcionam:**
- O app agenda a notificação diretamente no sistema operacional
- O sistema guarda essa informação
- No horário marcado, o sistema dispara a notificação
- Não precisa de internet ou servidor

**Exemplos no dia a dia:**
- Despertador do celular
- Lembrete de tomar remédio
- Timer de cozinha
- Lembrete de beber água
- Alarme de compromissos

**Quando usar:**
- Lembretes pessoais do usuário
- Alarmes e timers
- Notificações agendadas pelo próprio usuário
- Eventos locais do dispositivo

### 2. PUSH NOTIFICATIONS (Notificações Remotas)

**O que são:**
Notificações enviadas por um servidor externo para o dispositivo do usuário.

**Como funcionam:**
- Um servidor envia a notificação
- Passa por um serviço intermediário (Firebase, OneSignal)
- O serviço entrega no dispositivo correto
- Requer internet para funcionar

**Exemplos no dia a dia:**
- Mensagem no WhatsApp
- Email novo no Gmail
- Curtida no Instagram
- Promoção da loja de apps
- Notícia de última hora

**Quando usar:**
- Mensagens entre usuários
- Atualizações do servidor
- Notícias e novidades
- Marketing e promoções
- Eventos que acontecem fora do dispositivo

---

## SLIDE 3: Comparação Detalhada

### Local vs Push Notifications

| Característica | Local Notifications | Push Notifications |
|----------------|-------------------|-------------------|
| **Origem** | Próprio dispositivo | Servidor externo |
| **Internet** | Não precisa | Obrigatória |
| **Servidor** | Não precisa | Obrigatório |
| **Custo** | Gratuito | Pode ter custo (servidor, serviço) |
| **Complexidade técnica** | Simples | Complexa |
| **Controle** | Total pelo usuário | Controlado pelo servidor |
| **Alcance** | Apenas o dispositivo | Milhões de dispositivos |
| **Latência** | Zero (já está no dispositivo) | Segundos (depende da rede) |
| **Configuração inicial** | Rápida | Demorada (requer backend) |

### Analogia comparativa:

**Local Notification:**
Como um post-it que você cola no espelho do banheiro para lembrar de algo. Você mesmo escreveu, você mesmo colou, e vai ver quando passar lá.

**Push Notification:**
Como uma carta que alguém envia pelos Correios. Precisa de remetente, sistema de entrega (Correios), e destinatário. Pode chegar de qualquer lugar do mundo.

---

## SLIDE 4: Local Notifications - Detalhamento

### Como funcionam por dentro

**Fluxo completo de uma Local Notification:**

1. **Criação:** Usuário define um lembrete (ex: "Reunião às 15h")
2. **Agendamento:** App registra no sistema operacional
3. **Armazenamento:** Sistema guarda: ID, título, mensagem, horário, configurações
4. **Espera:** Sistema monitora o relógio
5. **Disparo:** No horário exato, sistema ativa a notificação
6. **Exibição:** Aparece na tela, faz som/vibração
7. **Interação:** Usuário toca e abre o app

### Componentes de uma notificação local:

**1. ID (Identificador único)**
- Número que identifica a notificação
- Usado para cancelar ou atualizar
- Exemplo: Tarefa 1 = ID 1, Tarefa 2 = ID 2

**2. Título**
- Texto principal em negrito
- Curto e objetivo
- Exemplo: "Lembrete de Tarefa"

**3. Corpo (Body)**
- Texto detalhado
- Explica o que é a notificação
- Exemplo: "Estudar Flutter - Capítulo 5"

**4. Data/Hora**
- Quando deve aparecer
- Usa fuso horário do dispositivo
- Pode ser única ou recorrente

**5. Som**
- Toque que toca ao aparecer
- Pode ser padrão ou personalizado
- Pode ser silencioso

**6. Prioridade**
- Alta: Aparece como popup na tela
- Média: Só na barra de notificações
- Baixa: Silenciosa

**7. Ações**
- Botões que aparecem na notificação
- Exemplo: "Concluir", "Adiar", "Ver detalhes"

### Vantagens das Local Notifications:

1. **Privacidade:** Dados ficam no dispositivo
2. **Confiabilidade:** Funciona sem internet
3. **Sem custo:** Não precisa de servidor
4. **Rápida:** Configuração simples
5. **Pontualidade:** Dispara no horário exato

### Limitações:

1. **Apenas local:** Não pode notificar outros dispositivos
2. **Pré-agendada:** Precisa ser configurada antes
3. **Sem dinâmica:** Não recebe atualizações externas
4. **Perda:** Se desinstalar o app, perde as notificações

---

## SLIDE 5: Push Notifications - Detalhamento

### Como funcionam por dentro

**Fluxo completo de uma Push Notification:**

1. **Evento:** Algo acontece no servidor (ex: nova mensagem)
2. **Decisão:** Servidor decide quem deve ser notificado
3. **Preparação:** Servidor monta a notificação (título, texto, dados)
4. **Envio:** Servidor envia para serviço de push (Firebase)
5. **Roteamento:** Firebase identifica o dispositivo correto
6. **Entrega:** Firebase envia para o dispositivo via internet
7. **Recebimento:** App recebe (mesmo fechado)
8. **Exibição:** Sistema mostra a notificação
9. **Interação:** Usuário toca e abre o app

### Componentes do sistema Push:

**1. Backend/Servidor**
- Gerencia a lógica de negócio
- Decide quando enviar notificações
- Sabe quem deve receber
- Monta o conteúdo da mensagem
- Exemplo: Servidor do WhatsApp detecta nova mensagem

**2. Serviço de Push (FCM, OneSignal, APNs)**
- Firebase Cloud Messaging (Android/iOS)
- Apple Push Notification service (iOS)
- OneSignal (multiplataforma)
- Gerencia conexões com milhões de dispositivos
- Garante entrega
- Lida com dispositivos offline

**3. Token do dispositivo**
- Código único que identifica cada celular
- Gerado quando app é instalado
- Enviado para o servidor
- Usado para rotear notificações
- Como um "endereço" do dispositivo

**4. App no dispositivo**
- Recebe a notificação em background
- Processa dados extras
- Exibe para o usuário
- Pode executar ações automaticamente

### Vantagens das Push Notifications:

1. **Alcance global:** Notifica milhões simultaneamente
2. **Dinâmica:** Envia informações em tempo real
3. **Segmentação:** Envia para grupos específicos
4. **Interatividade:** Conteúdo atualizado sempre
5. **Comunicação:** Conecta usuários entre si

### Limitações:

1. **Dependência de internet:** Não funciona offline
2. **Custo:** Precisa de servidor e serviço (Firebase tem plano grátis limitado)
3. **Complexidade:** Requer infraestrutura
4. **Latência:** Pode demorar segundos para chegar
5. **Privacidade:** Dados passam por servidores externos
6. **Permissões:** Usuário pode bloquear

---

## SLIDE 6: Push Notifications - Infraestrutura

### O que é necessário para implementar

**1. Servidor (Backend)**

**Função:** Cérebro do sistema
**Responsabilidades:**
- Gerenciar usuários e tokens
- Detectar eventos (nova mensagem, like, etc)
- Decidir quem notificar
- Montar conteúdo da notificação
- Enviar para serviço de push

**Tecnologias comuns:**
- Node.js
- Python
- Java/Spring
- PHP
- Ruby on Rails

**2. Serviço de Push**

**Firebase Cloud Messaging (FCM)**
- Gratuito para uso básico
- Google mantém
- Funciona Android e iOS
- Mais popular

**OneSignal**
- Gratuito até 10.000 usuários
- Interface amigável
- Analytics incluído
- Multiplataforma

**Apple Push Notification service (APNs)**
- Exclusivo iOS
- Gratuito
- Requer certificado

**3. Banco de Dados de Tokens**

**O que armazena:**
- Token do dispositivo
- ID do usuário
- Plataforma (Android/iOS)
- Data de registro
- Preferências de notificação

**4. Configuração no App**

**O que o app precisa fazer:**
- Solicitar permissão ao usuário
- Gerar/receber token
- Enviar token para servidor
- Processar notificações recebidas
- Atualizar token se mudar

---

## SLIDE 7: Ciclo de Vida das Notificações

### Local Notification - Linha do tempo

```
DIA 1 - 10:00
Usuário cria tarefa "Reunião" para amanhã às 15h
↓
App agenda notificação no sistema operacional
↓
Sistema salva: ID=123, Título="Reunião", Horário=Amanhã 15h
↓
DIA 2 - 14:59
Sistema monitora relógio...
↓
DIA 2 - 15:00
DISPARO! Sistema ativa notificação
↓
Aparece na tela: "Lembrete: Reunião"
↓
Usuário toca → App abre na tarefa 123
```

### Push Notification - Linha do tempo

```
USUÁRIO A - 10:00
Envia mensagem para USUÁRIO B pelo app de chat
↓
Mensagem chega no SERVIDOR
↓
Servidor detecta: USUÁRIO B precisa ser notificado
↓
Servidor busca no banco: Token do dispositivo de B
↓
Servidor envia para FIREBASE:
{
  token: "abc123xyz",
  título: "Nova mensagem",
  corpo: "Usuário A: Oi, tudo bem?"
}
↓
FIREBASE identifica dispositivo de B
↓
FIREBASE envia via internet
↓
Celular de B recebe (mesmo com app fechado)
↓
Sistema do celular exibe notificação
↓
USUÁRIO B toca → App abre no chat
```

---

## SLIDE 8: Implementação no Projeto - Notificações Locais

### Como implementamos no TODO App

**Decisão de design:**
Escolhemos usar APENAS Local Notifications porque:
- App é de uso individual (não há comunicação entre usuários)
- Lembretes são criados pelo próprio usuário
- Não precisamos de servidor
- Funciona 100% offline
- Mais simples e gratuito

### Estrutura implementada:

**NotificationService (Serviço Singleton)**

Este é o cérebro das notificações no nosso projeto.

**O que faz:**
- Gerencia todas as operações de notificação
- Existe apenas uma instância em todo o app
- Inicializa o sistema de notificações ao abrir o app
- Agenda lembretes quando tarefa é criada
- Cancela notificações quando tarefa é deletada ou concluída

**Como funciona:**

**1. Inicialização (quando app abre):**
- Configura o plugin de notificações locais
- Define configurações para Android (ícone, canal)
- Define configurações para iOS (permissões)
- Solicita permissões do usuário
- Prepara fusos horários para horários corretos
- Fica pronto para ser usado

**2. Agendar notificação (quando tarefa é criada):**
- Recebe: ID da tarefa, título, descrição, data/hora
- Valida se a data é futura (não agenda se já passou)
- Converte data para formato com fuso horário correto
- Cria configurações da notificação (som, prioridade, ícone)
- Registra no sistema operacional
- Sistema assume responsabilidade de disparar no horário
- Retorna confirmação de sucesso

**3. Cancelar notificação:**
- Recebe ID da tarefa
- Solicita ao sistema operacional cancelar
- Sistema remove da fila de notificações pendentes
- Notificação não aparecerá mais

**4. Funcionalidades extras:**
- Listar todas as notificações agendadas
- Cancelar todas de uma vez
- Mostrar notificação imediata (para testes)

### Integração com o Controller:

**TodoController** coordena quando usar notificações:

**Ao criar tarefa:**
1. Salva tarefa no banco de dados
2. Verifica se tarefa tem campo "reminder" preenchido
3. Se SIM: Busca o ID gerado pelo banco
4. Chama NotificationService para agendar
5. Passa ID, título e data/hora
6. NotificationService agenda e confirma

**Ao atualizar tarefa:**
1. Primeiro: cancela notificação antiga (usando ID)
2. Atualiza dados no banco
3. Se ainda tem reminder E não está concluída: agenda nova
4. Se foi concluída: não agenda (já cancelou)

**Ao deletar tarefa:**
1. Primeiro: cancela notificação (muito importante!)
2. Depois: remove do banco
3. Atualiza interface
4. Garante que usuário não receba notificação de tarefa deletada

**Ao marcar como concluída:**
1. Atualiza status no banco
2. Cancela notificação automaticamente
3. Usuário não será mais lembrado

### Configurações específicas:

**Android:**
- **Canal:** "todo_reminders" (agrupa todas as notificações do app)
- **Importância:** Alta (aparece como popup)
- **Som:** Padrão do sistema
- **Vibração:** Sim
- **Ícone:** Logo do aplicativo
- **Modo de agendamento:** Exato mesmo em modo econômico

**iOS:**
- **Alertas:** Sim
- **Badge:** Sim (número no ícone do app)
- **Som:** Sim
- **Tela de bloqueio:** Aparece

**Web:**
- Limitação: navegadores não suportam notificações agendadas
- Solução no projeto: mostra notificação imediata (apenas demonstração)
- Em produção real: seria necessário push notification

### Permissões solicitadas:

**AndroidManifest.xml tem quatro permissões:**

1. **POST_NOTIFICATIONS**: Permite exibir notificações (Android 13+)
2. **SCHEDULE_EXACT_ALARM**: Permite agendar alarmes em horário exato
3. **USE_EXACT_ALARM**: Usar alarmes exatos (Android 12+)
4. **RECEIVE_BOOT_COMPLETED**: Manter notificações após reiniciar celular

**Quando são pedidas:**
- Automaticamente ao tentar agendar primeira notificação
- Sistema mostra popup para usuário aceitar
- Se negar: app funciona mas sem notificações

### Identificação única:

**Como garantimos que cada notificação é única:**
- Usamos o ID da tarefa no banco como ID da notificação
- Tarefa ID=1 → Notificação ID=1
- Tarefa ID=15 → Notificação ID=15
- Isso permite cancelar exatamente a notificação correta
- Não há conflitos ou notificações duplicadas

### Tratamento de erros:

**O que fazemos se algo der errado:**
- Todo código de notificação tem try-catch
- Se falhar: loga erro mas não crasheia o app
- Mostra mensagem para usuário se apropriado
- App continua funcionando mesmo sem notificações
- Filosofia: notificações são extra, não essencial

### Resultado para o usuário:

**Experiência fluida:**
1. Cria tarefa "Reunião" para amanhã 15h
2. Clica em salvar
3. Mensagem: "Tarefa criada!"
4. Amanhã às 15h: notificação aparece
5. Toca na notificação: app abre direto na tarefa
6. Marca como concluída: notificação não repete

---

## SLIDE 9: Implementação no Projeto - Persistência de Dados

### Como salvamos dados no TODO App

**Decisão de design:**
Implementamos DUAS soluções diferentes, uma para cada plataforma:

**Mobile/Desktop → SQLite**
- Banco de dados relacional completo
- Performance superior
- Suporta milhares de tarefas
- Consultas SQL complexas

**Web → SharedPreferences**
- Armazenamento chave-valor
- SQLite não funciona em navegadores
- Suficiente para listas pequenas/médias
- Converte lista para JSON

### Padrão Repository implementado:

**Por que usamos Repository:**
- Controller não sabe qual implementação está usando
- Código fica flexível e testável
- Fácil adicionar novas fontes de dados
- Mudança de plataforma é transparente

**Estrutura de três camadas:**

**1. Interface (TodoRepository)**
- Define o contrato: quais métodos devem existir
- Métodos: inserir, buscar, atualizar, deletar, fechar
- Não implementa nada, só declara
- Garante que todas as implementações tenham mesmos métodos

**2. Implementações concretas:**

**SQLiteTodoRepository:**
- Implementa interface para banco SQLite
- Usado em Android, iOS, Desktop
- Gerencia conexão com banco
- Executa comandos SQL
- Converte entre objetos e tabelas

**SharedPreferencesTodRepository:**
- Implementa mesma interface mas com SharedPreferences
- Usado em Web
- Salva lista como JSON
- Gerencia IDs manualmente
- Converte entre objetos e JSON

**3. Factory (TodoRepositoryFactory)**
- Decide qual implementação usar
- Verifica plataforma automaticamente
- Se for Web: retorna SharedPreferences
- Se for Mobile/Desktop: retorna SQLite
- Controller nem sabe que isso acontece

### SQLite - Implementação Mobile/Desktop

**Estrutura do banco:**

**Tabela TAREFAS (todos):**
- **id**: Número inteiro, chave primária, auto-incrementa
- **title**: Texto, obrigatório (título da tarefa)
- **description**: Texto, opcional (descrição detalhada)
- **isDone**: Inteiro 0 ou 1 (0=pendente, 1=concluída)
- **reminder**: Texto no formato ISO 8601 (data/hora do lembrete)

**Por que esses tipos:**
- ID inteiro: rápido para buscar, auto-incrementa
- Title e description texto: tamanho flexível
- isDone inteiro: SQLite não tem boolean nativo
- Reminder texto: formato ISO garante compatibilidade

**Localização do arquivo:**
- Android: `/data/data/com.seuapp/databases/todos.db`
- iOS: Pasta de documentos do app
- Desktop: Pasta de dados do aplicativo
- Arquivo único, fácil de fazer backup

**Operações implementadas:**

**1. Inicialização (primeira vez):**
- Verifica se banco existe
- Se não: cria arquivo todos.db
- Cria tabela todos com estrutura
- Se já existe: apenas abre conexão
- Mantém conexão aberta para performance

**2. Inserir tarefa:**
- Recebe objeto TodoModel
- Converte para Map (dicionário de dados)
- Converte boolean (isDone) para inteiro (0 ou 1)
- Converte DateTime (reminder) para texto ISO 8601
- Executa INSERT no SQLite
- SQLite gera ID automaticamente
- Retorna ID gerado

**3. Buscar tarefas:**
- Executa SELECT em todos os registros
- Ordena por ID decrescente (mais recentes primeiro)
- SQLite retorna lista de Maps
- Converte cada Map para TodoModel
- Converte inteiro (0/1) para boolean (false/true)
- Converte texto ISO para DateTime
- Retorna lista de objetos

**4. Atualizar tarefa:**
- Recebe TodoModel com modificações
- Identifica tarefa pelo ID
- Converte objeto para Map
- Executa UPDATE apenas na linha com aquele ID
- Usa parâmetros seguros (evita SQL injection)
- Retorna quantidade de linhas afetadas (1 = sucesso)

**5. Deletar tarefa:**
- Recebe ID da tarefa
- Executa DELETE na linha específica
- Usa WHERE com parâmetro seguro
- Retorna quantidade deletada (1 = sucesso)

**Conversões importantes:**

**TodoModel → Banco:**
```
Objeto TodoModel:
  id: 5
  title: "Estudar Flutter"
  description: "Capítulo sobre banco de dados"
  isDone: false
  reminder: DateTime(2025, 10, 7, 15, 0)

Vira Map:
  id: 5
  title: "Estudar Flutter"
  description: "Capítulo sobre banco de dados"
  isDone: 0
  reminder: "2025-10-07T15:00:00.000"

Salva na tabela
```

**Banco → TodoModel:**
```
Linha da tabela:
  id: 5
  title: "Estudar Flutter"
  description: "Capítulo sobre banco de dados"
  isDone: 0
  reminder: "2025-10-07T15:00:00.000"

Converte para Map, depois para TodoModel:
  id: 5
  title: "Estudar Flutter"
  description: "Capítulo sobre banco de dados"
  isDone: false
  reminder: DateTime(2025, 10, 7, 15, 0)
```

### SharedPreferences - Implementação Web

**Como funciona:**

Navegadores não suportam SQLite, então usamos armazenamento chave-valor do navegador.

**Estrutura de armazenamento:**

**Duas chaves principais:**
1. **"todos_list"**: Guarda lista completa de tarefas em JSON
2. **"todos_counter"**: Guarda próximo ID a ser usado

**Por que precisamos do counter:**
- SharedPreferences não gera IDs automaticamente
- Mantemos um contador manual
- Cada nova tarefa: contador++
- Garante IDs únicos

**Operações implementadas:**

**1. Inserir tarefa:**
- Busca lista atual do SharedPreferences
- Lê contador atual
- Incrementa contador (ex: 5 → 6)
- Salva novo contador
- Adiciona ID à tarefa (ID=6)
- Adiciona tarefa à lista
- Converte lista inteira para JSON
- Salva JSON no SharedPreferences
- Retorna ID gerado

**2. Buscar tarefas:**
- Lê string JSON da chave "todos_list"
- Se não existe: retorna lista vazia
- Se existe: parseia JSON para lista
- Converte cada item JSON para TodoModel
- Ordena por ID decrescente
- Retorna lista de objetos

**3. Atualizar tarefa:**
- Busca lista completa
- Encontra tarefa pelo ID
- Substitui objeto antigo pelo novo
- Converte lista para JSON
- Salva de volta no SharedPreferences

**4. Deletar tarefa:**
- Busca lista completa
- Remove tarefa com ID específico
- Converte lista para JSON
- Salva de volta

**Conversões importantes:**

**Lista de objetos → JSON:**
```
Lista de TodoModels:
  [TodoModel(id:1, title:"A"), TodoModel(id:2, title:"B")]

Converte para Maps:
  [{id:1, title:"A", isDone:0, ...}, {id:2, title:"B", isDone:0, ...}]

Converte para JSON string:
  '[{"id":1,"title":"A","isDone":0},{"id":2,"title":"B","isDone":0}]'

Salva no SharedPreferences na chave "todos_list"
```

**JSON → Lista de objetos:**
```
Lê string JSON do SharedPreferences:
  '[{"id":1,"title":"A","isDone":0},{"id":2,"title":"B","isDone":0}]'

Parseia para List<dynamic>:
  [{id:1, title:"A", isDone:0}, {id:2, title:"B", isDone:0}]

Converte cada Map para TodoModel:
  [TodoModel(id:1, title:"A"), TodoModel(id:2, title:"B")]
```

**Limitações dessa abordagem:**
- Lista completa é lida/gravada sempre
- Lento se tiver milhares de tarefas
- Limite de ~1MB no navegador
- OK para uso pessoal (dezenas/centenas de tarefas)

### DatabaseHelper - Camada de Abstração

**O que faz:**
- Camada intermediária entre Controller e Repository
- Simplifica acesso para o Controller
- Esconde complexidade do Factory
- Também é Singleton (uma única instância)

**Como funciona:**

**Inicialização:**
- Ao ser criado, chama TodoRepositoryFactory
- Factory analisa plataforma
- Retorna SQLite ou SharedPreferences
- DatabaseHelper guarda referência
- Controller usa DatabaseHelper sem saber qual implementação está por trás

**Métodos que oferece:**
- insertTodo(): Adicionar tarefa
- getTodos(): Buscar todas
- updateTodo(): Atualizar tarefa
- deleteTodo(): Remover tarefa
- close(): Fechar recursos

**Cada método:**
- Recebe chamada do Controller
- Repassa para o Repository atual
- Retorna resultado para Controller
- Controller não sabe se é SQLite ou SharedPreferences

### Fluxo completo de criação de tarefa (persistência):

**1. Interface coleta dados:**
- Título: "Reunião"
- Descrição: "Apresentar proposta"
- Reminder: Amanhã 15h
- isDone: false (padrão)

**2. Controller chama DatabaseHelper:**
- DatabaseHelper.insertTodo(todoModel)

**3. DatabaseHelper repassa para Repository:**
- Repository atual (SQLite ou SharedPreferences)

**4a. Se for SQLite (Mobile):**
- Converte TodoModel para Map
- Boolean → Integer
- DateTime → String ISO
- Executa INSERT no banco
- SQLite gera ID = 15
- Retorna 15

**4b. Se for SharedPreferences (Web):**
- Lê lista atual
- Incrementa contador: 14 → 15
- Adiciona ID=15 à tarefa
- Adiciona à lista
- Converte lista para JSON
- Salva JSON
- Retorna 15

**5. DatabaseHelper retorna ID para Controller:**
- Controller recebe: 15

**6. Controller prossegue:**
- Tarefa salva com ID=15
- Pode agendar notificação
- Atualiza interface

### Benefícios dessa arquitetura:

**Flexibilidade:**
- Funciona em todas as plataformas
- Mesma experiência do usuário
- Código do Controller não muda

**Manutenibilidade:**
- Cada camada tem responsabilidade clara
- Fácil fazer mudanças
- Fácil adicionar novos tipos de armazenamento

**Testabilidade:**
- Pode criar implementação fake para testes
- Testa Controller sem banco real
- Testa cada Repository isoladamente

**Performance:**
- SQLite otimizado para mobile
- SharedPreferences adequado para web
- Cada plataforma usa o melhor método

---

## SLIDE 10: Permissões e Privacidade

### O que o usuário controla

**Permissões no Android:**

1. **POST_NOTIFICATIONS** (Android 13+)
   - Permite exibir notificações
   - Usuário precisa aceitar explicitamente
   - App deve solicitar

2. **SCHEDULE_EXACT_ALARM**
   - Permite agendar alarmes exatos
   - Importante para lembretes pontuais
   - Sistema pode restringir

3. **Configurações por app**
   - Usuário pode bloquear notificações
   - Pode silenciar
   - Pode escolher som
   - Pode desativar vibração

**Permissões no iOS:**

1. **Primeira solicitação**
   - iOS mostra popup de permissão
   - Usuário aceita ou nega
   - Só aparece uma vez

2. **Configurações granulares**
   - Sons
   - Badges (números no ícone)
   - Alertas na tela de bloqueio
   - Centro de notificações

### Boas práticas de privacidade:

1. **Não abuse:** Notificações demais = desinstalação
2. **Seja relevante:** Só notifique o importante
3. **Respeite horários:** Não acorde o usuário às 3h
4. **Permita controle:** Deixe usuário configurar
5. **Seja claro:** Explique por que precisa da permissão

---

# PARTE 2: PERSISTÊNCIA DE DADOS

---

## SLIDE 9: O que é Persistência?

### Capacidade de salvar dados permanentemente

**Persistência de dados é a técnica de armazenar informações no dispositivo de forma que elas sobrevivam ao fechamento do aplicativo.**

### Analogia da memória humana:

**Memória RAM (Sem persistência):**
- Como lembrar um número de telefone por alguns segundos
- Quando você desliga o celular (fecha o app), esquece tudo
- Rápida mas temporária

**Memória Permanente (Com persistência):**
- Como escrever o número em uma agenda
- Mesmo fechando a agenda (app), o número continua lá
- Você pode consultar depois
- Permanente e confiável

### Por que persistência é importante?

**Imagine apps SEM persistência:**
- WhatsApp: Perde todas as conversas ao fechar
- Instagram: Precisa fazer login toda vez
- Banco: Saldo some ao fechar o app
- Jogos: Perde todo o progresso
- Notas: Tudo que escreveu desaparece

**Com persistência:**
- Dados permanecem salvos
- Experiência contínua
- Usuário não perde informações
- App parece "lembrar" de você

### O que pode ser persistido?

1. **Dados do usuário:** Nome, email, foto
2. **Configurações:** Tema escuro/claro, idioma
3. **Conteúdo:** Mensagens, posts, fotos
4. **Estado:** Última tela visitada, filtros aplicados
5. **Cache:** Dados para funcionar offline
6. **Autenticação:** Token de login

---

## SLIDE 12: Tipos de Armazenamento

### Armazenamento Interno vs Externo

### ARMAZENAMENTO INTERNO

**O que é:**
Espaço de memória privado do aplicativo, dentro da pasta exclusiva do app no sistema operacional.

**Características:**

1. **Privado:** Apenas o app pode acessar
2. **Seguro:** Outros apps não veem
3. **Automático:** Sistema gerencia
4. **Temporário:** Deletado ao desinstalar app

**Localização no dispositivo:**
- Android: `/data/data/com.seuapp/`
- iOS: `Application Support/`

**O que armazenar:**
- Banco de dados do app
- Configurações
- Cache de imagens
- Arquivos temporários
- Dados sensíveis (tokens, senhas criptografadas)

**Vantagens:**
- Não precisa pedir permissão
- Mais seguro
- Mais rápido
- Sistema limpa automaticamente

**Desvantagens:**
- Perde tudo ao desinstalar
- Não compartilha com outros apps
- Usuário não acessa diretamente
- Espaço pode ser limitado

### ARMAZENAMENTO EXTERNO

**O que é:**
Espaço de memória compartilhado do dispositivo, acessível por outros apps e pelo usuário.

**Características:**

1. **Público:** Outros apps podem acessar
2. **Permanente:** Sobrevive à desinstalação
3. **Visível:** Usuário vê na galeria/arquivos
4. **Permissões:** Precisa solicitar

**Localização no dispositivo:**
- Android: `/storage/emulated/0/` (Downloads, Pictures, Documents)
- iOS: Files app / Photos

**O que armazenar:**
- Fotos tiradas pelo app
- Vídeos exportados
- PDFs baixados
- Documentos compartilháveis
- Backups que usuário pode mover

**Vantagens:**
- Sobrevive à desinstalação
- Usuário pode acessar
- Compartilhável
- Maior espaço disponível

**Desvantagens:**
- Precisa de permissão
- Menos seguro
- Pode ser deletado por usuário
- Mais lento

---

## SLIDE 13: Comparação Detalhada - Interno vs Externo

### Tabela completa de diferenças

| Aspecto | Armazenamento Interno | Armazenamento Externo |
|---------|---------------------|---------------------|
| **Visibilidade** | Privado (só o app vê) | Público (todos veem) |
| **Permissões** | Não precisa | Precisa solicitar |
| **Localização** | Pasta do app | Pastas compartilhadas |
| **Desinstalação** | Dados deletados | Dados permanecem |
| **Velocidade** | Mais rápido | Mais lento |
| **Segurança** | Alta | Baixa |
| **Espaço** | Limitado por app | Limitado pelo dispositivo |
| **Acesso usuário** | Não | Sim (galeria, arquivos) |
| **Backup** | Sistema pode fazer | Usuário controla |
| **Sincronização** | Não | Pode (Google Photos, etc) |

### Exemplos práticos:

**Instagram:**
- **Interno:** Banco de dados de posts, cache, tokens
- **Externo:** Fotos que você salvou na galeria

**WhatsApp:**
- **Interno:** Banco de mensagens, configurações
- **Externo:** Fotos recebidas, vídeos, backups

**Spotify:**
- **Interno:** Músicas offline, cache, dados do app
- **Externo:** Nada (tudo é privado)

**Câmera:**
- **Interno:** Configurações da câmera
- **Externo:** Todas as fotos e vídeos

---

## SLIDE 14: Métodos de Persistência

### Três principais técnicas

### 1. CHAVE-VALOR (Key-Value Storage)

**O que é:**
Sistema simples onde você salva pares de chave e valor, como um dicionário.

**Analogia:**
Como uma lista de contatos: Nome (chave) → Telefone (valor)

**Exemplos de uso:**
```
"tema" → "escuro"
"idioma" → "português"
"primeiroAcesso" → "falso"
"ultimoLogin" → "2025-10-06"
"notificacoesAtivas" → "verdadeiro"
```

**Tecnologias:**
- SharedPreferences (Android)
- UserDefaults (iOS)
- AsyncStorage (React Native)

**Quando usar:**
- Configurações simples
- Preferências do usuário
- Flags booleanas
- Dados pequenos

**Vantagens:**
- Muito simples de usar
- Rápido para ler/escrever
- Não precisa configurar nada
- Ideal para dados pequenos

**Limitações:**
- Não serve para listas grandes
- Não tem relacionamentos
- Não permite consultas complexas
- Limite de tamanho (geralmente 1MB)

### 2. BANCO DE DADOS RELACIONAL

**O que é:**
Sistema estruturado com tabelas, linhas e colunas, usando SQL para consultas.

**Analogia:**
Como uma planilha Excel com múltiplas abas interligadas.

**Estrutura:**
- **Tabelas:** Agrupam dados similares (Usuários, Tarefas, Categorias)
- **Linhas:** Cada registro (Tarefa 1, Tarefa 2, etc)
- **Colunas:** Campos dos registros (ID, Título, Data, Concluída)
- **Relacionamentos:** Tabelas conectadas (Tarefa pertence a Categoria)

**Tecnologias:**
- SQLite (mais comum em mobile)
- Realm
- Room (Android)
- Core Data (iOS)

**Quando usar:**
- Listas de dados (tarefas, contatos, produtos)
- Dados estruturados
- Relacionamentos entre entidades
- Necessidade de consultas complexas
- Muitos dados (centenas, milhares de registros)

**Vantagens:**
- Estrutura organizada
- Consultas poderosas (filtros, ordenação, joins)
- Performance com muitos dados
- Transações (tudo ou nada)
- Índices para busca rápida

**Limitações:**
- Mais complexo de usar
- Precisa planejar estrutura
- Curva de aprendizado (SQL)

### 3. ARQUIVOS (File System)

**O que é:**
Salvar dados como arquivos no sistema de arquivos do dispositivo.

**Tipos:**
- **Texto:** .txt, .json, .xml, .csv
- **Binário:** .jpg, .png, .mp4, .pdf, .zip
- **Documentos:** .docx, .xlsx, .pptx

**Quando usar:**
- Imagens e fotos
- Vídeos
- Documentos
- Arquivos grandes
- Downloads
- Logs
- Exports

**Vantagens:**
- Flexível (qualquer tipo de dado)
- Sem limite de tamanho
- Pode ser compartilhado
- Usuário pode acessar

**Limitações:**
- Mais lento que banco de dados
- Precisa gerenciar organização
- Sem consultas estruturadas
- Pode ocupar muito espaço

---

## SLIDE 15: Banco de Dados Interno - SQLite

### O que é SQLite?

**SQLite é um sistema de banco de dados relacional leve, embutido e autônomo, que não precisa de servidor.**

### Características principais:

**1. Arquivo único**
- Todo o banco fica em um arquivo
- Fácil de fazer backup
- Portátil entre sistemas

**2. Sem servidor**
- Não precisa instalar servidor MySQL, PostgreSQL, etc
- Funciona direto no dispositivo
- Zero configuração

**3. Transacional**
- Operações são atômicas (tudo ou nada)
- Garante consistência dos dados
- Não corrompe dados

**4. SQL completo**
- Usa linguagem SQL padrão
- Suporta consultas complexas
- Joins, subqueries, agregações

**5. Pequeno e rápido**
- Biblioteca muito leve
- Performance excelente
- Consome pouca memória

### Analogia:

Imagine uma biblioteca:
- **Livros:** Dados
- **Estantes:** Tabelas
- **Etiquetas:** Colunas
- **Catálogo:** Índices
- **Bibliotecário:** SQL (busca o que você pede)

### Estrutura básica:

**Tabela = Grupo de dados relacionados**
```
Tabela: TAREFAS
┌────┬────────────────┬──────────┬──────────┐
│ ID │ Título         │ Concluída│ Data     │
├────┼────────────────┼──────────┼──────────┤
│ 1  │ Estudar SQL    │ Não      │ 06/10    │
│ 2  │ Fazer compras  │ Sim      │ 06/10    │
│ 3  │ Academia       │ Não      │ 07/10    │
└────┴────────────────┴──────────┴──────────┘
```

---

## SLIDE 16: SQLite - Conceitos Fundamentais

### 1. TABELAS

**O que é:**
Estrutura que organiza dados em linhas e colunas, como uma planilha.

**Componentes:**
- **Nome:** Identifica a tabela (TAREFAS, USUARIOS, PRODUTOS)
- **Colunas:** Campos que cada registro tem
- **Linhas:** Registros individuais
- **Chave Primária:** Coluna única que identifica cada linha (ID)

**Exemplo conceitual:**

```
Tabela: USUARIOS
┌────┬──────────┬───────────────────┬────────┐
│ ID │ Nome     │ Email             │ Idade  │
├────┼──────────┼───────────────────┼────────┤
│ 1  │ João     │ joao@email.com    │ 25     │
│ 2  │ Maria    │ maria@email.com   │ 30     │
│ 3  │ Pedro    │ pedro@email.com   │ 28     │
└────┴──────────┴───────────────────┴────────┘
```

### 2. COLUNAS (Campos)

**O que é:**
Cada propriedade que um registro pode ter.

**Tipos de dados:**

**TEXT (Texto)**
- Nomes, descrições, emails
- Sem limite de tamanho
- Exemplo: "João Silva"

**INTEGER (Número inteiro)**
- IDs, idades, quantidades
- Exemplo: 25, 100, -5

**REAL (Número decimal)**
- Preços, médias, medidas
- Exemplo: 19.90, 3.14

**BLOB (Binário)**
- Imagens pequenas, arquivos
- Raramente usado
- Melhor salvar caminho do arquivo

### 3. CHAVE PRIMÁRIA (Primary Key)

**O que é:**
Coluna especial que identifica unicamente cada linha.

**Características:**
- Única (sem repetição)
- Não pode ser vazia
- Geralmente auto-incrementa
- Normalmente chamada "ID"

**Por que é importante:**
- Identifica registros específicos
- Permite atualizar dados corretos
- Cria relacionamentos entre tabelas
- Garante integridade

### 4. RELACIONAMENTOS

**O que é:**
Conexão entre tabelas diferentes usando chaves.

**Exemplo:**

```
Tabela: CATEGORIAS
┌────┬──────────────┐
│ ID │ Nome         │
├────┼──────────────┤
│ 1  │ Trabalho     │
│ 2  │ Pessoal      │
└────┴──────────────┘

Tabela: TAREFAS
┌────┬────────────────┬──────────────┐
│ ID │ Título         │ Categoria_ID │
├────┼────────────────┼──────────────┤
│ 1  │ Reunião        │ 1            │ → Trabalho
│ 2  │ Estudar        │ 1            │ → Trabalho
│ 3  │ Compras        │ 2            │ → Pessoal
└────┴────────────────┴──────────────┘
```

**Tarefa 1** está conectada com **Categoria 1** (Trabalho)

---

## SLIDE 17: Operações Básicas - CRUD

### CRUD = Create, Read, Update, Delete

### 1. CREATE (Criar)

**O que faz:**
Adiciona novos registros no banco.

**Quando usar:**
- Novo usuário se cadastra
- Criar nova tarefa
- Adicionar produto ao carrinho
- Salvar nova mensagem

**Conceito:**
```
Tenho dados → Transformo em formato do banco → Insiro na tabela
```

**Resultado:**
Nova linha é adicionada na tabela.

### 2. READ (Ler)

**O que faz:**
Busca e recupera dados do banco.

**Quando usar:**
- Listar todas as tarefas
- Buscar usuário por email
- Filtrar produtos por categoria
- Carregar configurações

**Tipos de leitura:**

**Buscar todos:**
- Retorna todas as linhas da tabela
- Exemplo: Todas as 50 tarefas

**Buscar com filtro:**
- Retorna apenas linhas que atendem condição
- Exemplo: Apenas tarefas não concluídas

**Buscar um específico:**
- Retorna uma linha pelo ID
- Exemplo: Tarefa com ID = 5

**Buscar ordenado:**
- Retorna linhas em ordem específica
- Exemplo: Tarefas por data

### 3. UPDATE (Atualizar)

**O que faz:**
Modifica dados existentes.

**Quando usar:**
- Marcar tarefa como concluída
- Editar perfil do usuário
- Atualizar quantidade no carrinho
- Mudar configuração

**Conceito:**
```
Identifico o registro (por ID) → Modifico campos → Salvo mudanças
```

**Importante:**
Sempre atualizar pelo ID para não modificar registro errado.

### 4. DELETE (Deletar)

**O que faz:**
Remove registros permanentemente.

**Quando usar:**
- Excluir tarefa
- Remover item do carrinho
- Deletar conta
- Limpar histórico

**Cuidados:**
- Operação irreversível
- Sempre deletar pelo ID
- Considerar arquivar em vez de deletar
- Fazer backup antes

---

## SLIDE 18: SQL - Linguagem de Consulta

### O que é SQL?

**SQL (Structured Query Language) é a linguagem universal para conversar com bancos de dados.**

### Analogia:

SQL é como fazer um pedido em um restaurante:
- Você diz o que quer
- O garçom (banco de dados) busca
- Traz exatamente o que você pediu

### Comandos principais:

### 1. SELECT (Buscar)

**O que faz:**
Recupera dados da tabela.

**Conceito:**
"Mostre-me os dados da tabela X"

**Variações:**

**Buscar tudo:**
"Mostre TUDO da tabela TAREFAS"

**Buscar campos específicos:**
"Mostre apenas ID e TÍTULO da tabela TAREFAS"

**Com filtro:**
"Mostre tarefas ONDE concluída = Não"

**Ordenado:**
"Mostre tarefas ORDENADO POR data"

**Limitado:**
"Mostre apenas as 10 primeiras tarefas"

### 2. INSERT (Inserir)

**O que faz:**
Adiciona nova linha na tabela.

**Conceito:**
"Na tabela TAREFAS, adicione uma nova linha com estes dados"

**Informações necessárias:**
- Nome da tabela
- Valores para cada coluna
- (ID geralmente é automático)

### 3. UPDATE (Atualizar)

**O que faz:**
Modifica linhas existentes.

**Conceito:**
"Na tabela TAREFAS, mude o campo concluída para Sim ONDE ID = 5"

**Cuidado importante:**
Sempre usar WHERE (condição), senão atualiza TODAS as linhas!

### 4. DELETE (Deletar)

**O que faz:**
Remove linhas da tabela.

**Conceito:**
"Da tabela TAREFAS, delete a linha ONDE ID = 5"

**Cuidado importante:**
Sempre usar WHERE, senão deleta TUDO!

### 5. WHERE (Condição)

**O que faz:**
Filtra quais linhas serão afetadas.

**Operadores:**
- **=** (igual a)
- **>** (maior que)
- **<** (menor que)
- **>=** (maior ou igual)
- **<=** (menor ou igual)
- **!=** (diferente de)

**Exemplos conceituais:**

"ONDE idade >= 18"
"ONDE nome = 'João'"
"ONDE concluída = Não"
"ONDE data > '2025-10-06'"

### 6. ORDER BY (Ordenação)

**O que faz:**
Define ordem dos resultados.

**Tipos:**
- **ASC:** Crescente (A→Z, 0→9)
- **DESC:** Decrescente (Z→A, 9→0)

**Exemplos:**
"ORDENAR POR data ASC" → mais antiga primeiro
"ORDENAR POR nome ASC" → ordem alfabética
"ORDENAR POR prioridade DESC" → mais importante primeiro

---

## SLIDE 19: Por que usar Banco de Dados?

### Vantagens sobre outras soluções

### vs. Chave-Valor (SharedPreferences)

**Banco de dados é melhor quando:**

1. **Muitos dados:**
   - SharedPreferences: Máximo 1MB
   - SQLite: Gigabytes

2. **Dados estruturados:**
   - SharedPreferences: Só pares simples
   - SQLite: Tabelas complexas

3. **Relacionamentos:**
   - SharedPreferences: Não suporta
   - SQLite: Tabelas conectadas

4. **Consultas:**
   - SharedPreferences: Só busca por chave
   - SQLite: Filtros, ordenação, agregação

5. **Performance com volume:**
   - SharedPreferences: Lento com muitos dados
   - SQLite: Rápido mesmo com milhares

### vs. Arquivos

**Banco de dados é melhor quando:**

1. **Estrutura:**
   - Arquivos: Dados soltos
   - SQLite: Organizados em tabelas

2. **Busca:**
   - Arquivos: Precisa ler tudo
   - SQLite: Busca indexada

3. **Atualização:**
   - Arquivos: Reescrever arquivo inteiro
   - SQLite: Modifica só a linha

4. **Integridade:**
   - Arquivos: Pode corromper
   - SQLite: Transações seguras

5. **Concorrência:**
   - Arquivos: Um por vez
   - SQLite: Múltiplas leituras simultâneas

---

# PARTE 3: ARQUITETURA DO PROJETO

---

## SLIDE 20: Visão Geral da Arquitetura

### Como o aplicativo é organizado

**Arquitetura é a forma como organizamos o código e os componentes do sistema para trabalhar juntos de forma eficiente e organizada.**

### Analogia da construção civil:

**Construir um prédio:**
- **Fundação:** Base de dados (SQLite)
- **Estrutura:** Lógica de negócios (Controller)
- **Instalações:** Serviços (Notificações, Banco)
- **Fachada:** Interface do usuário (Telas)
- **Planta:** Arquitetura (como tudo se conecta)

### Camadas do aplicativo:

```
┌─────────────────────────────────┐
│   CAMADA DE APRESENTAÇÃO        │
│   (Interface do Usuário)        │
│   - Telas                       │
│   - Botões                      │
│   - Listas                      │
└────────────┬────────────────────┘
             │
             ▼
┌─────────────────────────────────┐
│   CAMADA DE CONTROLE            │
│   (Lógica de Negócios)          │
│   - Gerencia tarefas            │
│   - Valida dados                │
│   - Coordena operações          │
└────────────┬────────────────────┘
             │
             ▼
┌─────────────────────────────────┐
│   CAMADA DE SERVIÇOS            │
│   - Notificações                │
│   - Acesso ao banco             │
│   - Cache                       │
└────────────┬────────────────────┘
             │
             ▼
┌─────────────────────────────────┐
│   CAMADA DE DADOS               │
│   - SQLite (Mobile)             │
│   - SharedPreferences (Web)     │
│   - Sistema de arquivos         │
└─────────────────────────────────┘
```

---

## SLIDE 21: Camada de Apresentação

### Interface do Usuário (UI)

**O que é:**
Tudo que o usuário vê e toca na tela.

**Componentes:**

### 1. Telas (Screens)

**Tela Principal:**
- Lista de todas as tarefas
- Botão para adicionar nova
- Filtros (mostrar concluídas ou não)
- Barra de busca

**Tela de Detalhes:**
- Informações completas da tarefa
- Título e descrição
- Data de criação
- Lembrete configurado
- Botões de editar/deletar

**Tela de Criação/Edição:**
- Formulário para inserir dados
- Campo de título
- Campo de descrição
- Seletor de data/hora para lembrete
- Botões salvar/cancelar

### 2. Componentes Visuais

**Lista de tarefas:**
- Cada item mostra: checkbox, título, data
- Toque no item abre detalhes
- Toque no checkbox marca como concluído

**Botões:**
- Adicionar: Ícone de "+"
- Salvar: Confirma ação
- Cancelar: Volta sem salvar
- Deletar: Remove item (pede confirmação)

**Diálogos:**
- Confirmação de exclusão
- Seletor de data
- Seletor de hora
- Alertas de erro

### 3. Feedback Visual

**Estados:**
- Carregando: Indicador girando
- Vazio: Mensagem "Nenhuma tarefa"
- Erro: Mensagem de problema
- Sucesso: Animação de confirmação

**Interações:**
- Arrastar para deletar (swipe)
- Pressionar longo para opções
- Animações suaves
- Cores indicativas (verde=concluído, vermelho=atrasado)

---

## SLIDE 22: Camada de Controle

### Lógica de Negócios

**O que é:**
Cérebro do aplicativo que gerencia as regras e fluxos.

**Responsabilidades:**

### 1. Gerenciamento de Estado

**Estado = Situação atual do aplicativo**

**Informações mantidas:**
- Lista de tarefas atual
- Filtros aplicados
- Tarefa sendo editada
- Modo de visualização
- Status de carregamento

**Exemplo de fluxo:**
```
Estado inicial: Lista vazia
↓
Usuário abre app
↓
Controller: Busca tarefas no banco
↓
Estado atualizado: Lista com 10 tarefas
↓
Interface atualiza automaticamente
```

### 2. Coordenação de Operações

**Quando usuário cria tarefa:**

1. Recebe dados da interface
2. Valida informações
3. Chama serviço de banco para salvar
4. Se tem lembrete, chama serviço de notificações
5. Atualiza lista na memória
6. Notifica interface para atualizar
7. Mostra mensagem de sucesso

**Quando usuário marca como concluída:**

1. Identifica qual tarefa
2. Atualiza status no banco
3. Cancela notificação agendada
4. Atualiza lista na memória
5. Interface reflete mudança

### 3. Regras de Negócio

**Validações:**
- Título não pode ser vazio
- Data do lembrete deve ser futura
- Não permite duplicatas

**Lógica condicional:**
- Se tem lembrete: agenda notificação
- Se está concluída: cancela notificação
- Se data passou: marca como atrasada

### 4. Tratamento de Erros

**Problemas possíveis:**
- Banco de dados falha
- Permissão de notificação negada
- Dados inválidos
- Dispositivo sem espaço

**Como trata:**
- Captura erro
- Log para debug
- Mostra mensagem amigável ao usuário
- Oferece alternativa quando possível

---

## SLIDE 23: Camada de Serviços

### Funcionalidades Especializadas

**O que é:**
Módulos especializados que fazem tarefas específicas, usados pelo Controller.

### 1. Serviço de Notificações

**Responsabilidades:**
- Inicializar sistema de notificações
- Solicitar permissões
- Agendar notificações
- Cancelar notificações
- Gerenciar canais (Android)

**Como funciona:**

**Inicialização (ao abrir app):**
1. Configura plugin de notificações
2. Define ícone e som padrão
3. Cria canais de notificação
4. Solicita permissões se necessário
5. Pronto para usar

**Agendar notificação:**
1. Recebe: ID, título, mensagem, data
2. Valida se data é futura
3. Converte para fuso horário correto
4. Registra no sistema operacional
5. Sistema assume responsabilidade
6. Confirma sucesso

**Cancelar notificação:**
1. Recebe ID da notificação
2. Solicita ao sistema cancelar
3. Sistema remove da fila
4. Confirma remoção

**Recursos adicionais:**
- Listar notificações pendentes
- Cancelar todas de uma vez
- Notificação imediata (para testes)
- Verificar permissões

### 2. Serviço de Banco de Dados

**Responsabilidades:**
- Abrir/criar banco de dados
- Executar operações CRUD
- Gerenciar conexão
- Fechar banco adequadamente
- Lidar com erros

**Como funciona:**

**Inicialização:**
1. Verifica se banco existe
2. Se não: cria banco novo
3. Cria tabelas necessárias
4. Se existe: abre conexão
5. Retorna referência para uso

**Inserir tarefa:**
1. Recebe objeto Tarefa
2. Converte para formato do banco
3. Gera ID automático
4. Insere na tabela
5. Retorna ID gerado

**Buscar tarefas:**
1. Monta consulta SQL
2. Executa no banco
3. Recebe linhas
4. Converte para objetos Tarefa
5. Retorna lista

**Atualizar tarefa:**
1. Recebe tarefa com modificações
2. Identifica pelo ID
3. Atualiza apenas campos alterados
4. Confirma sucesso

**Deletar tarefa:**
1. Recebe ID
2. Remove linha da tabela
3. Confirma remoção

### 3. Factory de Repositório

**O que é:**
Componente que decide qual implementação de banco usar.

**Por que existe:**
- Web não suporta SQLite
- Mobile/Desktop usam SQLite
- Web usa SharedPreferences
- Factory escolhe automaticamente

**Como decide:**

```
App inicia
↓
Factory verifica plataforma
↓
É Web? → Usa SharedPreferences
É Mobile/Desktop? → Usa SQLite
↓
Retorna implementação correta
↓
Resto do app não sabe qual foi escolhida
```

**Vantagem:**
- Código do Controller não muda
- Funciona em qualquer plataforma
- Fácil adicionar novas implementações
- Testes ficam mais simples

---

## SLIDE 24: Padrões de Projeto Utilizados

### Soluções reutilizáveis para problemas comuns

### 1. SINGLETON

**O que é:**
Padrão que garante apenas UMA instância de uma classe no aplicativo inteiro.

**Analogia:**
Como ter apenas um presidente no país. Não importa quantas vezes você pergunte "quem é o presidente?", sempre receberá a mesma pessoa.

**Onde usamos:**
- **NotificationService:** Uma única instância gerencia todas as notificações
- **DatabaseHelper:** Uma única conexão com o banco

**Por que usar:**

**Evita problemas:**
- Múltiplas inicializações (desperdício de memória)
- Configurações conflitantes
- Estado inconsistente
- Bugs difíceis de rastrear

**Garante:**
- Uma fonte de verdade
- Economia de recursos
- Configuração centralizada
- Acesso global consistente

**Como funciona:**

```
Primeira vez:
App pede NotificationService
↓
Não existe ainda
↓
Cria nova instância
↓
Guarda referência
↓
Retorna instância

Segunda vez:
App pede NotificationService
↓
Já existe!
↓
Retorna mesma instância
```

### 2. REPOSITORY

**O que é:**
Padrão que abstrai a origem dos dados, escondendo detalhes de implementação.

**Analogia:**
Como pedir comida no restaurante. Você não precisa saber:
- Onde está a cozinha
- Como é preparada
- Quais utensílios são usados
- Você só pede e recebe

**Onde usamos:**
- Acesso ao banco de dados
- Controller não sabe se é SQLite ou SharedPreferences

**Por que usar:**

**Vantagens:**
- Fácil trocar fonte de dados
- Código do Controller não muda
- Testes mais simples (mock)
- Organização clara
- Esconde complexidade

**Estrutura:**

```
┌─────────────────────┐
│     Controller      │
│  (Não sabe detalhes)│
└──────────┬──────────┘
           │
           │ pede dados
           ▼
┌─────────────────────┐
│     Repository      │
│    (Interface)      │
└──────────┬──────────┘
           │
    ┌──────┴──────┐
    │             │
    ▼             ▼
┌─────────┐  ┌─────────────────┐
│ SQLite  │  │SharedPreferences│
└─────────┘  └─────────────────┘
```

**Controller pergunta:** "Me dê todas as tarefas"
**Repository responde:** "Aqui estão" (não diz de onde veio)

### 3. FACTORY

**O que é:**
Padrão que cria objetos, decidindo qual tipo instanciar baseado em condições.

**Analogia:**
Como uma agência de viagens que escolhe transporte:
- Distância curta? → Táxi
- Distância média? → Ônibus
- Distância longa? → Avião

**Onde usamos:**
- Escolher entre SQLite e SharedPreferences
- Baseado na plataforma (Web vs Mobile)

**Por que usar:**

**Vantagens:**
- Lógica de escolha centralizada
- Fácil adicionar novos tipos
- Código limpo
- Decisão automática

**Como funciona:**

```
┌────────────────────┐
│  DatabaseHelper    │
│  precisa de        │
│  Repository        │
└─────────┬──────────┘
          │
          ▼
┌────────────────────┐
│  Factory.create()  │
│  Verifica:         │
│  Qual plataforma?  │
└─────────┬──────────┘
          │
   ┌──────┴──────┐
   │             │
   ▼             ▼
 Web?        Mobile?
   │             │
   ▼             ▼
SharedPref    SQLite
```

### 4. OBSERVER (implícito no Flutter)

**O que é:**
Padrão onde objetos "observam" mudanças e são notificados automaticamente.

**Analogia:**
Como inscrição em canal do YouTube:
- Você se inscreve (observa)
- Canal posta vídeo novo (mudança)
- Você recebe notificação (atualização)

**Onde usamos:**
- Controller notifica a interface sobre mudanças
- Interface se atualiza automaticamente

**Como funciona:**

```
Tarefa marcada como concluída
↓
Controller muda estado interno
↓
Notifica todos os observadores
↓
Interface está observando
↓
Interface atualiza tela automaticamente
↓
Usuário vê mudança instantânea
```

---

## SLIDE 25: Fluxo Completo - Criar Tarefa

### Passo a passo do que acontece

### Cenário: Usuário cria nova tarefa com lembrete

**Interação do usuário:**
1. Toca no botão "+"
2. Tela de criação abre
3. Digita título: "Reunião com cliente"
4. Digita descrição: "Apresentar proposta"
5. Seleciona data: Amanhã às 15h
6. Toca em "Salvar"

**O que acontece por trás:**

### Passo 1: Interface captura dados

```
Interface coleta:
- Título: "Reunião com cliente"
- Descrição: "Apresentar proposta"
- Lembrete: 07/10/2025 15:00
- Status: Não concluída (padrão)
```

### Passo 2: Controller recebe

```
Controller valida:
✓ Título não está vazio
✓ Data é futura
✓ Tudo OK, pode prosseguir
```

### Passo 3: Salva no banco

```
Controller → DatabaseHelper → Repository
↓
Repository.insertTodo(tarefa)
↓
SQLite insere na tabela TAREFAS
↓
Banco gera ID = 15
↓
Retorna ID para Controller
```

### Passo 4: Agenda notificação

```
Controller vê: tem lembrete!
↓
Chama NotificationService
↓
NotificationService.scheduleNotification(
  ID: 15,
  Título: "Lembrete de Tarefa",
  Corpo: "Reunião com cliente",
  Data: 07/10/2025 15:00
)
↓
Sistema operacional registra
↓
Confirma agendamento
```

### Passo 5: Atualiza interface

```
Controller busca tarefas atualizadas
↓
Notifica observadores (interface)
↓
Interface atualiza lista
↓
Nova tarefa aparece
↓
Mostra mensagem: "Tarefa criada!"
↓
Volta para tela principal
```

### Resultado final:
- Tarefa salva no banco (ID=15)
- Notificação agendada para amanhã 15h
- Lista atualizada na tela
- Usuário vê confirmação

---

## SLIDE 26: Fluxo Completo - Notificação Dispara

### O que acontece quando chega a hora

### Cenário: É 07/10/2025 às 15:00

**O que acontece:**

### Passo 1: Sistema detecta horário

```
Sistema operacional monitora relógio
↓
15:00 chegou!
↓
Busca notificações agendadas para agora
↓
Encontra: ID=15 (Reunião com cliente)
```

### Passo 2: Sistema dispara

```
Sistema cria notificação
↓
Título: "Lembrete de Tarefa"
Corpo: "Reunião com cliente"
Ícone: Logo do app
Som: Padrão
Vibração: Sim
```

### Passo 3: Aparece na tela

```
Notificação surge:
- Popup na tela (se prioridade alta)
- Ícone na barra de status
- Som toca
- Celular vibra
- LED pisca (se tiver)
```

### Passo 4: Usuário vê

**Opções do usuário:**

**Ignora:**
- Notificação fica na barra
- Pode ver depois

**Desliza para lado:**
- Remove notificação
- App não sabe

**Toca na notificação:**
- App abre
- Vai direto para a tarefa ID=15
- Mostra detalhes completos
- Usuário pode marcar como concluída

### Passo 5: Conclusão

**Se usuário marcar como concluída:**

```
Interface → Controller
↓
Controller.toggleTodo(tarefa)
↓
Atualiza no banco: isDone = true
↓
Cancela notificação (não repetir)
↓
Atualiza interface
↓
Mostra tarefa riscada
```

---

## SLIDE 27: Fluxo Completo - Deletar Tarefa

### Remoção completa e segura

### Cenário: Usuário quer deletar tarefa

**Interação:**
1. Pressiona longo na tarefa
2. Menu aparece com opção "Deletar"
3. Toca em "Deletar"
4. Diálogo de confirmação: "Tem certeza?"
5. Confirma

**O que acontece:**

### Passo 1: Confirmação de segurança

```
Interface pergunta: "Tem certeza?"
↓
Usuário confirma
↓
Interface chama Controller
```

### Passo 2: Controller coordena

```
Controller.removeTodoAt(index)
↓
Identifica ID da tarefa = 15
↓
Realiza 3 ações em sequência:
```

### Passo 3: Cancela notificação

```
NotificationService.cancelNotification(15)
↓
Sistema remove da fila
↓
Notificação não aparecerá mais
```

### Passo 4: Remove do banco

```
DatabaseHelper.deleteTodo(15)
↓
Repository executa DELETE
↓
SQLite remove linha ID=15
↓
Confirma remoção
```

### Passo 5: Atualiza interface

```
Controller busca lista atualizada
↓
Notifica observadores
↓
Interface remove item da lista
↓
Animação de saída
↓
Mensagem: "Tarefa removida"
```

### Resultado:
- Notificação cancelada ✓
- Registro deletado do banco ✓
- Item sumiu da lista ✓
- Operação completa ✓

---

## SLIDE 28: Organização de Arquivos

### Estrutura do projeto

```
projeto/
│
├── lib/                          # Código-fonte
│   │
│   ├── model/                    # Modelos de dados
│   │   └── todo_model.dart       # Estrutura da Tarefa
│   │
│   ├── view/                     # Interface visual
│   │   └── todo_screen.dart      # Tela principal
│   │
│   ├── controller/               # Lógica de negócios
│   │   └── todo_controller.dart  # Gerencia tarefas
│   │
│   ├── service/                  # Serviços especializados
│   │   ├── notification_service.dart
│   │   └── database_helper.dart
│   │
│   ├── repository/               # Acesso a dados
│   │   ├── todo_repository.dart          # Interface
│   │   ├── sqlite_todo_repository.dart   # Implementação SQLite
│   │   ├── shared_preferences_repository.dart
│   │   └── todo_repository_factory.dart  # Factory
│   │
│   └── main.dart                # Ponto de entrada
│
├── android/                      # Configurações Android
│   └── app/
│       └── src/main/
│           └── AndroidManifest.xml  # Permissões
│
├── ios/                          # Configurações iOS
│
├── docs/                         # Documentação
│
└── pubspec.yaml                  # Dependências
```

### Por que organizar assim?

**Separação de responsabilidades:**
- Cada pasta tem função específica
- Fácil encontrar código
- Manutenção simplificada

**Escalabilidade:**
- Fácil adicionar novos recursos
- Não vira bagunça
- Time trabalha em paralelo

**Legibilidade:**
- Qualquer desenvolvedor entende
- Padrão da indústria
- Documentação implícita

---

## SLIDE 29: Ciclo de Vida do Aplicativo

### O que acontece desde abrir até fechar

### 1. ABERTURA DO APP

```
Usuário toca no ícone
↓
Sistema carrega aplicativo
↓
main.dart executa
↓
Inicializações:
  - NotificationService.initialize()
  - DatabaseHelper abre banco
  - Configura rotas
  - Prepara interface
↓
Tela principal carrega
↓
Controller.loadTodos() busca dados
↓
Interface exibe lista
↓
App pronto para uso
```

### 2. APP EM USO

```
Usuário interage
↓
Cada ação:
  - Capturada pela interface
  - Processada pelo controller
  - Pode acessar banco
  - Pode agendar notificação
  - Interface atualiza
↓
Ciclo contínuo
```

### 3. APP EM BACKGROUND

```
Usuário aperta Home
ou
Abre outro app
↓
App vai para background
↓
Mantém na memória (se possível)
↓
Notificações continuam funcionando
↓
Banco permanece fechado (economia)
↓
Aguardando voltar
```

### 4. APP RETORNA

```
Usuário volta ao app
↓
Sistema restaura
↓
Verifica mudanças
↓
Atualiza dados se necessário
↓
Continua de onde parou
```

### 5. FECHAMENTO

```
Sistema precisa de memória
ou
Usuário força fechamento
↓
App é encerrado
↓
Banco fecha adequadamente
↓
Estado salvo
↓
Notificações agendadas permanecem
↓
App removido da memória
```

---

## SLIDE 30: Segurança e Boas Práticas

### Cuidados importantes

### 1. SEGURANÇA DE DADOS

**Banco de dados:**
- Armazenamento interno (privado)
- Outros apps não acessam
- SQLite não tem criptografia nativa
- Para dados sensíveis: usar plugin de criptografia

**Notificações:**
- Não exibir dados sensíveis no texto
- Usuário pode bloquear
- Respeitar privacidade

**Permissões:**
- Pedir apenas necessárias
- Explicar por que precisa
- Respeitar negativa do usuário

### 2. PERFORMANCE

**Banco de dados:**
- Usar índices em buscas frequentes
- Limitar resultados quando possível
- Fechar conexões adequadamente
- Evitar consultas na thread principal

**Notificações:**
- Não abusar (spam = desinstalação)
- Cancelar quando não necessárias
- Usar prioridades corretas

**Memória:**
- Não carregar tudo de uma vez
- Paginação em listas grandes
- Limpar cache periodicamente

### 3. EXPERIÊNCIA DO USUÁRIO

**Feedback:**
- Sempre informar o que está acontecendo
- Indicadores de carregamento
- Mensagens de confirmação
- Animações suaves

**Erros:**
- Mensagens amigáveis (não técnicas)
- Oferecer solução quando possível
- Log para desenvolvedor
- Não crashar o app

**Offline:**
- App funciona sem internet
- Dados já estão no dispositivo
- Sincronizar quando online (se aplicável)

### 4. MANUTENIBILIDADE

**Código limpo:**
- Nomes descritivos
- Funções pequenas e focadas
- Comentários quando necessário
- Padrões consistentes

**Testes:**
- Testar funcionalidades críticas
- Simular erros
- Validar em diferentes dispositivos
- Testes automatizados

**Documentação:**
- Explicar decisões arquiteturais
- Comentar código complexo
- README atualizado
- Exemplos de uso

---

## SLIDE 31: Evolução e Melhorias Futuras

### Como expandir o sistema

### NOTIFICAÇÕES

**Recursos avançados:**

**Notificações recorrentes:**
- Diária, semanal, mensal
- Repetir até marcar como concluído
- Personalizar intervalo

**Ações na notificação:**
- Botão "Concluir" direto
- Botão "Adiar por 10 minutos"
- Abrir categoria específica

**Notificações inteligentes:**
- Baseadas em localização
- Adaptar horário ao uso do app
- Priorizar por importância

**Push notifications:**
- Compartilhar tarefas entre usuários
- Notificar sobre colaborações
- Lembretes de equipe

### PERSISTÊNCIA

**Sincronização na nuvem:**
- Backup automático
- Sincronizar entre dispositivos
- Recuperação de dados

**Exportação/Importação:**
- Exportar para PDF
- Backup em arquivo
- Importar de outras fontes

**Banco de dados otimizado:**
- Índices em todas as buscas
- Compressão de dados antigos
- Limpeza automática

### RECURSOS NOVOS

**Categorias:**
- Organizar tarefas por tipo
- Cores diferentes
- Filtros por categoria

**Prioridades:**
- Alta, média, baixa
- Ordenar por prioridade
- Notificações diferentes

**Subtarefas:**
- Dividir tarefas grandes
- Checklist interno
- Progresso em %

**Anexos:**
- Fotos
- Áudios
- Documentos

**Compartilhamento:**
- Enviar tarefa por WhatsApp
- Compartilhar lista
- Trabalho em equipe

---

## SLIDE 32: Conclusão

### Recapitulação dos conceitos

### NOTIFICAÇÕES

**Local Notifications:**
- Geradas no próprio dispositivo
- Não precisam de internet
- Ideais para lembretes pessoais
- Simples de implementar

**Push Notifications:**
- Enviadas de servidor
- Requerem infraestrutura
- Alcance global
- Para comunicação entre usuários

### PERSISTÊNCIA

**Armazenamento Interno:**
- Privado e seguro
- Para dados do app
- Deletado ao desinstalar

**Armazenamento Externo:**
- Público e compartilhável
- Para fotos, documentos
- Sobrevive à desinstalação

**Métodos:**
- Chave-Valor: Configurações simples
- SQLite: Dados estruturados
- Arquivos: Documentos e mídia

### ARQUITETURA

**Camadas:**
- Apresentação: Interface visual
- Controle: Lógica de negócios
- Serviços: Funcionalidades especializadas
- Dados: Persistência

**Padrões:**
- Singleton: Uma instância
- Repository: Abstração de dados
- Factory: Criação inteligente
- Observer: Reatividade

### BENEFÍCIOS

**Para o usuário:**
- App funciona offline
- Não perde dados
- Recebe lembretes
- Experiência fluida

**Para o desenvolvedor:**
- Código organizado
- Fácil manutenção
- Escalável
- Testável

### PRÓXIMOS PASSOS

1. Entender conceitos fundamentais
2. Praticar com exemplos simples
3. Estudar padrões de projeto
4. Implementar projeto real
5. Aprender boas práticas
6. Evoluir gradualmente

---

## SLIDE 33: Recursos para Aprendizado

### Onde aprender mais

**Documentação oficial:**
- Flutter: https://flutter.dev
- SQLite: https://sqlite.org
- Firebase: https://firebase.google.com

**Conceitos fundamentais:**
- Padrões de projeto
- Arquitetura de software
- SQL básico
- Mobile development

**Prática:**
- Pequenos projetos
- Tutoriais guiados
- Desafios de código
- Open source

**Comunidade:**
- Stack Overflow
- Reddit r/FlutterDev
- Discord/Telegram grupos
- GitHub issues

---

## RESUMO DA IMPLEMENTAÇÃO NO PROJETO

### O que foi implementado no TODO App

**NOTIFICAÇÕES:**
- ✅ Local Notifications completas e funcionais
- ✅ NotificationService (Singleton) gerencia tudo
- ✅ Agendamento automático ao criar tarefa
- ✅ Cancelamento ao deletar ou concluir
- ✅ Suporte Android e iOS
- ✅ Permissões configuradas
- ✅ Tratamento de erros
- ❌ Push Notifications (não implementado - apenas conceito teórico)

**PERSISTÊNCIA:**
- ✅ Dual-storage: SQLite (mobile) + SharedPreferences (web)
- ✅ Padrão Repository abstrai implementação
- ✅ Factory escolhe automaticamente por plataforma
- ✅ Banco SQLite com tabela "todos"
- ✅ CRUD completo (Create, Read, Update, Delete)
- ✅ Conversões automáticas (boolean↔int, datetime↔string)
- ✅ IDs auto-incrementais
- ✅ Armazenamento interno privado

**ARQUITETURA:**
- ✅ Separação em camadas (View, Controller, Service, Data)
- ✅ Padrão Singleton (NotificationService, DatabaseHelper)
- ✅ Padrão Repository (abstração de dados)
- ✅ Padrão Factory (criação inteligente)
- ✅ TodoModel com métodos de conversão
- ✅ Organização clara de arquivos
- ✅ Código testável e manutenível

**FUNCIONALIDADES:**
- ✅ Criar tarefas com título, descrição e lembrete
- ✅ Editar tarefas existentes
- ✅ Marcar como concluída
- ✅ Deletar tarefas
- ✅ Notificações agendadas automaticamente
- ✅ Persistência automática
- ✅ Funciona offline
- ✅ Multiplataforma (Android, iOS, Web, Desktop)

### Tecnologias utilizadas:

**Notificações:**
- Plugin: `flutter_local_notifications`
- Timezone: `timezone` package
- Permissões Android 13+

**Persistência:**
- SQLite: `sqflite` package
- SharedPreferences: `shared_preferences` package
- JSON: `dart:convert`

**Arquitetura:**
- State Management: Provider (ChangeNotifier)
- Flutter SDK
- Dart language

---

## FIM DO MATERIAL TEÓRICO

Este documento apresentou todos os conceitos de forma puramente teórica (sem código), incluindo explicações detalhadas sobre como esses conceitos foram implementados no projeto TODO App real.
