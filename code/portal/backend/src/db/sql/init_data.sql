INSERT INTO "Language"("id_language", "name", "short_name", "default") VALUES(1, 'English', 'en', true)
    ON CONFLICT ("id_language")
    DO UPDATE SET "name" = 'English', "short_name" = 'en';

INSERT INTO "Language"("id_language", "name", "short_name", "default") VALUES(2, 'Español', 'es', false)
    ON CONFLICT ("id_language")
    DO UPDATE SET "name" = 'Español', "short_name" = 'es';

INSERT INTO "Language"("id_language", "name", "short_name", "default") VALUES(3, 'Português', 'pt', false)
    ON CONFLICT ("id_language")
    DO UPDATE SET "name" = 'Português', "short_name" = 'pt';

INSERT INTO "CrowdSourcingLike"("type", "name") VALUES(1, 'bookmark')
    ON CONFLICT ("type")
    DO UPDATE SET "name" = 'bookmark';

INSERT INTO "CrowdSourcingLike"("type", "name") VALUES(2, 'technically_viable')
    ON CONFLICT ("type")
    DO UPDATE SET "name" = 'technically_viable';

INSERT INTO "CrowdSourcingLike"("type", "name") VALUES(3, 'economically_viable')
    ON CONFLICT ("type")
    DO UPDATE SET "name" = 'economically_viable';

INSERT INTO "CrowdSourcingLike"("type", "name") VALUES(4, 'environmentally_viable')
    ON CONFLICT ("type")
    DO UPDATE SET "name" = 'environmentally_viable';

INSERT INTO "CrowdSourcingLike"("type", "name") VALUES(5, 'socially_viable')
    ON CONFLICT ("type")
    DO UPDATE SET "name" = 'socially_viable';
