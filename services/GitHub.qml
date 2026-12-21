pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Calamity.Config
import qs.utils

Singleton {
    id: root

    readonly property string username: (GlobalConfig.general.github.username ?? "").trim()
    readonly property string token: GlobalConfig.general.github.token ?? ""
    property bool hasToken: false
    property string avatarUrl: ""
    property string fullName: ""
    property string bio: ""
    property string location: ""
    property int publicRepos: 0
    property int privateRepos: 0
    property int followers: 0
    property int totalStars: 0
    property int totalForks: 0
    property string topRepoName: "..."
    property string topRepoDesc: ""
    property int topRepoStars: 0
    property int topRepoForks: 0
    property string topRepoLang: ""
    property string joinedDate: "..."
    property int totalCommits: 0
    property string topLanguage: "None"
    property bool isFetching: false
    property var contributionData: []
    property int totalContributions: 0

    function avatarPath(user: string): string {
        const clean = ("" + user).replace(/[^a-zA-Z0-9_-]/g, "").trim();
        return `${Paths.cache}/github_avatar_${clean || "default"}.png`;
    }

    function getCleanToken(): string {
        return ("" + root.token).replace(/[\r\n\t\x00-\x1f\x7f-\xff\s]/g, "").trim();
    }

    function fetchData(): void {
        debounceTimer.restart();
    }

    function resetData(): void {
        root.hasToken = false;
        root.avatarUrl = "";
        root.fullName = "";
        root.bio = "";
        root.location = "";
        root.publicRepos = 0;
        root.privateRepos = 0;
        root.followers = 0;
        root.totalStars = 0;
        root.totalForks = 0;
        root.topRepoName = "...";
        root.topRepoDesc = "";
        root.topRepoStars = 0;
        root.topRepoForks = 0;
        root.topRepoLang = "";
        root.topLanguage = "None";
        root.totalCommits = 0;
        root.joinedDate = "...";
        root.contributionData = [];
        root.totalContributions = 0;
    }

    function executeFetch(): void {
        const user = root.username;
        if (user === "") {
            resetData();
            return;
        }

        root.isFetching = true;
        fetchInfoProc.running = false;
        fetchInfoProc.running = true;
        fetchContributions();
    }

    function applyProfileData(profile: var, avatar_path: string): void {
        if (!profile || !profile.login)
            return;

        if (avatar_path)
            root.avatarUrl = "file://" + avatar_path;
        else
            root.avatarUrl = "file://" + root.avatarPath(profile.login || root.username);

        root.fullName = profile.name || "";
        root.bio = profile.bio || "";
        root.location = profile.location || "";
        root.publicRepos = profile.public_repos || 0;
        root.followers = profile.followers || 0;

        if (profile.created_at) {
            const date = new Date(profile.created_at);
            const months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
            root.joinedDate = months[date.getMonth()] + " " + date.getFullYear();
        }
    }

    function applyReposData(repos: var): void {
        if (!Array.isArray(repos))
            return;

        let starsSum = 0;
        let forksSum = 0;
        let maxStars = -1;
        let best = {
            name: "",
            desc: "",
            stars: 0,
            forks: 0,
            lang: ""
        };
        const langCounts = {};

        for (const r of repos) {
            if (!r)
                continue;

            starsSum += r.stargazers_count || 0;
            forksSum += r.forks_count || 0;
            if (r.stargazers_count > maxStars) {
                maxStars = r.stargazers_count;
                best = {
                    name: r.name,
                    desc: r.description || "",
                    stars: r.stargazers_count || 0,
                    forks: r.forks_count || 0,
                    lang: r.language || ""
                };
            }
            if (r.language)
                langCounts[r.language] = (langCounts[r.language] || 0) + 1;
        }

        root.totalStars = starsSum;
        root.totalForks = forksSum;
        root.topRepoName = best.name || "None";
        root.topRepoDesc = best.desc;
        root.topRepoStars = best.stars;
        root.topRepoForks = best.forks;
        root.topRepoLang = best.lang;

        let mostLang = "None";
        let maxLangCount = 0;
        for (const lang in langCounts) {
            if (langCounts[lang] > maxLangCount) {
                maxLangCount = langCounts[lang];
                mostLang = lang;
            }
        }
        root.topLanguage = mostLang;
    }

    function fetchContributions(): void {
        contribProc.running = false;
        contribProc.running = true;
    }

    function checkFetchingComplete(): void {
        fetchTimer.restart();
    }

    Component.onCompleted: {
        if (root.username !== "") {
            root.avatarUrl = "file://" + root.avatarPath(root.username);
            root.fetchData();
        }
    }

    onUsernameChanged: {
        root.avatarUrl = root.username !== "" ? "file://" + root.avatarPath(root.username) : "";
        root.fetchData();
    }

    onTokenChanged: root.fetchData()

    Process {
        id: fetchInfoProc

        command: ["python3", `${Quickshell.shellDir}/modules/dashboard/scripts/fetch_github_info.py`, root.username]
        environment: ({
            "CALAMITY_GITHUB_TOKEN": root.getCleanToken()
        })

        onExited: exitCode => {
            if (exitCode === 0) {
                try {
                    const parsed = JSON.parse(fetchInfoOutput.text);
                    if (parsed.profile) {
                        root.hasToken = parsed.hasToken === true;
                        root.applyProfileData(parsed.profile, parsed.avatar_path);
                        root.privateRepos = root.hasToken ? (parsed.profile.total_private_repos || parsed.profile.owned_private_repos || 0) : 0;
                    }
                    if (parsed.repos)
                        root.applyReposData(parsed.repos);
                    root.totalCommits = parsed.commits && parsed.commits.total_count !== undefined ? parsed.commits.total_count : 0;
                } catch (error) {
                    console.error("GitHub profile fetch error: " + error);
                }
            }
            root.checkFetchingComplete();
        }

        stdout: StdioCollector {
            id: fetchInfoOutput
        }
    }

    Process {
        id: contribProc

        command: ["python3", `${Quickshell.shellDir}/modules/dashboard/scripts/fetch_github_contributions.py`, root.username]
        environment: ({
            "CALAMITY_GITHUB_TOKEN": root.getCleanToken()
        })

        onExited: exitCode => {
            if (exitCode === 0) {
                try {
                    const parsed = JSON.parse(contribOutput.text);
                    if (Array.isArray(parsed) && parsed.length > 0) {
                        root.contributionData = parsed;
                        root.totalContributions = parsed.reduce((sum, day) => sum + (day.count || 0), 0);
                    }
                } catch (error) {
                    console.error("GitHub contributions parse error: " + error);
                }
            }
            root.checkFetchingComplete();
        }

        stdout: StdioCollector {
            id: contribOutput
        }
    }

    Timer {
        id: debounceTimer

        interval: 250
        repeat: false
        onTriggered: root.executeFetch()
    }

    Timer {
        id: fetchTimer

        interval: 500
        repeat: false
        onTriggered: root.isFetching = false
    }

    Timer {
        interval: 600000
        running: root.username !== ""
        repeat: true
        onTriggered: root.fetchData()
    }
}
