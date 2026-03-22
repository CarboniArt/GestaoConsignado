# 🏦 Gestão de Consignado (app gestor + app cliente)

> Aplicativos desenvolvidos de acordo com preferências do cliente como, por exemplo, apps separados. Possui o objetivo de otimizar o fluxo de trabalho de vendas de crédito consignado, permitindo a gestão eficiente de clientes, vendedoras e o acompanhamento de metas em tempo real.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Status](https://img.shields.io/badge/Status-Público-green?style=for-the-badge)

**Solicitante:** Thiago Gomes

---

## 📱 Sobre o Aplicativo principal (gestor)

O sistema atua como uma ponte entre gestores e vendedoras, integrando-se ao Firebase para fornecer dados atualizados instantaneamente. O foco principal é o controle de formalizações de contratos, oferecendo ferramentas específicas para cada nível de acesso.

---

## ✨ Funcionalidades

### 👔 Módulo do Gestor
- **Painel de Indicadores** — Visualização da receita atual, total de clientes formalizados e pendentes
- **Gestão de Metas** — Definição e acompanhamento de metas financeiras com barra de progresso dinâmica
- **Controle de Clientes** — Cadastro, edição e exclusão de clientes com atribuição direta a vendedoras
- **Monitoramento de Formalizações** — Acompanhamento detalhado do status de cada contrato (Pendente, Concluído, Documento Ilegível, etc.)

### 👩‍💼 Módulo da Vendedora
- **Carteira de Clientes** — Listagem organizada por status: Pendentes, Formalizados e Todos
- **Integração com WhatsApp** — Botão de contato direto com mensagem pré-definida para agilizar a formalização
- **Indicadores Pessoais** — Visualização da receita gerada e contagem de clientes em cada etapa do funil

### 🔐 Segurança e Acesso
- **Autenticação** — Login e registro via e-mail e senha com Firebase Auth
- **Níveis de Acesso** — O sistema identifica se o usuário é **Gestor** ou **Vendedora** e direciona para a interface correspondente

---

## 🛠️ Tecnologias

| Tecnologia | Uso |
|------------|-----|
| Flutter / Dart | Framework mobile |
| Cloud Firestore | Banco de dados NoSQL em tempo real |
| Firebase Auth | Autenticação de usuários |
| url_launcher | Integração com WhatsApp e chamadas |

---

## 📂 Estrutura
```
lib/
├── models/
│   └── cliente.dart              # Modelos de dados para Clientes e Usuários
├── service/
│   └── firebase_service.dart     # Lógica de comunicação e regras do Firestore
└── pages/
    ├── login_page.dart           # Interface de autenticação
    ├── gestor_home.dart          # Painel administrativo e métricas
    ├── vendedora_home.dart       # Gestão de carteira e contato via WhatsApp
    └── formalizacoes_page.dart   # Controle detalhado de status de contratos
```

---

## 🚀 Como Executar

**Pré-requisitos:** Flutter SDK e projeto Firebase configurado.
```bash
# Clone o repositório
git clone https://github.com/CarboniArt/nome-do-repositorio.git
cd nome-do-repositorio

# Instale as dependências
flutter pub get

# Execute o app
flutter run
```

> Adicione o `google-services.json` em `android/app/` antes de rodar.

---

## 👨‍💻 Autor

<table>
  <tr>
    <td align="center">
      <a href="https://github.com/CarboniArt">
        <img src="https://github.com/CarboniArt.png" width="80px" style="border-radius:50%"/><br/>
        <sub><b>Arthur Linzing</b></sub>
      </a>
    </td>
  </tr>
</table>