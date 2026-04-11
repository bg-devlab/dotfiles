# Git Push Shortcut with comment
gpsh() {
    if [ -z "$1" ]; then
        echo "Error: Please provide a commit message."
        echo "Usage: gpsh \"your message here\""
        return 1
    fi

    git add .
    git commit -m "$1"
    git push
}
