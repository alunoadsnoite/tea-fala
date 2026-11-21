# Sugestões de Implementação — TEA Fala

> Documento de propostas técnicas para evolução do app de comunicação aumentativa e alternativa (CAA).

---

## 1. Modo Emergência / Botão de Socorro

### Problema
Em crises de ansiedade ou sobrecarga sensorial, a pessoa pode precisar de comunicação rápida sem precisar montar frases.

### Implementação sugerida
Adicionar um **FloatingActionButton** persistente com ícone de SOS que:
- Toca uma mensagem de emergência pré-gravada: "Preciso de ajuda agora"
- Aumenta volume do TTS temporariamente
- Usa uma cor vibrante mas não agressiva (vermelho com animação suave)
- Ao clicar, abre uma tela simplificada com 3 opções:
  - "Estou em perigo"
  - "Preciso de ajuda"
  - "Estou perdido"

### Arquivo a modificar
`lib/main.dart` — adicionar botão flutuante na home:
```dart
floatingActionButton: FloatingActionButton.extended(
  onPressed: () => _sosMode(context),
  icon: const Icon(Icons.emergency),
  label: Text(tr.t('sos')),
  backgroundColor: Colors.red.shade700,
),
```

---

## 2. Personalização de Ícones

### Problema
Cada pessoa com TEA tem necessidades diferentes. Os 54 ícones fixos podem não cobrir todos os cenários.

### Implementação sugerida
Criar uma tela **"Meus Ícones"** onde o usuário pode:
- Adicionar ícone personalizado (emoji + texto)
- Gravar áudio próprio para o ícone (já existe `AudioRecordService`!)
- Organizar ícones por categoria
- Editar ou excluir ícones existentes

### Arquivos
- Novo: `lib/presentation/screens/custom_icons_screen.dart`
- Modificar: `lib/data/repositories/custom_audio_repository.dart` — estender para armazenar metadados (emoji, categoria, ordem)

### Exemplo de modelo
```dart
class CustomCommunicationItem {
  final String id;
  final String emoji;
  final String nameKey;
  final String categoryId;
  final int order;
  final String? customAudioPath;
}
```

---

## 3. Modo Foco / Redução de Estímulos

### Problema
Ambientes com muito ruído visual podem ser avassaladores. Algumas pessoas com TEA são hipersensíveis a estímulos.

### Implementação sugerida
- Toggle nas Configurações: **"Modo Foco"**
- Quando ativado:
  - Remove animações (já há `TextScaler.noScaling` — estender para todos)
  - Simplifica transições de tela (fade-in sem movimento)
  - Remove sons de clique de navegação
  - Aumenta contraste das bordas dos ícones
  - Usa fundo sólido ao invés de gradientes

### Arquivos
- `lib/core/theme/app_theme.dart` — criar variantes sem animação
- `lib/core/theme/theme_service.dart` — adicionar flag `focusMode`

---

## 4. Histórico de Frases Persistent

### Problema
O `PhraseHistoryService` existe mas pode ser melhorado.

### Implementação sugerida
- Mostrar as **últimas 5 frases** na tela principal como chips clicáveis
- Ao tocar no chip, reproduz imediatamente o áudio
- Permite fixar (pin) uma frase no topo
- Botão "Limpar histórico" na tela de frases

### Melhoria no `frase_screen.dart`:
```dart
// Mostrar chips no topo da tela
Wrap(
  children: _historico.take(5).map((item) => ActionChip(
    label: Text(item.text),
    onPressed: () => _usarFraseHistorico(item),
  )).toList(),
)
```

---

## 5. Velocidade de Fala Ajustável

### Problema
A velocidade atual é fixa e pode ser muito rápida ou muito lenta para diferentes usuários.

### Implementação sugerida
Adicionar slider nas Configurações:
- Velocidade: 0.5x a 2.0x
- Tom:grave/normal/agudo
- Mostrar preview ao arrastar o slider

### Arquivos
- `lib/core/theme/tts_service.dart` — expor método `setRate(double)` e `setPitch(double)`
- `lib/presentation/screens/settings_screen.dart` — adicionar sliders

---

## 6. Exportação de Configurações

### Problema
Trocar de aparelho ou reinstalar o app perde todas as preferências.

### Implementação sugerida
- Botão "Exportar configurações" → salva um JSON com:
  - Tema escolhido
  - Idioma
  - Velocidade TTS
  - Modo foco
  - Ícones personalizados
  - Histórico de frases
- Botão "Importar configurações" → lê o JSON
- Formato compatível entre versões

### Arquivos
- `lib/data/repositories/settings_export_import_service.dart` (já existe — expandir)
- Novo botão em `settings_screen.dart`

---

## 7. Suporte a Múltiplos Usuários / Perfis

### Problema
Um tablet pode ser compartilhado entre irmãos, na escola, ou em terapia. Cada pessoa tem suas preferências.

### Implementação sugerida
- Tela de seleção de perfil ao abrir o app
- Cada perfil guarda: tema, velocidade, frases, ícones customizados
- Perfis são independentes
- PIN simples para proteger perfil (opcional)

### Arquivos
- Novo: `lib/core/profile/profile_service.dart`
- Novo: `lib/presentation/screens/profile_screen.dart`
- Modificar `main.dart` para mostrar tela de perfis se houver mais de um

---

## 8. Modo Letra Grande / Baixa Visão

### Problema
Alguns usuários têm baixa visão junto com o TEA.

### Implementação sugerida
- Toggle **"Letra Grande"** nas Configurações
- Quando ativo:
  - Aumenta tamanho da fonte dos rótulos para 24sp
  - Aumenta tamanho dos emojis para 64px
  - Diminui densidade do grid (menos ícones por tela)
  - Aumenta espaçamento entre ícones

### Arquivos
- `lib/presentation/widgets/communication_button.dart` — parametrizar tamanhos
- `lib/core/theme/theme_service.dart` — adicionar `largeText` flag

---

## 9. TTS Offline Premium (Google TTS)

### Problema
O TTS depende da voz do sistema. Qualidade varia por aparelho.

### Implementação sugerida
- Detectar se Google TTS está instalado e atualizado
- Se disponível, usar a melhor voz em PT-BR
- Mostrar nas Configurações: "Qualidade da voz: Alta / Média / Baixa"
- Explicar como melhorar (instalar Google TTS da Play Store)

### Arquivos
- `lib/core/theme/tts_service.dart` — adicionar detecção de qualidade

---

## 10. Tutorial de Primeiro Acesso

### Problema
Pais/cuidadores podem não saber como usar o app.

### Implementação sugerida
- Na primeira abertura, mostrar 3 telas de onboarding:
  1. "Toque nos ícones para ouvir as palavras"
  2. "Monte frases adicionando ícones"
  3. "Configure o app nas Configurações"
- Usar `shared_preferences` para flag `onboardingComplete`
- Permitir pular ou reexibir depois

### Arquivos
- Novo: `lib/presentation/screens/onboarding_screen.dart`
- `lib/main.dart` — checar flag antes de mostrar HomeScreen

---

## Priorização sugerida

| # | Feature | Complexidade | Impacto |
|---|---------|--------------|---------|
| 1 | Modo Emergência | ⭐⭐ | 🔴 Alto |
| 2 | Personalização de Ícones | ⭐⭐⭐ | 🔴 Alto |
| 3 | Modo Foco | ⭐⭐ | 🟡 Médio |
| 4 | Histórico de Frases (melhorias) | ⭐ | 🟡 Médio |
| 5 | Velocidade de Fala | ⭐ | 🟢 Baixo |
| 6 | Exportação/Importação | ⭐⭐ | 🟢 Baixo |
| 7 | Múltiplos Perfis | ⭐⭐⭐⭐ | 🟡 Médio |
| 8 | Modo Letra Grande | ⭐⭐ | 🟢 Baixo |
| 9 | TTS Offline Premium | ⭐⭐ | 🟡 Médio |
| 10 | Tutorial de Primeiro Acesso | ⭐ | 🟢 Baixo |

---

## Próximos passos

Qual feature você quer que eu implemente primeiro? Posso começar criando a estrutura de arquivos e o código para qualquer uma das opções acima.