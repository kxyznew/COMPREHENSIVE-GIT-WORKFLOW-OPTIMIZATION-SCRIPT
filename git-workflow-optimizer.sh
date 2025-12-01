#!/bin/bash
# git-workflow-optimizer.sh
# Advanced Git workflow automation based on modern best practices
# Alternative to messy merge-based workflows
# Created by: Mike Stirling (KXYZNEW@GMAIL.COM)

set -euo pipefail

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Logging
LOG_FILE="git_workflow_$(date +%Y%m%d_%H%M%S).log"
exec 3>&1 4>&2
exec > >(tee -a "$LOG_FILE") 2>&1

# Header
header() {
    echo -e "\n${BLUE}=== $1 ===${NC}"
    echo -e "${CYAN}$(date)${NC}"
}

# Error handling
error_exit() {
    echo -e "${RED}❌ Error: $1${NC}" >&2
    echo -e "${YELLOW}Check log file: $LOG_FILE${NC}" >&2
    exit 1
}

# Check prerequisites
check_prerequisites() {
    header "Checking Prerequisites"
    
    if ! command -v git &> /dev/null; then
        error_exit "Git is not installed. Please install Git first."
    fi
    
    if ! git rev-parse --git-dir &> /dev/null; then
        error_exit "Not a Git repository. Run this script inside a Git repo."
    fi
    
    echo -e "${GREEN}✓ Git installed and in repository${NC}"
    
    # Check Git version (need at least 2.23 for some features)
    GIT_VERSION=$(git --version | awk '{print $3}')
    echo -e "Git version: ${GIT_VERSION}"
}

# Interactive menu
show_menu() {
    header "Git Workflow Optimizer"
    echo -e "${YELLOW}Choose your optimization strategy:${NC}"
    echo ""
    echo "1. ${GREEN}Clean Rebase Workflow${NC} - Linear history with rebase"
    echo "2. ${GREEN}Cherry-Pick Mastery${NC} - Selective commit application"
    echo "3. ${GREEN}Interactive Rebase${NC} - Rewrite commit history"
    echo "4. ${GREEN}Branch Housekeeping${NC} - Clean up stale branches"
    echo "5. ${GREEN}Commit Message Standardization${NC} - Enforce conventions"
    echo "6. ${GREEN}Smart Merge Alternatives${NC} - Better than git merge"
    echo "7. ${GREEN}Workflow Analysis${NC} - Audit current Git practices"
    echo "8. ${GREEN}Full Optimization${NC} - Apply all best practices"
    echo "9. ${GREEN}Exit${NC}"
    echo ""
}

# Option 1: Clean Rebase Workflow
clean_rebase_workflow() {
    header "Clean Rebase Workflow"
    
    echo -e "${YELLOW}This creates a linear history instead of merge commits${NC}"
    echo ""
    
    CURRENT_BRANCH=$(git branch --show-current)
    echo -e "Current branch: ${GREEN}${CURRENT_BRANCH}${NC}"
    
    # Check if we're on a feature branch
    if [[ "$CURRENT_BRANCH" == "main" || "$CURRENT_BRANCH" == "master" ]]; then
        echo -e "${YELLOW}You're on main/master. Create a feature branch first.${NC}"
        read -p "Enter feature branch name: " FEATURE_BRANCH
        git checkout -b "$FEATURE_BRANCH"
    fi
    
    # Make some changes (simulated)
    echo -e "\n${MAGENTA}Simulating feature development...${NC}"
    
    # Create a dummy commit
    echo "# Feature work $(date)" >> feature_work.txt
    git add feature_work.txt
    git commit -m "feat: add initial feature work" 2>/dev/null || true
    
    # Now rebase onto main
    echo -e "\n${YELLOW}Rebasing onto main/master...${NC}"
    
    # Get the base branch (main or master)
    if git show-ref --verify --quiet refs/heads/main; then
        BASE_BRANCH="main"
    else
        BASE_BRANCH="master"
    fi
    
    echo -e "Rebasing ${CURRENT_BRANCH} onto ${BASE_BRANCH}"
    
    # Fetch latest
    git fetch origin
    
    # Interactive rebase
    read -p "Perform interactive rebase? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        git rebase -i "origin/${BASE_BRANCH}"
    else
        git rebase "origin/${BASE_BRANCH}"
    fi
    
    echo -e "\n${GREEN}✅ Rebase workflow applied${NC}"
    echo -e "Your branch now has a clean, linear history"
    
    # Show the result
    echo -e "\n${CYAN}Resulting commit history:${NC}"
    git log --oneline -5 --graph
}

# Option 2: Cherry-Pick Mastery
cherry_pick_mastery() {
    header "Cherry-Pick Mastery"
    
    echo -e "${YELLOW}Selectively apply specific commits to your branch${NC}"
    echo ""
    
    # Show recent commits from other branches
    echo -e "${CYAN}Recent commits across all branches:${NC}"
    git log --oneline --all -10 --graph --decorate
    
    echo ""
    echo -e "${YELLOW}Enter commit hashes to cherry-pick (space-separated):${NC}"
    read -p "Commits: " COMMIT_HASHES
    
    if [[ -z "$COMMIT_HASHES" ]]; then
        echo -e "${YELLOW}No commits specified. Using example.${NC}"
        # Get the last commit from main/master
        if git show-ref --verify --quiet refs/heads/main; then
            LAST_COMMIT=$(git log main -1 --format="%H")
        else
            LAST_COMMIT=$(git log master -1 --format="%H")
        fi
        COMMIT_HASHES="$LAST_COMMIT"
    fi
    
    for commit in $COMMIT_HASHES; do
        echo -e "\n${MAGENTA}Cherry-picking commit: ${commit:0:8}${NC}"
        if git cherry-pick "$commit" 2>/dev/null; then
            echo -e "${GREEN}✓ Successfully cherry-picked${NC}"
        else
            echo -e "${YELLOW}⚠️  Conflict detected. Resolve manually.${NC}"
            echo -e "Run: git cherry-pick --continue after resolving"
            break
        fi
    done
    
    echo -e "\n${GREEN}✅ Cherry-pick operations completed${NC}"
}

# Option 3: Interactive Rebase
interactive_rebase() {
    header "Interactive Rebase"
    
    echo -e "${YELLOW}Rewrite, reorder, squash, or edit commits${NC}"
    echo ""
    
    # Show current branch commits
    CURRENT_BRANCH=$(git branch --show-current)
    echo -e "Current branch: ${GREEN}${CURRENT_BRANCH}${NC}"
    
    echo -e "\n${CYAN}Last 10 commits on this branch:${NC}"
    git log --oneline -10
    
    echo ""
    read -p "How many commits to rebase? (default: 10): " COMMIT_COUNT
    COMMIT_COUNT=${COMMIT_COUNT:-10}
    
    echo -e "\n${MAGENTA}Starting interactive rebase for last ${COMMIT_COUNT} commits...${NC}"
    git rebase -i "HEAD~${COMMIT_COUNT}"
    
    echo -e "\n${GREEN}✅ Interactive rebase completed${NC}"
    echo -e "Review your changes with: git log --oneline --graph"
}

# Option 4: Branch Housekeeping
branch_housekeeping() {
    header "Branch Housekeeping"
    
    echo -e "${YELLOW}Clean up merged and stale branches${NC}"
    echo ""
    
    # Show all branches
    echo -e "${CYAN}All local branches:${NC}"
    git branch -v
    
    # Find merged branches
    echo -e "\n${CYAN}Branches already merged into main/master:${NC}"
    if git show-ref --verify --quiet refs/heads/main; then
        git branch --merged main | grep -v "main"
    else
        git branch --merged master | grep -v "master"
    fi
    
    # Find stale branches (older than 30 days)
    echo -e "\n${CYAN}Stale branches (older than 30 days):${NC}"
    git for-each-ref --format='%(committerdate:relative) %(refname:short)' refs/heads | \
        grep -E "months|weeks ago" | grep -v "main\|master" || true
    
    echo ""
    echo -e "${YELLOW}Housekeeping options:${NC}"
    echo "1. Delete merged branches"
    echo "2. Delete stale branches (interactive)"
    echo "3. Prune remote-tracking branches"
    echo "4. Back to menu"
    
    read -p "Select option (1-4): " -n 1 -r
    echo
    
    case $REPLY in
        1)
            echo -e "\n${MAGENTA}Deleting merged branches...${NC}"
            if git show-ref --verify --quiet refs/heads/main; then
                git branch --merged main | grep -v "main" | xargs -r git branch -d
            else
                git branch --merged master | grep -v "master" | xargs -r git branch -d
            fi
            ;;
        2)
            echo -e "\n${MAGENTA}Interactive stale branch deletion...${NC}"
            STALE_BRANCHES=$(git for-each-ref --format='%(committerdate:relative)|%(refname:short)' refs/heads | \
                grep -E "month|weeks ago" | grep -v "main\|master" | cut -d'|' -f2)
            
            for branch in $STALE_BRANCHES; do
                read -p "Delete branch '$branch'? (y/n): " -n 1 -r
                echo
                if [[ $REPLY =~ ^[Yy]$ ]]; then
                    git branch -D "$branch"
                fi
            done
            ;;
        3)
            echo -e "\n${MAGENTA}Pruning remote-tracking branches...${NC}"
            git fetch --prune
            ;;
    esac
    
    echo -e "\n${GREEN}✅ Branch housekeeping completed${NC}"
}

# Option 5: Commit Message Standardization
commit_message_standardization() {
    header "Commit Message Standardization"
    
    echo -e "${YELLOW}Enforce conventional commit messages${NC}"
    echo ""
    
    # Install commit-msg hook if not present
    HOOK_FILE=".git/hooks/commit-msg"
    
    if [[ ! -f "$HOOK_FILE" ]]; then
        echo -e "${MAGENTA}Creating commit-msg hook...${NC}"
        
        cat > "$HOOK_FILE" << 'EOF'
#!/bin/bash
# Conventional commit message validator

COMMIT_MSG_FILE="$1"
COMMIT_MSG=$(cat "$COMMIT_MSG_FILE")

# Conventional commit regex
CONVENTIONAL_REGEX="^(feat|fix|docs|style|refactor|test|chore|perf|build|ci|revert)(\(.+\))?: .+"

# Check commit message
if ! echo "$COMMIT_MSG" | grep -qE "$CONVENTIONAL_REGEX"; then
    echo "❌ Invalid commit message format!"
    echo ""
    echo "Please use conventional commit format:"
    echo "  <type>(<scope>): <description>"
    echo ""
    echo "Types: feat, fix, docs, style, refactor, test, chore, perf, build, ci, revert"
    echo "Example: feat(auth): add login functionality"
    echo ""
    echo "Your message:"
    echo "$COMMIT_MSG"
    exit 1
fi

# Check message length
FIRST_LINE=$(echo "$COMMIT_MSG" | head -1)
if [[ ${#FIRST_LINE} -gt 72 ]]; then
    echo "⚠️  Warning: First line should be 72 characters or less"
    echo "Current length: ${#FIRST_LINE}"
fi

exit 0
EOF
        
        chmod +x "$HOOK_FILE"
        echo -e "${GREEN}✓ Commit message hook installed${NC}"
    else
        echo -e "${YELLOW}Commit hook already exists${NC}"
    fi
    
    # Show examples
    echo -e "\n${CYAN}Conventional Commit Examples:${NC}"
    echo "  feat(auth): add OAuth2 support"
    echo "  fix(api): resolve null pointer in user endpoint"
    echo "  docs(readme): update installation instructions"
    echo "  chore(deps): update lodash to version 4.17.21"
    echo "  refactor(ui): extract button component"
    
    # Validate recent commits
    echo -e "\n${CYAN}Validating recent commits...${NC}"
    git log --oneline -5 | while read -r line; do
        if echo "$line" | grep -qE "^[a-f0-9]{7} (feat|fix|docs|style|refactor|test|chore|perf|build|ci|revert)"; then
            echo -e "${GREEN}✓ $line${NC}"
        else
            echo -e "${YELLOW}⚠️  $line${NC}"
        fi
    done
    
    echo -e "\n${GREEN}✅ Commit standardization configured${NC}"
}

# Option 6: Smart Merge Alternatives
smart_merge_alternatives() {
    header "Smart Merge Alternatives"
    
    echo -e "${YELLOW}Better strategies than plain git merge${NC}"
    echo ""
    
    echo -e "${CYAN}Available merge strategies:${NC}"
    echo "1. ${GREEN}Rebase and Fast-Forward${NC} - Clean linear history"
    echo "2. ${GREEN}Squash Merge${NC} - Single commit for feature"
    echo "3. ${GREEN}Merge with --no-ff${NC} - Preserves branch context"
    echo "4. ${GREEN}Octopus Merge${NC} - Merge multiple branches"
    
    echo ""
    CURRENT_BRANCH=$(git branch --show-current)
    if git show-ref --verify --quiet refs/heads/main; then
        TARGET_BRANCH="main"
    else
        TARGET_BRANCH="master"
    fi
    
    echo -e "Current branch: ${GREEN}${CURRENT_BRANCH}${NC}"
    echo -e "Target branch: ${GREEN}${TARGET_BRANCH}${NC}"
    
    echo ""
    read -p "Select merge strategy (1-4): " -n 1 -r
    echo
    
    case $REPLY in
        1)
            # Rebase and fast-forward
            echo -e "\n${MAGENTA}Rebase and fast-forward strategy...${NC}"
            git fetch origin
            git rebase "origin/${TARGET_BRANCH}"
            git checkout "$TARGET_BRANCH"
            git merge --ff-only "$CURRENT_BRANCH"
            echo -e "${GREEN}✅ Clean linear history created${NC}"
            ;;
        2)
            # Squash merge
            echo -e "\n${MAGENTA}Squash merge strategy...${NC}"
            git checkout "$TARGET_BRANCH"
            git merge --squash "$CURRENT_BRANCH"
            echo -e "${YELLOW}Review the staged changes and commit:${NC}"
            echo "  git commit -m 'feat: feature description'"
            echo -e "${GREEN}✅ Feature squashed into single commit${NC}"
            ;;
        3)
            # Merge with --no-ff
            echo -e "\n${MAGENTA}Merge with --no-ff (preserves branch context)...${NC}"
            git checkout "$TARGET_BRANCH"
            git merge --no-ff "$CURRENT_BRANCH"
            echo -e "${GREEN}✅ Merge commit created with branch history${NC}"
            ;;
        4)
            # Octopus merge (multiple branches)
            echo -e "\n${MAGENTA}Octopus merge setup...${NC}"
            echo -e "${YELLOW}This merges multiple branches at once${NC}"
            read -p "Enter branch names (space-separated): " BRANCH_LIST
            git checkout "$TARGET_BRANCH"
            git merge $BRANCH_LIST
            echo -e "${GREEN}✅ Multiple branches merged${NC}"
            ;;
    esac
    
    # Show the result
    echo -e "\n${CYAN}Resulting commit graph:${NC}"
    git log --oneline -10 --graph --all
}

# Option 7: Workflow Analysis
workflow_analysis() {
    header "Workflow Analysis"
    
    echo -e "${YELLOW}Audit current Git practices and identify issues${NC}"
    echo ""
    
    ANALYSIS_FILE="git_workflow_analysis_$(date +%Y%m%d).md"
    
    cat > "$ANALYSIS_FILE" << EOF
# Git Workflow Analysis Report
Generated: $(date)

## Repository Statistics
EOF
    
    # Basic stats
    echo -e "\n${CYAN}Repository Statistics:${NC}"
    
    TOTAL_COMMITS=$(git rev-list --all --count)
    echo "Total commits: $TOTAL_COMMITS"
    echo "Total commits: $TOTAL_COMMITS" >> "$ANALYSIS_FILE"
    
    ACTIVE_BRANCHES=$(git branch -r | wc -l)
    echo "Active branches: $ACTIVE_BRANCHES"
    echo "Active branches: $ACTIVE_BRANCHES" >> "$ANALYSIS_FILE"
    
    # Commit frequency
    echo -e "\n${CYAN}Commit Frequency (last 30 days):${NC}"
    git log --since="30 days ago" --oneline | wc -l
    
    # Merge vs Rebase analysis
    echo -e "\n${CYAN}Merge Commit Analysis:${NC}"
    MERGE_COUNT=$(git log --oneline --merges --since="30 days ago" | wc -l)
    TOTAL_RECENT=$(git log --oneline --since="30 days ago" | wc -l)
    
    if [[ $TOTAL_RECENT -gt 0 ]]; then
        MERGE_PERCENTAGE=$((MERGE_COUNT * 100 / TOTAL_RECENT))
        echo "Merge commits: $MERGE_COUNT/$TOTAL_RECENT ($MERGE_PERCENTAGE%)"
        echo "Merge commits: $MERGE_COUNT/$TOTAL_RECENT ($MERGE_PERCENTAGE%)" >> "$ANALYSIS_FILE"
        
        if [[ $MERGE_PERCENTAGE -gt 50 ]]; then
            echo -e "${YELLOW}⚠️  High merge commit ratio - consider using rebase${NC}"
        fi
    fi
    
    # Branch age analysis
    echo -e "\n${CYAN}Branch Age Analysis:${NC}"
    git for-each-ref --sort=committerdate refs/heads/ \
        --format='%(committerdate:short) %(refname:short)' | \
        while read date branch; do
            echo "$date - $branch"
        done
    
    # Commit message quality
    echo -e "\n${CYAN}Commit Message Quality (sample):${NC}"
    git log --oneline -10 | while read -r line; do
        if echo "$line" | grep -qE "^[a-f0-9]{7} (feat|fix|docs|style|refactor|test|chore|perf|build|ci|revert)"; then
            echo -e "${GREEN}✓ $line${NC}"
        else
            echo -e "${YELLOW}⚠️  $line${NC}"
        fi
    done
    
    # Recommendations
    echo -e "\n${CYAN}Recommendations:${NC}" >> "$ANALYSIS_FILE"
    
    if [[ $MERGE_PERCENTAGE -gt 50 ]]; then
        echo "- Consider using rebase instead of merge for cleaner history" >> "$ANALYSIS_FILE"
        echo -e "${YELLOW}• Use rebase instead of merge${NC}"
    fi
    
    echo -e "\n${GREEN}✅ Analysis saved to: $ANALYSIS_FILE${NC}"
}

# Option 8: Full Optimization
full_optimization() {
    header "Full Workflow Optimization"
    
    echo -e "${YELLOW}Applying comprehensive Git workflow improvements${NC}"
    echo ""
    
    echo -e "${MAGENTA}Step 1: Commit message standardization...${NC}"
    commit_message_standardization
    
    echo -e "\n${MAGENTA}Step 2: Branch housekeeping...${NC}"
    branch_housekeeping
    
    echo -e "\n${MAGENTA}Step 3: Interactive rebase cleanup...${NC}"
    interactive_rebase
    
    echo -e "\n${MAGENTA}Step 4: Setting up Git aliases...${NC}"
    
    # Create useful Git aliases
    cat >> ~/.gitconfig << 'EOF'
[alias]
    # Better log views
    lg = log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit
    lga = log --color --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit --all
    
    # Branch management
    bclean = "!f() { git branch --merged ${1-main} | grep -v \" ${1-main}$\" | xargs -r git branch -d; }; f"
    bstale = for-each-ref --format='%(committerdate:relative) %(refname:short)' refs/heads | grep -E 'months|weeks ago'
    
    # Commit cleanup
    fixup = "!f() { git commit --fixup=$1; git rebase -i --autosquash $1~; }; f"
    
    # Workflow shortcuts
    pr = !git push -u origin $(git branch --show-current)
    undo = reset --soft HEAD~1
    wip = !git add -A && git commit -m \"WIP\"
    
    # Statistics
    stats = shortlog -sn --no-merges
    standup = "!f() { git log --since=\"yesterday\" --oneline --author=\"$(git config user.email)\"; }; f"
EOF
    
    echo -e "${GREEN}✓ Git aliases configured${NC}"
    
    echo -e "\n${MAGENTA}Step 5: Creating Git hooks directory...${NC}"
    mkdir -p .git/hooks
    
    # Create pre-push hook for running tests
    cat > .git/hooks/pre-push.sample << 'EOF'
#!/bin/bash
# Pre-push hook example - run tests before pushing

echo "Running tests before push..."
# Add your test commands here
# npm test
# pytest
# make test

if [ $? -ne 0 ]; then
    echo "❌ Tests failed. Push aborted."
    exit 1
fi

echo "✅ Tests passed. Proceeding with push."
exit 0
EOF
    
    chmod +x .git/hooks/pre-push.sample
    
    echo -e "\n${GREEN}✅ Full optimization completed!${NC}"
    echo -e "\n${CYAN}New Git aliases available:${NC}"
    echo "  git lg    - Enhanced log view"
    echo "  git bclean - Clean merged branches"
    echo "  git pr     - Push and set upstream"
    echo "  git undo   - Undo last commit"
    echo "  git stats  - Contributor statistics"
}

# Main execution
main() {
    check_prerequisites
    
    while true; do
        show_menu
        
        read -p "Select option (1-9): " -n 1 -r
        echo
        
        case $REPLY in
            1) clean_rebase_workflow ;;
            2) cherry_pick_mastery ;;
            3) interactive_rebase ;;
            4) branch_housekeeping ;;
            5) commit_message_standardization ;;
            6) smart_merge_alternatives ;;
            7) workflow_analysis ;;
            8) full_optimization ;;
            9) 
                echo -e "\n${GREEN}Goodbye! Check log file: $LOG_FILE${NC}"
                exec 1>&3 2>&4
                exit 0
                ;;
            *) echo -e "${RED}Invalid option${NC}" ;;
        esac
        
        echo -e "\n${YELLOW}Press Enter to continue...${NC}"
        read -r
    done
}

# Run main function
main "$@"
