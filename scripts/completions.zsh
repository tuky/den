_den() {
  case $CURRENT in
    2) compadd -- show status update switch format check help ;;
    3) [[ $words[2] == switch ]] && compadd -- macbook ;;
  esac
}
compdef _den den

_den_gh() {
  setopt localoptions extendedglob
  if (( CURRENT == 4 )) && [[ $words[2] == repo && $words[3] == clone &&
      $PREFIX == [[:alnum:]][[:alnum:]-]#/[[:alnum:]_.-]# ]]; then
    local owner=${PREFIX%%/*} repos
    repos=$(gh api graphql --paginate -F owner="$owner" -f query='
      query($owner: String!, $endCursor: String) {
        repositoryOwner(login: $owner) {
          repositories(first: 100, after: $endCursor) {
            nodes { name }
            pageInfo { hasNextPage endCursor }
          }
        }
      }' --jq '.data.repositoryOwner.repositories.nodes[].name' 2>/dev/null)
    if [[ -n $repos ]]; then
      compset -P '*/'
      compadd -- "${(@f)repos}"
      return
    fi
  fi
  _gh "$@"
}
compdef _den_gh gh

autoload -Uz bashcompinit && bashcompinit
complete -o nospace -C terraform terraform
_den_docker_compose() {
  words=(docker compose "${words[@]:1}")
  (( CURRENT++ ))
  _docker
}
compdef _den_docker_compose docker-compose
compdef _gnu_generic yq
