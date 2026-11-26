-- Nomenclature client du 26 novembre 2026. Import facultatif, sans suppression.
-- Exécuter après 202611260027. Relançable : les frères existants sont réutilisés.
-- Les doublons exacts de la source sont dédupliqués ; aucun tarif/date/budget importé.
begin;
do $import$
declare domain_id uuid; category_id uuid;
begin
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('ADMINISTRATION PUBLIQUE');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('ADMINISTRATION PUBLIQUE','domaine-administration-publique') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Services publics');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Services publics','administration-publique-services-publics',domain_id) returning id into category_id;
  end if;
  insert into public.activity_sectors(name,slug,parent_id) select 'sécurité sociale','administration-publique-services-publics-securite-sociale',category_id where not exists(select 1 from public.activity_sectors where parent_id=category_id and lower(trim(name))=lower('sécurité sociale'));
  insert into public.activity_sectors(name,slug,parent_id) select 'documentation','administration-publique-services-publics-documentation',category_id where not exists(select 1 from public.activity_sectors where parent_id=category_id and lower(trim(name))=lower('documentation'));
  insert into public.activity_sectors(name,slug,parent_id) select 'justice','administration-publique-services-publics-justice',category_id where not exists(select 1 from public.activity_sectors where parent_id=category_id and lower(trim(name))=lower('justice'));
  insert into public.activity_sectors(name,slug,parent_id) select 'ordre et sécurité','administration-publique-services-publics-ordre-et-securite',category_id where not exists(select 1 from public.activity_sectors where parent_id=category_id and lower(trim(name))=lower('ordre et sécurité'));
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Services d’infrastructure');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Services d’infrastructure','administration-publique-services-dinfrastructure',domain_id) returning id into category_id;
  end if;
  insert into public.activity_sectors(name,slug,parent_id) select 'éducation','administration-publique-services-dinfrastructure-education',category_id where not exists(select 1 from public.activity_sectors where parent_id=category_id and lower(trim(name))=lower('éducation'));
  insert into public.activity_sectors(name,slug,parent_id) select 'santé','administration-publique-services-dinfrastructure-sante',category_id where not exists(select 1 from public.activity_sectors where parent_id=category_id and lower(trim(name))=lower('santé'));
  insert into public.activity_sectors(name,slug,parent_id) select 'eau','administration-publique-services-dinfrastructure-eau',category_id where not exists(select 1 from public.activity_sectors where parent_id=category_id and lower(trim(name))=lower('eau'));
  insert into public.activity_sectors(name,slug,parent_id) select 'électricité','administration-publique-services-dinfrastructure-electricite',category_id where not exists(select 1 from public.activity_sectors where parent_id=category_id and lower(trim(name))=lower('électricité'));
  insert into public.activity_sectors(name,slug,parent_id) select 'téléphonie','administration-publique-services-dinfrastructure-telephonie',category_id where not exists(select 1 from public.activity_sectors where parent_id=category_id and lower(trim(name))=lower('téléphonie'));
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Institutions et Agences indépendantes');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Institutions et Agences indépendantes','administration-publique-institutions-et-agences-independantes',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Douanes');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Douanes','administration-publique-douanes',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Impôts');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Impôts','administration-publique-impots',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Services de sécurité');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Services de sécurité','administration-publique-services-de-securite',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Organismes de régulation');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Organismes de régulation','administration-publique-organismes-de-regulation',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('AIDE HUMANITAIRE ET SOCIALE');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('AIDE HUMANITAIRE ET SOCIALE','domaine-aide-humanitaire-et-sociale') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Gestion de crise');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Gestion de crise','aide-humanitaire-et-sociale-gestion-de-crise',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Assistance aux populations pauvres et vulnérables');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Assistance aux populations pauvres et vulnérables','aide-humanitaire-et-sociale-assistance-aux-populations-pauvres-et-vulnerables',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Protection civile');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Protection civile','aide-humanitaire-et-sociale-protection-civile',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('AGRICULTURE');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('AGRICULTURE','domaine-agriculture') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Appui Technique');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Appui Technique','agriculture-appui-technique',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Bureaux d’études/ Contrôle en Agriculture');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Bureaux d’études/ Contrôle en Agriculture','agriculture-bureaux-detudes-controle-en-agriculture',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Ingénierie agricole');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Ingénierie agricole','agriculture-ingenierie-agricole',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Services de mécanisation agricole');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Services de mécanisation agricole','agriculture-services-de-mecanisation-agricole',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Services d’irrigation et gestion de l’eau');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Services d’irrigation et gestion de l’eau','agriculture-services-dirrigation-et-gestion-de-leau',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Conservation post-récolte & gestion de stocks');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Conservation post-récolte & gestion de stocks','agriculture-conservation-post-recolte-gestion-de-stocks',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Accompagnement à la transformation locale');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Accompagnement à la transformation locale','agriculture-accompagnement-a-la-transformation-locale',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Conception de fermes agricoles / agropoles');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Conception de fermes agricoles / agropoles','agriculture-conception-de-fermes-agricoles-agropoles',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Formation en agriculture');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Formation en agriculture','agriculture-formation-en-agriculture',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('ARCHITECTURE');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('ARCHITECTURE','domaine-architecture') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Ingénierie architecturale');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Ingénierie architecturale','architecture-ingenierie-architecturale',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Design urbain');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Design urbain','architecture-design-urbain',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Restauration du patrimoine');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Restauration du patrimoine','architecture-restauration-du-patrimoine',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Bureaux d’études techniques');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Bureaux d’études techniques','architecture-bureaux-detudes-techniques',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('ASSURANCES');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('ASSURANCES','domaine-assurances') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Assurances Vie');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Assurances Vie','assurances-assurances-vie',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Assurances Non-Vie (IARD)');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Assurances Non-Vie (IARD)','assurances-assurances-non-vie-iard',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Assurances crédit');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Assurances crédit','assurances-assurances-credit',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Actuariat');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Actuariat','assurances-actuariat',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Courtage');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Courtage','assurances-courtage',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Sécurité sociale');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Sécurité sociale','assurances-securite-sociale',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Réassurance');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Réassurance','assurances-reassurance',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Gestion de sinistre');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Gestion de sinistre','assurances-gestion-de-sinistre',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Assurances Santé');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Assurances Santé','assurances-assurances-sante',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('BANQUES ET FINANCES');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('BANQUES ET FINANCES','domaine-banques-et-finances') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Banques d’affaires');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Banques d’affaires','banques-et-finances-banques-daffaires',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Banques d’investissement');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Banques d’investissement','banques-et-finances-banques-dinvestissement',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Transfert de fonds');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Transfert de fonds','banques-et-finances-transfert-de-fonds',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Ingénierie financière & évaluation');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Ingénierie financière & évaluation','banques-et-finances-ingenierie-financiere-evaluation',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Bourse');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Bourse','banques-et-finances-bourse',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Obligations');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Obligations','banques-et-finances-obligations',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Affacturage');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Affacturage','banques-et-finances-affacturage',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Microfinance');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Microfinance','banques-et-finances-microfinance',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Méso finance');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Méso finance','banques-et-finances-meso-finance',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Finance islamique');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Finance islamique','banques-et-finances-finance-islamique',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Mobile money');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Mobile money','banques-et-finances-mobile-money',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Fintech');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Fintech','banques-et-finances-fintech',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Intermédiation financière');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Intermédiation financière','banques-et-finances-intermediation-financiere',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Change de devises');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Change de devises','banques-et-finances-change-de-devises',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('BATIMENTS ET TRAVAUX PUBLICS');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('BATIMENTS ET TRAVAUX PUBLICS','domaine-batiments-et-travaux-publics') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Études');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Études','batiments-et-travaux-publics-etudes',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Contrôle');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Contrôle','batiments-et-travaux-publics-controle',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Maîtrise d’ouvrage déléguée');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Maîtrise d’ouvrage déléguée','batiments-et-travaux-publics-maitrise-douvrage-deleguee',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Maçonneries');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Maçonneries','batiments-et-travaux-publics-maconneries',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Menuiserie');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Menuiserie','batiments-et-travaux-publics-menuiserie',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Électricité bâtiment');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Électricité bâtiment','batiments-et-travaux-publics-electricite-batiment',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Plomberie');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Plomberie','batiments-et-travaux-publics-plomberie',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Urbanistes');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Urbanistes','batiments-et-travaux-publics-urbanistes',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Entreprises de construction');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Entreprises de construction','batiments-et-travaux-publics-entreprises-de-construction',domain_id) returning id into category_id;
  end if;
  insert into public.activity_sectors(name,slug,parent_id) select 'mortier','batiments-et-travaux-publics-entreprises-de-construction-mortier',category_id where not exists(select 1 from public.activity_sectors where parent_id=category_id and lower(trim(name))=lower('mortier'));
  insert into public.activity_sectors(name,slug,parent_id) select 'métallique','batiments-et-travaux-publics-entreprises-de-construction-metallique',category_id where not exists(select 1 from public.activity_sectors where parent_id=category_id and lower(trim(name))=lower('métallique'));
  insert into public.activity_sectors(name,slug,parent_id) select 'bois','batiments-et-travaux-publics-entreprises-de-construction-bois',category_id where not exists(select 1 from public.activity_sectors where parent_id=category_id and lower(trim(name))=lower('bois'));
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Décoration d’intérieur');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Décoration d’intérieur','batiments-et-travaux-publics-decoration-dinterieur',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Urbanisme');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Urbanisme','batiments-et-travaux-publics-urbanisme',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Topographie');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Topographie','batiments-et-travaux-publics-topographie',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Bureaux d’études techniques');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Bureaux d’études techniques','batiments-et-travaux-publics-bureaux-detudes-techniques',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Géométrie & expertise foncier');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Géométrie & expertise foncier','batiments-et-travaux-publics-geometrie-expertise-foncier',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Gestion domaniale et cadastrale');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Gestion domaniale et cadastrale','batiments-et-travaux-publics-gestion-domaniale-et-cadastrale',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('BIEN-ETRE, SPORT ET SOINS CORPORELS');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('BIEN-ETRE, SPORT ET SOINS CORPORELS','domaine-bien-etre-sport-et-soins-corporels') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Para-médecine');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Para-médecine','bien-etre-sport-et-soins-corporels-para-medecine',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Coaching bien-être');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Coaching bien-être','bien-etre-sport-et-soins-corporels-coaching-bien-etre',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Suivi psychologique');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Suivi psychologique','bien-etre-sport-et-soins-corporels-suivi-psychologique',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Coaching sportif');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Coaching sportif','bien-etre-sport-et-soins-corporels-coaching-sportif',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Coiffure');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Coiffure','bien-etre-sport-et-soins-corporels-coiffure',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Cures corporelles');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Cures corporelles','bien-etre-sport-et-soins-corporels-cures-corporelles',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Spiritualités');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Spiritualités','bien-etre-sport-et-soins-corporels-spiritualites',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Clubs de sport');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Clubs de sport','bien-etre-sport-et-soins-corporels-clubs-de-sport',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Clubs et centres de gym');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Clubs et centres de gym','bien-etre-sport-et-soins-corporels-clubs-et-centres-de-gym',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Centres de yoga');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Centres de yoga','bien-etre-sport-et-soins-corporels-centres-de-yoga',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('COMMUNICATION');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('COMMUNICATION','domaine-communication') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Communication institutionnelle & d’entreprise');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Communication institutionnelle & d’entreprise','communication-communication-institutionnelle-dentreprise',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Communication sociale');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Communication sociale','communication-communication-sociale',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Événementiel');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Événementiel','communication-evenementiel',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Communication politique');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Communication politique','communication-communication-politique',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Communication digitale');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Communication digitale','communication-communication-digitale',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Affichage');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Affichage','communication-affichage',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('COMPTABILITE ET AUDIT');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('COMPTABILITE ET AUDIT','domaine-comptabilite-et-audit') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Comptabilité générale');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Comptabilité générale','comptabilite-et-audit-comptabilite-generale',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Comptabilité analytique');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Comptabilité analytique','comptabilite-et-audit-comptabilite-analytique',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Comptabilité des matières');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Comptabilité des matières','comptabilite-et-audit-comptabilite-des-matieres',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Audit financier interne & externe');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Audit financier interne & externe','comptabilite-et-audit-audit-financier-interne-externe',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Certification des comptes');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Certification des comptes','comptabilite-et-audit-certification-des-comptes',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('DEVELOPPEMENT COMMUNAUTAIRE');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('DEVELOPPEMENT COMMUNAUTAIRE','domaine-developpement-communautaire') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Études');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Études','developpement-communautaire-etudes',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Conception');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Conception','developpement-communautaire-conception',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Suivi et évaluation');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Suivi et évaluation','developpement-communautaire-suivi-et-evaluation',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Soutien aux populations vulnérables');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Soutien aux populations vulnérables','developpement-communautaire-soutien-aux-populations-vulnerables',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Maisons d’accueil');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Maisons d’accueil','developpement-communautaire-maisons-daccueil',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Gestion d’Orphelinats');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Gestion d’Orphelinats','developpement-communautaire-gestion-dorphelinats',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Aide aux personnes âgées');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Aide aux personnes âgées','developpement-communautaire-aide-aux-personnes-agees',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Centres de réinsertion');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Centres de réinsertion','developpement-communautaire-centres-de-reinsertion',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Auxiliariat de vie');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Auxiliariat de vie','developpement-communautaire-auxiliariat-de-vie',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('DIVERTISSEMENT');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('DIVERTISSEMENT','domaine-divertissement') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Musée');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Musée','divertissement-musee',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Spectacles');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Spectacles','divertissement-spectacles',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Cinéma');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Cinéma','divertissement-cinema',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Centre culturel');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Centre culturel','divertissement-centre-culturel',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Bibliothèque');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Bibliothèque','divertissement-bibliotheque',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Park de jeux');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Park de jeux','divertissement-park-de-jeux',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('ÉCONOMIE');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('ÉCONOMIE','domaine-economie') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Études économiques / macroéconomiques');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Études économiques / macroéconomiques','economie-etudes-economiques-macroeconomiques',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Analyse économique des projets');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Analyse économique des projets','economie-analyse-economique-des-projets',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Conseil en intégration régionale');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Conseil en intégration régionale','economie-conseil-en-integration-regionale',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Économétrie');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Économétrie','economie-econometrie',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('ÉDUCATION ET FORMATION');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('ÉDUCATION ET FORMATION','domaine-education-et-formation') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Écoles');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Écoles','education-et-formation-ecoles',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Formation professionnelle');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Formation professionnelle','education-et-formation-formation-professionnelle',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Universités');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Universités','education-et-formation-universites',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Instituts de recherche');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Instituts de recherche','education-et-formation-instituts-de-recherche',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Coaching en orientation');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Coaching en orientation','education-et-formation-coaching-en-orientation',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('E-learning');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('E-learning','education-et-formation-e-learning',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Aide scolaire');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Aide scolaire','education-et-formation-aide-scolaire',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Organismes de certification');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Organismes de certification','education-et-formation-organismes-de-certification',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('ÉNERGIE');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('ÉNERGIE','domaine-energie') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Ingénierie en électricité');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Ingénierie en électricité','energie-ingenierie-en-electricite',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Bureaux d’études en énergies');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Bureaux d’études en énergies','energie-bureaux-detudes-en-energies',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Installation système solaires');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Installation système solaires','energie-installation-systeme-solaires',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Énergies renouvelables');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Énergies renouvelables','energie-energies-renouvelables',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Maintenance en électricité');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Maintenance en électricité','energie-maintenance-en-electricite',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('ENTRETIEN ET NETTOYAGE');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('ENTRETIEN ET NETTOYAGE','domaine-entretien-et-nettoyage') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Lavage industriel');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Lavage industriel','entretien-et-nettoyage-lavage-industriel',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Lavage auto et moto');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Lavage auto et moto','entretien-et-nettoyage-lavage-auto-et-moto',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Entretien d’espace vert');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Entretien d’espace vert','entretien-et-nettoyage-entretien-despace-vert',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Salubrité publique');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Salubrité publique','entretien-et-nettoyage-salubrite-publique',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Pressing');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Pressing','entretien-et-nettoyage-pressing',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Formation en hygiène & nettoyage professionnel');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Formation en hygiène & nettoyage professionnel','entretien-et-nettoyage-formation-en-hygiene-nettoyage-professionnel',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('ÉVENEMENTIELS & ANIMATION');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('ÉVENEMENTIELS & ANIMATION','domaine-evenementiels-animation') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Organisation d’événements');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Organisation d’événements','evenementiels-animation-organisation-devenements',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Animation de cérémonie ou d’évènement');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Animation de cérémonie ou d’évènement','evenementiels-animation-animation-de-ceremonie-ou-devenement',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Techniciens son et lumière');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Techniciens son et lumière','evenementiels-animation-techniciens-son-et-lumiere',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Décoration évènementielle');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Décoration évènementielle','evenementiels-animation-decoration-evenementielle',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Hôtesse');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Hôtesse','evenementiels-animation-hotesse',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Locations événementielles');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Locations événementielles','evenementiels-animation-locations-evenementielles',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('GAMING, REALITE VIRTUELLE & METAVERS');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('GAMING, REALITE VIRTUELLE & METAVERS','domaine-gaming-realite-virtuelle-metavers') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Studios de développement de jeux');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Studios de développement de jeux','gaming-realite-virtuelle-metavers-studios-de-developpement-de-jeux',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Création numérique');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Création numérique','gaming-realite-virtuelle-metavers-creation-numerique',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Streaming professionnels');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Streaming professionnels','gaming-realite-virtuelle-metavers-streaming-professionnels',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Développement d’espaces culturels en VR');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Développement d’espaces culturels en VR','gaming-realite-virtuelle-metavers-developpement-despaces-culturels-en-vr',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Services de simulation VR pour l’industrie');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Services de simulation VR pour l’industrie','gaming-realite-virtuelle-metavers-services-de-simulation-vr-pour-lindustrie',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Services de santé mentale en VR');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Services de santé mentale en VR','gaming-realite-virtuelle-metavers-services-de-sante-mentale-en-vr',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('IMMOBILIER');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('IMMOBILIER','domaine-immobilier') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Gérance');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Gérance','immobilier-gerance',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Intermédiation immobilière');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Intermédiation immobilière','immobilier-intermediation-immobiliere',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Évaluation');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Évaluation','immobilier-evaluation',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Courtage immobilier');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Courtage immobilier','immobilier-courtage-immobilier',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Evaluation de biens');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Evaluation de biens','immobilier-evaluation-de-biens',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('INFORMATIQUE ET TECHNOLOGIE');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('INFORMATIQUE ET TECHNOLOGIE','domaine-informatique-et-technologie') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Réseaux informatiques');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Réseaux informatiques','informatique-et-technologie-reseaux-informatiques',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Maintenance');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Maintenance','informatique-et-technologie-maintenance',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Sécurité informatique');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Sécurité informatique','informatique-et-technologie-securite-informatique',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Développement de logiciels');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Développement de logiciels','informatique-et-technologie-developpement-de-logiciels',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Web design');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Web design','informatique-et-technologie-web-design',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Cybersécurité');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Cybersécurité','informatique-et-technologie-cybersecurite',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Big data');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Big data','informatique-et-technologie-big-data',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Intelligence artificielle');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Intelligence artificielle','informatique-et-technologie-intelligence-artificielle',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Fournisseurs d’accès Internet');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Fournisseurs d’accès Internet','informatique-et-technologie-fournisseurs-dacces-internet',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Cloud & data centers');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Cloud & data centers','informatique-et-technologie-cloud-data-centers',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Startups tech');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Startups tech','informatique-et-technologie-startups-tech',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Téléphonie');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Téléphonie','informatique-et-technologie-telephonie',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('INSTALLATION ET MAINTENANCE');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('INSTALLATION ET MAINTENANCE','domaine-installation-et-maintenance') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Mécanique');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Mécanique','installation-et-maintenance-mecanique',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Automobile / moto');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Automobile / moto','installation-et-maintenance-automobile-moto',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Maintenance industrielle');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Maintenance industrielle','installation-et-maintenance-maintenance-industrielle',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Climatisation');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Climatisation','installation-et-maintenance-climatisation',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Électricité');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Électricité','installation-et-maintenance-electricite',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Plomberie');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Plomberie','installation-et-maintenance-plomberie',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Télécommunication');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Télécommunication','installation-et-maintenance-telecommunication',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('JURIDIQUE');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('JURIDIQUE','domaine-juridique') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Droit des affaires');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Droit des affaires','juridique-droit-des-affaires',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Succession');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Succession','juridique-succession',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Environnement');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Environnement','juridique-environnement',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Droit du travail');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Droit du travail','juridique-droit-du-travail',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Droit social');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Droit social','juridique-droit-social',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Droit maritime');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Droit maritime','juridique-droit-maritime',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Avocat');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Avocat','juridique-avocat',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Notariat Autres Auxiliariat de justice');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Notariat Autres Auxiliariat de justice','juridique-notariat-autres-auxiliariat-de-justice',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Commissaire de justice');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Commissaire de justice','juridique-commissaire-de-justice',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('LANGUES, LINGUISTIQUE & MULTILINGUE');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('LANGUES, LINGUISTIQUE & MULTILINGUE','domaine-langues-linguistique-multilingue') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Traduction de langues');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Traduction de langues','langues-linguistique-multilingue-traduction-de-langues',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Interprétariat');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Interprétariat','langues-linguistique-multilingue-interpretariat',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Lexicographie');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Lexicographie','langues-linguistique-multilingue-lexicographie',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Spécialités du langage des signes');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Spécialités du langage des signes','langues-linguistique-multilingue-specialites-du-langage-des-signes',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Création de contenus multilingues');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Création de contenus multilingues','langues-linguistique-multilingue-creation-de-contenus-multilingues',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Services de sous-titrage / Voice-over / voix off');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Services de sous-titrage / Voice-over / voix off','langues-linguistique-multilingue-services-de-sous-titrage-voice-over-voix-off',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('MARKETING');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('MARKETING','domaine-marketing') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Marketing d’influence');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Marketing d’influence','marketing-marketing-dinfluence',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Neuromarketing / psychologie du consommateur');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Neuromarketing / psychologie du consommateur','marketing-neuromarketing-psychologie-du-consommateur',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Études de marché');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Études de marché','marketing-etudes-de-marche',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Marketing stratégique');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Marketing stratégique','marketing-marketing-strategique',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Marketing opérationnel');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Marketing opérationnel','marketing-marketing-operationnel',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Marketing digital');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Marketing digital','marketing-marketing-digital',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Branding / gestion de marque');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Branding / gestion de marque','marketing-branding-gestion-de-marque',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('MANAGEMENT');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('MANAGEMENT','domaine-management') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Gestion des organisations');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Gestion des organisations','management-gestion-des-organisations',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Conseil en management');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Conseil en management','management-conseil-en-management',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Contrôle / audit de management');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Contrôle / audit de management','management-controle-audit-de-management',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Management stratégique');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Management stratégique','management-management-strategique',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Management opérationnel');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Management opérationnel','management-management-operationnel',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Management de projet');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Management de projet','management-management-de-projet',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('MEDIAS ET RESEAUX SOCIAUX');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('MEDIAS ET RESEAUX SOCIAUX','domaine-medias-et-reseaux-sociaux') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Journalisme');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Journalisme','medias-et-reseaux-sociaux-journalisme',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Community manager');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Community manager','medias-et-reseaux-sociaux-community-manager',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Presse en ligne');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Presse en ligne','medias-et-reseaux-sociaux-presse-en-ligne',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Blogueurs');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Blogueurs','medias-et-reseaux-sociaux-blogueurs',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Plateformes d’information');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Plateformes d’information','medias-et-reseaux-sociaux-plateformes-dinformation',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Création de contenus médias');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Création de contenus médias','medias-et-reseaux-sociaux-creation-de-contenus-medias',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Production audiovisuelle');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Production audiovisuelle','medias-et-reseaux-sociaux-production-audiovisuelle',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Photographie professionnelle');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Photographie professionnelle','medias-et-reseaux-sociaux-photographie-professionnelle',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Streaming');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Streaming','medias-et-reseaux-sociaux-streaming',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('MEDECINE ET PARA-MEDECINE');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('MEDECINE ET PARA-MEDECINE','domaine-medecine-et-para-medecine') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Médecine ambulatoire');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Médecine ambulatoire','medecine-et-para-medecine-medecine-ambulatoire',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Médecine du travail');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Médecine du travail','medecine-et-para-medecine-medecine-du-travail',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Hôpitaux & cliniques');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Hôpitaux & cliniques','medecine-et-para-medecine-hopitaux-cliniques',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Laboratoires d’analyses médicales');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Laboratoires d’analyses médicales','medecine-et-para-medecine-laboratoires-danalyses-medicales',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Services d’urgence & d’ambulance');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Services d’urgence & d’ambulance','medecine-et-para-medecine-services-durgence-dambulance',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Psychologie & psychothérapie');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Psychologie & psychothérapie','medecine-et-para-medecine-psychologie-psychotherapie',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Kinésithérapie');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Kinésithérapie','medecine-et-para-medecine-kinesitherapie',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('QUALITE, HYGIENE ET ENVIRONNEMENT');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('QUALITE, HYGIENE ET ENVIRONNEMENT','domaine-qualite-hygiene-et-environnement') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Étude');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Étude','qualite-hygiene-et-environnement-etude',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Normalisation');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Normalisation','qualite-hygiene-et-environnement-normalisation',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('RSE');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('RSE','qualite-hygiene-et-environnement-rse',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Bureaux nationaux de normalisation');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Bureaux nationaux de normalisation','qualite-hygiene-et-environnement-bureaux-nationaux-de-normalisation',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Audit qualité');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Audit qualité','qualite-hygiene-et-environnement-audit-qualite',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Audit Hygiène Sureté et Santé');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Audit Hygiène Sureté et Santé','qualite-hygiene-et-environnement-audit-hygiene-surete-et-sante',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Expertise en conformité');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Expertise en conformité','qualite-hygiene-et-environnement-expertise-en-conformite',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Laboratoires d’essais & d’étalonnage');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Laboratoires d’essais & d’étalonnage','qualite-hygiene-et-environnement-laboratoires-dessais-detalonnage',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Propriété intellectuelle');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Propriété intellectuelle','qualite-hygiene-et-environnement-propriete-intellectuelle',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('RESSOURCES HUMAINES');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('RESSOURCES HUMAINES','domaine-ressources-humaines') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Recrutement');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Recrutement','ressources-humaines-recrutement',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Coaching');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Coaching','ressources-humaines-coaching',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Intérim et Placement de personnel');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Intérim et Placement de personnel','ressources-humaines-interim-et-placement-de-personnel',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Gestion de programmes RH');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Gestion de programmes RH','ressources-humaines-gestion-de-programmes-rh',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Assistance RH');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Assistance RH','ressources-humaines-assistance-rh',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('SECURITE ET SURETE');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('SECURITE ET SURETE','domaine-securite-et-surete') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Gardiennage et surveillance');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Gardiennage et surveillance','securite-et-surete-gardiennage-et-surveillance',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Protection Incendie');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Protection Incendie','securite-et-surete-protection-incendie',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Sécurité dans les transports de biens sensibles');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Sécurité dans les transports de biens sensibles','securite-et-surete-securite-dans-les-transports-de-biens-sensibles',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Sécurité rapprochée / garde du corps');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Sécurité rapprochée / garde du corps','securite-et-surete-securite-rapprochee-garde-du-corps',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('TRANSPORT ET LOGISTIQUE');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('TRANSPORT ET LOGISTIQUE','domaine-transport-et-logistique') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Aérien');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Aérien','transport-et-logistique-aerien',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Terrestre');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Terrestre','transport-et-logistique-terrestre',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Maritime');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Maritime','transport-et-logistique-maritime',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Logistique');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Logistique','transport-et-logistique-logistique',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Manutention');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Manutention','transport-et-logistique-manutention',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Transit');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Transit','transport-et-logistique-transit',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Location de VTC');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Location de VTC','transport-et-logistique-location-de-vtc',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Livraison express');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Livraison express','transport-et-logistique-livraison-express',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Déménagement');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Déménagement','transport-et-logistique-demenagement',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Chauffeurs privés');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Chauffeurs privés','transport-et-logistique-chauffeurs-prives',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Covoiturage');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Covoiturage','transport-et-logistique-covoiturage',domain_id) returning id into category_id;
  end if;
  select id into domain_id from public.activity_sectors where parent_id is null and lower(trim(name))=lower('VOYAGE ET TOURISME');
  if domain_id is null then
    insert into public.activity_sectors(name,slug) values('VOYAGE ET TOURISME','domaine-voyage-et-tourisme') returning id into domain_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Agence de voyage');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Agence de voyage','voyage-et-tourisme-agence-de-voyage',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Billetterie');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Billetterie','voyage-et-tourisme-billetterie',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Conciergerie Tourisme');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Conciergerie Tourisme','voyage-et-tourisme-conciergerie-tourisme',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Hôtellerie et Maisons d’hôtes');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Hôtellerie et Maisons d’hôtes','voyage-et-tourisme-hotellerie-et-maisons-dhotes',domain_id) returning id into category_id;
  end if;
  select id into category_id from public.activity_sectors where parent_id=domain_id and lower(trim(name))=lower('Guides touristiques');
  if category_id is null then
    insert into public.activity_sectors(name,slug,parent_id) values('Guides touristiques','voyage-et-tourisme-guides-touristiques',domain_id) returning id into category_id;
  end if;
end $import$;
commit;
