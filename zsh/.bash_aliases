alias ls=lsReplacement
alias ll=ll
alias la=la
alias cls='clear'
alias gg='lazygit'
alias lg='lazygit'
alias glt='mrglab'
alias npk='npx npkill'
alias zsh-alias='nvim $DOTFILES/zsh/.bash_aliases'
alias swap_del='rm -rf ~/.local/state/nvim/swap/*'
alias kiro='kiro-cli'
alias imgcat='wezterm imgcat'
alias mmdc='npx -p @mermaid-js/mermaid-cli mmdc'
alias pos='posting --collection ~/projects/disney/queries --env qa'

alias mac-keys='bat $DOTFILES/skhd/skhdrc'
alias mks='mac-keys | fzf'
alias sss='ss-status'

# Git
alias gb='git branch | fzf | xargs git checkout'
alias git-current-branch="git branch | grep \* | cut -d ' ' -f2"
alias gaa='git add .'
alias gp='git_pull_and_install'

# Zsh
alias up_alias='nvim $DOTFILES/zsh/.bash_aliases'
alias up_zsh='nvim $DOTFILES/zsh/.zshrc'
alias up_zsh_fold='nvim $DOTFILES/zsh'

# Node (projects)
alias nps='npm start || pnpm run dev'
alias tc='npm run type-check'
alias tt='npm run test'
alias tw='npm run test:watch'
alias tws='npm run test:watch -- --silent'
alias gq="npm run gql:gen && ./node_modules/.bin/prettier --write 'src/shared/graphql/**/*.{js,ts,tsx,jsx,scss}'"
alias ci='$PWD/node_modules/.bin/npm-run-all prettier lint:fix stylelint:fix type-check'
alias outdated='npx npm-check-updates -i --format group'

# Jira
alias jlm='jira issue list -a$(jira me)'

# Brew
alias brewup='brew upgrade $(brew outdated $(brew leaves) $(brew list --cask) | gum choose --no-limit)'

# _set_env_var FILE VAR VALUE -> replace VAR line in FILE (or append), preserving other vars
function _set_env_var {
	local env_file="$1" var="$2" value="$3"
	if [ -f "$env_file" ] && grep -q "^${var}=" "$env_file"; then
		local tmp
		tmp=$(mktemp)
		VAR="$var" VALUE="$value" awk '
			index($0, ENVIRON["VAR"] "=") == 1 { print ENVIRON["VAR"] "=" ENVIRON["VALUE"]; next }
			{ print }
		' "$env_file" >"$tmp" && mv "$tmp" "$env_file"
	else
		echo "${var}=${value}" >>"$env_file"
	fi
}

# tok -> update ID_TOKEN in project .env.local and API_TOKEN in the queries qa.local.env
function tok {
	token=$(gum input --password --char-limit 9999 --placeholder "paste token...")
	if [ -n "$token" ]; then
		_set_env_var ".env.local" ID_TOKEN "$token"
		echo "token updated in $PWD/.env.local"
		local qa_file="$HOME/projects/disney/queries/qa.local.env"
		if [ -f "$qa_file" ]; then
			_set_env_var "$qa_file" API_TOKEN "$token"
			echo "token updated in $qa_file"
		fi
	fi
}

# take -> create a dir & cd to it
function take {
	mkdir -p "$1"
	cd "$1" || exit
}

# gpb -> push current branch into origin
function gpb {
	local curr_branch
	curr_branch=$(git-current-branch)
	git push origin "$curr_branch" "$@"
}

# gpbf -> force with lease & don't verify push current branch into origin
function gpbf {
	local curr_branch
	curr_branch=$(git-current-branch)
	git push origin "$curr_branch" --no-verify --force-with-lease
}

# gmr -> fetch remote MR branch to review & checkout into it
function gmr {
	git fetch "$1" merge-requests/"$2/head:mr-$1-$2"
	git checkout mr-"$1-$2"
}

# fun -> search & prints a custom func name
function fun {
	cat <"$HOME"/.dotfiles/zsh/.bash_aliases | grep -A"${2:-1}" "$1" | bat || less
}

# zsh_init_mes -> measures the time that zsh takes to start
function zsh_init_mes {
	# seq prints sequences of numbers. We use it with for .. in loop to run the commands 10 times
	# time is a utility command to execute a command and then print out time used
	# -i running zsh in interactive mode - meaning we can run (or pass) commands to it to execute
	# -c tells zsh to take the next part which is exit as a command to execute, not as a parameter

	for _ in $(seq 1 10); do /usr/bin/time zsh -i -c exit; done
}

function lsReplacement {
	if command -v eza &>/dev/null; then
		eza --icons --sort=ext "$@"
	elif command -v exa &>/dev/null; then
		exa --icons --sort=ext "$@"
	else
		ls --color=always "$@"
	fi
}

function ll {
	if command -v eza &>/dev/null; then
		eza -lh --icons --sort=ext "$@"
	elif command -v exa &>/dev/null; then
		exa -lh --icons --sort=ext "$@"
	else
		ls -l --color=always "$@"
	fi
}

function la {
	if command -v eza &>/dev/null; then
		eza -lha --icons --sort=ext "$@"
	elif command -v exa &>/dev/null; then
		exa -lha --icons --sort=ext "$@"
	else
		ls -la --color=always "$@"
	fi
}

function lt {
	if command -v eza &>/dev/null; then
		eza --tree --icons --sort=ext "$@"
	elif command -v exa &>/dev/null; then
		exa --tree --icons --sort=ext "$@"
	else
		tree "$@"
	fi
}

function git_pull_and_install {
	# Extract only the dependency sections of package.json (ignores version, scripts, etc.)
	deps_before=$(git show HEAD:package.json 2>/dev/null | jq -S '{dependencies, devDependencies, peerDependencies, optionalDependencies}' 2>/dev/null)

	git pull

	deps_after=$(jq -S '{dependencies, devDependencies, peerDependencies, optionalDependencies}' package.json 2>/dev/null)

	if [[ "$deps_before" != "$deps_after" ]]; then
		packageManager=$(gum confirm "Install new packages?" && gum choose "npm" "pnpm" "yarn")
		if [[ $packageManager ]]; then
			"$packageManager" install
		fi
	fi
}

# yy -> yazi
function yy() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		builtin cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}

# notes -> open notes folder
# notes new -> creates new note and open it
function notes() {
	p="$HOME/notes/"

	cd "$p" || exit

	if [ -n "$1" ] && [ "$1" = "new" ]; then
		d="$(date +"%y_%m_%d")"
		n="$(ls -l | wc -l | xargs)"
		count=$((n + 1))
		filename="note${count}_${d}.md"
		touch "$filename"
		nvim "$filename"
	else
		nvim .
	fi

}

# mentoria -> open notes folder
alias ment='mentoria'
function mentoria() {
	base_path="$HOME/mentorias"
	selected_dir=$(fd --type d --max-depth 1 --base-directory "$base_path" . | fzf --prompt="Select a directory: " --preview="eza -lh --icons --sort=ext $base_path/{}")

	if [ -n "$selected_dir" ]; then
		cd "$base_path"/"$selected_dir" || exit
		nvim "$base_path"/"$selected_dir"

	else
		echo "No directory selected. Exiting."
	fi

}

#
function dw() {
	WORKSPACE="myworkspace"
	TAB1_PATH="$HOME/projects/disney/maestro"
	TAB2_PATH="$HOME/projects/disney/milestone_insight"

	# Switch/create workspace
	wezterm cli rename-workspace "$WORKSPACE"

	# Make the current tab go to TAB1_PATH
	wezterm cli spawn --cwd "$TAB1_PATH"
	wezterm cli set-tab-title --pane-id 1 "Maestro"

	# Create second tab and set its path
	wezterm cli spawn --cwd "$TAB2_PATH"
	wezterm cli set-tab-title --pane-id 2 "MI"

	wezterm cli kill-pane --pane-id 0

}

# cd into a worktree picked by bin/wkt
wkt() {
	local dir
	dir=$(command wkt) && cd "$dir"
}
