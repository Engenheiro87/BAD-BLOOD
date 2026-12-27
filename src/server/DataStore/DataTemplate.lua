const VERSIONS = {
    version1 = 0;
};

const CURRENT_VERSION = VERSIONS.version1;

return {
    VERSIONS = VERSIONS;
    CURRENT_VERSION = CURRENT_VERSION;
    Structures = {
        [VERSIONS.version1] = {      
            kills = 0;
            deaths = 0;
            dataVersion = VERSIONS.version1;
        }
    }
};