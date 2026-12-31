# Meu 2027

Aplicação Android com as metas de 2027. Cada meta tem um peso e todas somam 100%. No fim do ano vês que percentagem do que prometeste foi feita. Tudo fica guardado no telemóvel, sem conta e sem internet.

## Instalar

1. Copia `build/app/outputs/flutter-apk/app-release.apk` para o telemóvel.
2. Abre o ficheiro e autoriza a instalação quando o Android pedir.
3. Na primeira abertura, autoriza as notificações.

Se os avisos não chegarem, abre Mais, Definições, Notificações e envia um aviso de teste. A mesma página explica como tirar a aplicação da poupança de bateria.

## Cópia de segurança

As fotos e os registos só existem no telemóvel. Se o perderes ou desinstalares a aplicação, sem cópia perdes tudo.

- **Guardar:** Mais, Definições, Exportar cópia. Envia o ficheiro para o teu email ou Drive.
- **Recuperar:** Mais, Definições, Importar cópia. Substitui tudo o que está na aplicação.

## Desenvolver

```
flutter test
flutter analyze
flutter build apk --release
```

O desenho e o plano estão em `docs/superpowers/`. A versão para instalar está assinada com a chave de testes deste computador. Uma atualização feita noutro computador obriga a desinstalar primeiro, por isso exporta uma cópia antes.
