####
# Common functions
#
# To use, add ". ~/path/to/bash.sh" to .bashrc or .bash_profile
# The "." is equivalent to "source", but may also work for other shells besides bash
####

# Find in File
function fif() {
        echo "Searching recusively for string $1:"
        find . -exec grep $1 '{}' \; -print
}

# Find File
alias ff="find . -type f -name"

# Shortcut to paginate make output while preserving color codings
makeless() {
    unbuffer make $@ |& less -r
}

