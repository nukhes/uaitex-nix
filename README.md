# uaitex-nix

Flake para o [UaiTex](https://uaitex.uaifisica.com.br/), editor LaTeX gratuito com visualização de PDF lado a lado e compilação offline, criado por Filipe H. C. Menezes (Uai Física), a versão disponilizada é baixada direto do site oficial, nosso trabalho é só ajustar pra ficar redondo no Nix.

## Uso avulso

Requer Nix com `nix-command` e `flakes` habilitados:

```sh
nix run github:nukhes/uaitex-nix
```

## Uso no sistema (Flakes)

Adicione o repositório nos `inputs` do seu `flake.nix`:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    uaitex.url = "github:nukhes/uaitex-nix";
  };

  outputs = { nixpkgs, ... }@inputs: {
    nixosConfigurations.SEU_HOST = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [ ./configuration.nix ];
    };
  };
}
```

### Via pacote direto

No `configuration.nix`:

```nix
environment.systemPackages = [
  inputs.uaitex.packages.x86_64-linux.default
];
```

Ou no Home Manager (`home.nix`):

```nix
home.packages = [
  inputs.uaitex.packages.x86_64-linux.default
];
```

### Via overlay

```nix
nixpkgs.overlays = [ inputs.uaitex.overlays.default ];
nixpkgs.config.allowUnfree = true;

environment.systemPackages = [ pkgs.uaitex ];
```

## Atualização

Para atualizar versão e hash a partir da página oficial temos um script que usa regex, eu honestamente pensei em deixar isso rodar no actions sozinho, mas seria melhor alguém testar antes de mandar o update pra geral, se você perceber uma release nova sinta-se a vontade pra abrir um PR.

```sh
./update.sh
```

## Referências

- Site oficial: https://uaitex.uaifisica.com.br/
- Repositório: https://github.com/nukhes/uaitex-nix
- Arquitetura: `x86_64-linux`
