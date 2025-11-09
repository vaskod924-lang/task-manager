# create repo and push current folder
cd C:\Users\vk345\task-manager
git config user.name "vaskod924"
git config user.email "vaskod924@gmai.com"
# if repo not initialized:
git init
git add .
git commit -m "Initial commit"
git branch -M main

# create GitHub repo and push (public or use --private)
gh repo create vaskod924/task-manager --public --source=. --remote=origin --push