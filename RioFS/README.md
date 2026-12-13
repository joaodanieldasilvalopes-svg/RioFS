# RIO FLIGHT / RioFS

Diretório central das edições do simulador de JOA Productions.

| Edição | Plataforma | Referência | Estado no repositório |
|---|---|---|---|
| [HTML](HTML/README.md) | PC / navegador WebGL | 4.2.7.2.1 | Aguardando importação do pacote completo |
| [Unreal](Unreal/README.md) | PC / Unreal Engine 5.9 | 0.3 Alpha | Aguardando importação do projeto completo |
| [Legacy](Legacy/README.md) | Java ME / Nokia | Série 1.5.x | Aguardando arquivos originais |
| [Consoles](Consoles/README.md) | PS Vita e futuras plataformas | Série 0.5.x do Vita | Aguardando arquivos originais |

## Importação inicial

O script [Importar-Versao.ps1](../Tools/Importar-Versao.ps1) copia o pacote local completo para a pasta da edição e faz commit/push. Requer Git for Windows, tar.exe e permissão de escrita. O repositório é público: confirme os direitos de distribuição dos recursos antes de publicar. Arquivos individuais grandes devem usar Git LFS ou Releases. Nenhuma versão é declarada disponível antes da transferência real.
