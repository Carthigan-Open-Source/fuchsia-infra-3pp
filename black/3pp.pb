create {
    platform_re: ".*-amd64"
    source {
        script {
            name: "fetch.py"
        }
    }
}

upload {}
