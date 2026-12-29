-- FieldKit 1.8 expansion translations. Locale order matches Settings and installer.
-- All names, identifiers and saved values remain in their original representation.
local L={}
local rows=[=[
Deposit wallet to BUCK ME	钱包存入 BUCK ME	Bargeld auf BUCK ME einzahlen	Depositar efectivo en BUCK ME	Déposer des espèces sur BUCK ME	Внести наличные в BUCK ME	將現金存入 BUCK ME	將現金存入 BUCK ME
Withdraw BUCK ME to wallet	从 BUCK ME 提取现金	Bargeld von BUCK ME abheben	Retirar efectivo de BUCK ME	Retirer des espèces de BUCK ME	Снять наличные с BUCK ME	從 BUCK ME 提領現金	從 BUCK ME 提取現金
Buy foreign currency	购买外币	Fremdwährung kaufen	Comprar divisas	Acheter des devises	Купить иностранную валюту	購買外幣	買入外幣
Sell foreign currency	出售外币	Fremdwährung verkaufen	Vender divisas	Vendre des devises	Продать иностранную валюту	出售外幣	賣出外幣
Bank unavailable	银行不可用	Bank nicht verfügbar	Banco no disponible	Banque indisponible	Банк недоступен	銀行無法使用	銀行未能使用
Pending bank receipt	银行交易待确认	Bankbeleg ausstehend	Comprobante pendiente	Reçu bancaire en attente	Банковская операция ожидает подтверждения	銀行交易待確認	銀行交易待確認
Insufficient funds	资金不足	Guthaben nicht ausreichend	Fondos insuficientes	Fonds insuffisants	Недостаточно средств	餘額不足	結餘不足
Invalid amount	金额无效	Ungültiger Betrag	Importe no válido	Montant invalide	Недопустимая сумма	無效金額	無效金額
Insufficient funds or account capacity	余额不足或超出账户限额	Guthaben oder Kontolimit nicht ausreichend	Fondos insuficientes o límite de cuenta	Fonds insuffisants ou plafond du compte	Недостаточно средств или превышен лимит счёта	餘額不足或超過帳戶上限	結餘不足或超出戶口上限
Bank reservation refused	银行交易预留失败	Bankreservierung abgelehnt	Reserva bancaria rechazada	Réservation bancaire refusée	Не удалось зарезервировать средства	銀行交易預留失敗	銀行交易預留失敗
Transaction complete	交易完成	Transaktion abgeschlossen	Transacción completada	Transaction terminée	Операция завершена	交易完成	交易完成
Bank receipt pending; verify balances	交易待确认，请核对余额	Beleg ausstehend; Kontostände prüfen	Comprobante pendiente; verifica los saldos	Reçu en attente ; vérifiez les soldes	Операция не подтверждена; проверьте остатки	交易待確認，請核對餘額	交易待確認，請核對結餘
Bank receipt uncertain; do not repeat	交易结果不明，请勿重复操作	Unklarer Beleg; nicht erneut ausführen	Comprobante incierto; no repitas	Reçu incertain ; ne recommencez pas	Результат неизвестен; не повторяйте операцию	交易結果不明，請勿重複操作	交易結果不明，請勿重複操作
Payment refused; restored	付款失败，资金已恢复	Zahlung abgelehnt; Guthaben wiederhergestellt	Pago rechazado; saldo restaurado	Paiement refusé ; solde rétabli	Платёж отклонён; средства восстановлены	付款失敗，資金已復原	付款失敗，款項已退回
Save refused; original data retained	保存失败，原数据已保留	Speichern fehlgeschlagen; Originaldaten erhalten	Guardado rechazado; datos originales conservados	Sauvegarde refusée ; données d’origine conservées	Сохранение отклонено; исходные данные сохранены	儲存失敗，原始資料已保留	儲存失敗，原有資料已保留
Unsettled reservation cleared	未结算的预留已清除	Offene Reservierung aufgehoben	Reserva sin liquidar anulada	Réservation non réglée annulée	Незавершённое резервирование снято	未結算的預留已清除	未結算的預留已取消
Confirmed bank receipt	银行交易已确认	Bankbeleg bestätigt	Comprobante bancario confirmado	Reçu bancaire confirmé	Банковская операция подтверждена	銀行交易已確認	銀行交易已確認
Receipt uncertain; restore verified save before trading	交易结果不明，交易前请恢复已验证存档	Beleg unklar; geprüften Spielstand laden	Comprobante incierto; restaura una partida verificada	Reçu incertain ; restaurez une sauvegarde vérifiée	Результат неизвестен; восстановите проверенное сохранение	交易結果不明，交易前請恢復已驗證存檔	交易結果不明，交易前請還原已驗證存檔
Confirm again to settle	再次确认以完成交易	Erneut bestätigen zum Abschluss	Confirma de nuevo para liquidar	Confirmez à nouveau pour valider	Подтвердите ещё раз для расчёта	再次確認以完成交易	再次確認以完成交易
FIELDKIT / BUCK ME BANK	FIELDKIT / BUCK ME 银行	FIELDKIT / BUCK ME BANK	FIELDKIT / BANCO BUCK ME	FIELDKIT / BANQUE BUCK ME	FIELDKIT / БАНК BUCK ME	FIELDKIT / BUCK ME 銀行	FIELDKIT / BUCK ME 銀行
STOCKS	股票	AKTIEN	ACCIONES	ACTIONS	АКЦИИ	股票	股票
CRYPTO	数字货币	KRYPTOWÄHRUNGEN	CRIPTOMONEDAS	CRYPTOMONNAIES	КРИПТОВАЛЮТЫ	加密貨幣	加密貨幣
BANK / ATM	银行 / 取款机	BANK / GELDAUTOMAT	BANCO / CAJERO	BANQUE / DAB	БАНК / БАНКОМАТ	銀行 / 提款機	銀行 / 自動櫃員機
CASH WALLET	现金钱包	BARGELD	EFECTIVO	ESPÈCES	НАЛИЧНЫЕ	現金錢包	現金錢包
BUCK ME / USD	BUCK ME / 美元	BUCK ME / USD	BUCK ME / USD	BUCK ME / USD	BUCK ME / USD	BUCK ME / 美元	BUCK ME / 美元
LIQUID TOTAL / USD	流动资金总额 / 美元	LIQUIDE MITTEL / USD	TOTAL LÍQUIDO / USD	LIQUIDITÉS / USD	ЛИКВИДНЫЕ СРЕДСТВА / USD	流動資金總額 / 美元	流動資金總額 / 美元
TOTAL NET WORTH / USD	总净资产 / 美元	NETTOVERMÖGEN / USD	PATRIMONIO NETO / USD	PATRIMOINE NET / USD	ЧИСТЫЕ АКТИВЫ / USD	總淨資產 / 美元	總淨資產 / 美元
CASH SERVICES	现金服务	BARGELDDIENSTE	SERVICIOS DE CAJA	SERVICES D’ESPÈCES	ОПЕРАЦИИ С НАЛИЧНЫМИ	現金服務	現金服務
SELECTED	已选	AUSGEWÄHLT	SELECCIONADO	SÉLECTIONNÉ	ВЫБРАНО	已選取	已選
AMOUNT	金额	BETRAG	IMPORTE	MONTANT	СУММА	金額	金額
MAX	最大	MAX.	MÁX.	MAX.	МАКС.	最大	最大
PENDING RECEIPT / CONFIRM TO RECONCILE	交易待确认 / 确认以对账	BELEG OFFEN / ABGLEICH BESTÄTIGEN	COMPROBANTE PENDIENTE / CONCILIAR	REÇU EN ATTENTE / CONFIRMER	ОПЕРАЦИЯ ОЖИДАЕТ / ПОДТВЕРДИТЕ СВЕРКУ	交易待確認 / 確認以對帳	交易待確認 / 確認以對數
CONFIRM TRANSACTION	确认交易	TRANSAKTION BESTÄTIGEN	CONFIRMAR TRANSACCIÓN	CONFIRMER LA TRANSACTION	ПОДТВЕРДИТЬ ОПЕРАЦИЮ	確認交易	確認交易
TRANSACTION PREVIEW	交易预览	TRANSAKTIONSVORSCHAU	VISTA PREVIA DE TRANSACCIÓN	APERÇU DE LA TRANSACTION	ПРОСМОТР ОПЕРАЦИИ	交易預覽	交易預覽
FOREIGN CURRENCY ACCOUNTS	外币账户	FREMDWÄHRUNGSKONTEN	CUENTAS EN DIVISAS	COMPTES EN DEVISES	ВАЛЮТНЫЕ СЧЕТА	外幣帳戶	外幣戶口
RECENT BANK TRANSACTIONS	近期银行交易	LETZTE BANKTRANSAKTIONEN	OPERACIONES BANCARIAS RECIENTES	DERNIÈRES OPÉRATIONS BANCAIRES	ПОСЛЕДНИЕ БАНКОВСКИЕ ОПЕРАЦИИ	近期銀行交易	近期銀行交易
No transactions yet	暂无交易	Noch keine Transaktionen	Aún no hay operaciones	Aucune transaction pour le moment	Операций пока нет	尚無交易	暫無交易
UP/DOWN SERVICE  |  LEFT/RIGHT AMOUNT  |  CONTEXT CURRENCY  |  REMOVE MAX  |  CONFIRM	上下服务 | 左右金额 | 情境键货币 | 删除键最大 | 确认	↑/↓ DIENST | ←/→ BETRAG | KONTEXT WÄHRUNG | ENTF MAX | BESTÄTIGEN	↑/↓ SERVICIO | ←/→ IMPORTE | CONTEXTO DIVISA | ELIMINAR MÁX. | CONFIRMAR	↑/↓ SERVICE | ←/→ MONTANT | CONTEXTE DEVISE | SUPPR. MAX | CONFIRMER	↑/↓ УСЛУГА | ←/→ СУММА | КОНТЕКСТ ВАЛЮТА | УДАЛЕНИЕ МАКС. | ПОДТВЕРДИТЬ	上下服務 | 左右金額 | 情境鍵幣別 | 刪除鍵最大 | 確認	上下服務 | 左右金額 | 功能鍵貨幣 | 刪除鍵最大 | 確認
FX DAY {1} | Reference: 28 Dec 2026 | Fictional market fluctuations	汇率第 {1} 天 | 基准：2026年12月28日 | 模拟市场波动	WECHSELKURS-TAG {1} | Referenz: 28.12.2026 | Simulierte Kurse	DÍA DE CAMBIO {1} | Referencia: 28/12/2026 | Mercado simulado	CHANGE JOUR {1} | Référence : 28/12/2026 | Marché simulé	ДЕНЬ КУРСА {1} | База: 28.12.2026 | Симуляция рынка	匯率第 {1} 天 | 基準：2026年12月28日 | 模擬市場波動	匯率第 {1} 日 | 基準：2026年12月28日 | 模擬市場波動
{1}  |  DAY {2}	{1} | 第 {2} 天	{1} | TAG {2}	{1} | DÍA {2}	{1} | JOUR {2}	{1} | ДЕНЬ {2}	{1} | 第 {2} 天	{1} | 第 {2} 日
Name saved	名称已保存	Name gespeichert	Nombre guardado	Nom enregistré	Имя сохранено	名稱已儲存	名稱已儲存
Cannot change a deployed settler	无法调整出任务的居民	Eingesetzter Siedler nicht änderbar	No se puede modificar a un colono desplegado	Impossible de modifier un colon en mission	Нельзя изменить поселенца в экспедиции	無法調整出任務的居民	無法更改出任務的居民
Assignment saved	任务分配已保存	Auftrag gespeichert	Asignación guardada	Affectation enregistrée	Назначение сохранено	任務分配已儲存	任務分配已儲存
Settler already deployed	居民已出任务	Siedler bereits im Einsatz	Colono ya desplegado	Colon déjà en mission	Поселенец уже в экспедиции	居民已出任務	居民已出任務
Settler dispatched	居民已派出	Siedler entsandt	Colono enviado	Colon envoyé	Поселенец отправлен	居民已派出	居民已派出
Settler is deployed	居民正在出任务	Siedler im Einsatz	Colono desplegado	Colon en mission	Поселенец в экспедиции	居民正在出任務	居民正在出任務
Requires mixed ammo cache	需要混合弹药箱	Gemischter Munitionsvorrat nötig	Requiere alijo de munición mixta	Réserve de munitions mixtes requise	Нужен смешанный запас боеприпасов	需要混合彈藥箱	需要混合彈藥箱
Settler armed	居民已武装	Siedler bewaffnet	Colono armado	Colon armé	Поселенец вооружён	居民已武裝	居民已武裝
Settler training	居民训练	Siedlertraining	Entrenamiento del colono	Entraînement du colon	Обучение поселенца	居民訓練	居民訓練
Settlement supplies delivered	定居点补给已送达	Siedlungsvorräte geliefert	Suministros de asentamiento entregados	Provisions du refuge livrées	Припасы доставлены в поселение	定居點補給已送達	定居點補給已送達
Confirm upgrade {1}	确认升级 {1}	Ausbau bestätigen {1}	Confirmar mejora {1}	Confirmer l’amélioration {1}	Подтвердить улучшение {1}	確認升級 {1}	確認升級 {1}
Already controlled	已控制	Bereits kontrolliert	Ya controlado	Déjà contrôlé	Уже под контролем	已控制	已控制
Train and arm settlers to improve attack power	训练并武装居民以提升攻击力	Siedler trainieren und bewaffnen	Entrena y arma colonos para aumentar el ataque	Entraînez et armez les colons pour augmenter l’attaque	Обучайте и вооружайте поселенцев для усиления атаки	訓練並武裝居民以提升攻擊力	訓練及武裝居民以提升攻擊力
Confirm settlement conquest	确认占领定居点	Eroberung bestätigen	Confirmar conquista del asentamiento	Confirmer la conquête du refuge	Подтвердить захват поселения	確認佔領定居點	確認佔領定居點
Settlement captured	已占领定居点	Siedlung erobert	Asentamiento conquistado	Refuge conquis	Поселение захвачено	已佔領定居點	已佔領定居點
Equipped or protected weapon	已装备或受保护的武器	Ausgerüstete oder geschützte Waffe	Arma equipada o protegida	Arme équipée ou protégée	Оружие экипировано или защищено	已裝備或受保護的武器	已裝備或受保護的武器
Stash transfer complete	储藏转移完成	Lagertransfer abgeschlossen	Transferencia al almacén completada	Transfert de réserve terminé	Перенос в тайник завершён	儲藏移轉完成	儲藏轉移完成
Capacity or quantity unavailable; nothing moved	容量或数量不足，未转移	Platz oder Menge fehlt; nichts übertragen	Capacidad o cantidad insuficiente; nada transferido	Capacité ou quantité insuffisante ; aucun transfert	Недостаточно места или предметов; перенос отменён	容量或數量不足，未移轉	容量或數量不足，未轉移
FIELDKIT / BASE OF OPERATIONS	FIELDKIT / 行动基地	FIELDKIT / OPERATIONSZENTRALE	FIELDKIT / BASE DE OPERACIONES	FIELDKIT / BASE D’OPÉRATIONS	FIELDKIT / ОПЕРАТИВНАЯ БАЗА	FIELDKIT / 行動基地	FIELDKIT / 行動基地
BASE	基地	BASIS	BASE	BASE	БАЗА	基地	基地
INDUSTRY	工业	INDUSTRIE	INDUSTRIA	INDUSTRIE	ПРОИЗВОДСТВО	工業	工業
SETTLERS	居民	SIEDLER	COLONOS	COLONS	ПОСЕЛЕНЦЫ	居民	居民
UPGRADES	升级	AUSBAU	MEJORAS	AMÉLIORATIONS	УЛУЧШЕНИЯ	升級	升級
TERRITORY	领地	GEBIET	TERRITORIO	TERRITOIRE	ТЕРРИТОРИЯ	領地	領地
STASH	储藏库	LAGER	ALMACÉN	RÉSERVE	ТАЙНИК	儲藏庫	儲藏庫
Settlement initializes in free roam	定居点在自由活动时初始化	Siedlung startet im freien Spiel	El asentamiento se inicia en juego libre	Le refuge s’initialise en jeu libre	Поселение запускается в свободной игре	定居點在自由活動時初始化	定居點在自由活動時初始化
FOOD / WATER	食物 / 水	NAHRUNG / WASSER	COMIDA / AGUA	NOURRITURE / EAU	ЕДА / ВОДА	食物 / 水	食物 / 水
HAPPINESS	幸福度	ZUFRIEDENHEIT	FELICIDAD	BONHEUR	СЧАСТЬЕ	幸福度	幸福度
STRESS / RADIATION	压力 / 辐射	STRESS / STRAHLUNG	ESTRÉS / RADIACIÓN	STRESS / RADIATION	СТРЕСС / РАДИАЦИЯ	壓力 / 輻射	壓力 / 輻射
ATTACK / DEFENSE	攻击 / 防御	ANGRIFF / VERTEIDIGUNG	ATAQUE / DEFENSA	ATTAQUE / DÉFENSE	АТАКА / ЗАЩИТА	攻擊 / 防禦	攻擊 / 防禦
ARMED	已武装	BEWAFFNET	ARMADO	ARMÉ	ВООРУЖЁН	已武裝	已武裝
UNARMED	未武装	UNBEWAFFNET	DESARMADO	NON ARMÉ	БЕЗ ОРУЖИЯ	未武裝	未武裝
AT SETTLEMENT	在定居点	IN DER SIEDLUNG	EN ASENTAMIENTO	AU REFUGE	В ПОСЕЛЕНИИ	在定居點	在定居點
Context: rename	情境键：重命名	Kontext: Umbenennen	Contexto: renombrar	Contexte : renommer	Контекст: переименовать	情境鍵：重新命名	功能鍵：重新命名
Remove: dispatch selected settler	删除键：派出选中居民	Entf: gewählten Siedler entsenden	Eliminar: enviar colono seleccionado	Suppr. : envoyer le colon choisi	Удаление: отправить выбранного поселенца	刪除鍵：派出選取居民	刪除鍵：派出所選居民
Left/right: change assignment	左右：更改任务	Links/rechts: Auftrag ändern	Izq./der.: cambiar asignación	Gauche/droite : changer l’affectation	Влево/вправо: сменить задание	左右：變更任務	左右：更改任務
SETTLEMENT SUPPORT	定居点支持	SIEDLUNGSVERSORGUNG	APOYO AL ASENTAMIENTO	SOUTIEN AU REFUGE	ПОДДЕРЖКА ПОСЕЛЕНИЯ	定居點支援	定居點支援
Housing capacity: {1}	住房容量：{1}	Wohnraum: {1}	Capacidad de vivienda: {1}	Capacité de logement : {1}	Вместимость жилья: {1}	住房容量：{1}	住房容量：{1}
Left: deliver up to 10 rations	左：送最多10份口粮	Links: bis zu 10 Rationen liefern	Izquierda: entregar hasta 10 raciones	Gauche : livrer jusqu’à 10 rations	Влево: доставить до 10 пайков	左：送最多10份口糧	左：送最多10份口糧
Right: deliver up to 10 water	右：送最多10份水	Rechts: bis zu 10 Wasser liefern	Derecha: entregar hasta 10 de agua	Droite : livrer jusqu’à 10 eaux	Вправо: доставить до 10 ед. воды	右：送最多10份水	右：送最多10份水
Context: rename settlement	情境键：重命名定居点	Kontext: Siedlung umbenennen	Contexto: renombrar asentamiento	Contexte : renommer le refuge	Контекст: переименовать поселение	情境鍵：重新命名定居點	功能鍵：重新命名定居點
Confirm twice: upgrade	确认两次：升级	Zweimal bestätigen: Ausbau	Confirma dos veces: mejorar	Confirmer deux fois : améliorer	Двойное подтверждение: улучшить	確認兩次：升級	確認兩次：升級
Production uses base power.	生产消耗基地电力。	Produktion verbraucht Basisstrom.	La producción usa energía de la base.	La production utilise l’énergie de la base.	Производство расходует энергию базы.	生產消耗基地電力。	生產消耗基地電力。
YOUR SETTLEMENT	你的定居点	DEINE SIEDLUNG	TU ASENTAMIENTO	VOTRE REFUGE	ВАШЕ ПОСЕЛЕНИЕ	你的定居點	你的定居點
Population {1}  |  Defense {2}	人口 {1} | 防御 {2}	Bevölkerung {1} | Verteidigung {2}	Población {1} | Defensa {2}	Population {1} | Défense {2}	Население {1} | Защита {2}	人口 {1} | 防禦 {2}	人口 {1} | 防禦 {2}
Confirm twice to conquer if attack power is sufficient	攻击力足够时确认两次以占领	Bei genug Angriffskraft zweimal bestätigen	Confirma dos veces para conquistar si tienes ataque suficiente	Confirmez deux fois pour conquérir si l’attaque suffit	Подтвердите дважды для захвата при достаточной атаке	攻擊力足夠時確認兩次以佔領	攻擊力足夠時確認兩次以佔領
Q/E or LT/RT SUBTAB  |  ARROWS / D-PAD SELECT  |  CONFIRM ACTION	Q/E 或 LT/RT 子页 | 方向键选择 | 确认	Q/E ODER LT/RT TAB | PFEILE/STEUERKREUZ | BESTÄTIGEN	Q/E O LT/RT PESTAÑA | FLECHAS/CRUCETA | CONFIRMAR	Q/E OU LT/RT ONGLET | FLÈCHES/CROIX | CONFIRMER	Q/E ИЛИ LT/RT ВКЛАДКА | СТРЕЛКИ/КРЕСТОВИНА | ПОДТВЕРДИТЬ	Q/E 或 LT/RT 子頁 | 方向鍵選取 | 確認	Q/E 或 LT/RT 子頁 | 方向鍵選擇 | 確認
MASS STORAGE	大型储藏库	GROSSLAGER	ALMACÉN MASIVO	GRANDE RÉSERVE	БОЛЬШОЙ ТАЙНИК	大型儲藏庫	大型儲藏庫
2,000 / TYPE	每类 2,000	2.000 / TYP	2.000 / TIPO	2 000 / TYPE	2 000 / ТИП	每類 2,000	每類 2,000
TRANSFER DIRECTION	转移方向	TRANSFERRICHTUNG	DIRECCIÓN DE TRANSFERENCIA	SENS DU TRANSFERT	НАПРАВЛЕНИЕ ПЕРЕНОСА	移轉方向	轉移方向
DEPOSIT	存入	EINLAGERN	DEPOSITAR	DÉPOSER	ПОЛОЖИТЬ	存入	存入
WITHDRAW	取出	ENTNEHMEN	RETIRAR	RETIRER	ЗАБРАТЬ	取出	取出
QUANTITY	数量	MENGE	CANTIDAD	QUANTITÉ	КОЛИЧЕСТВО	數量	數量
ITEM	物品	GEGENSTAND	OBJETO	OBJET	ПРЕДМЕТ	物品	物品
BACKPACK	背包	RUCKSACK	MOCHILA	SAC À DOS	РЮКЗАК	背包	背囊
CONTEXT DIRECTION  |  LEFT/RIGHT AMOUNT  |  CONFIRM TRANSFER  |  REMOVE MAX 500	情境键方向 | 左右数量 | 确认转移 | 删除键最多500	KONTEXT RICHTUNG | ←/→ MENGE | BESTÄTIGEN | ENTF MAX 500	CONTEXTO DIRECCIÓN | ←/→ CANTIDAD | CONFIRMAR | ELIMINAR MÁX. 500	CONTEXTE SENS | ←/→ QUANTITÉ | CONFIRMER | SUPPR. MAX 500	КОНТЕКСТ НАПРАВЛЕНИЕ | ←/→ КОЛИЧЕСТВО | ПОДТВЕРДИТЬ | УДАЛЕНИЕ МАКС. 500	情境鍵方向 | 左右數量 | 確認移轉 | 刪除鍵最多500	功能鍵方向 | 左右數量 | 確認轉移 | 刪除鍵最多500
Companion profile storage full	同伴档案存储已满	Begleiterprofilspeicher voll	Almacenamiento de perfiles lleno	Stockage des profils plein	Хранилище профилей спутников заполнено	同伴檔案儲存已滿	同伴檔案儲存已滿
Squad assigned	已分配小队	Trupp zugewiesen	Escuadrón asignado	Escouade affectée	Отряд назначен	已分配小隊	已分配小隊
Use Expedition page to claim rewards	在远征页领取奖励	Belohnungen im Expeditionsmenü abholen	Reclama recompensas en Expediciones	Récupérez les récompenses dans Expéditions	Заберите награду на странице экспедиций	在遠征頁領取獎勵	在遠征頁領取獎勵
Requires first aid kit	需要急救包	Erste-Hilfe-Set nötig	Requiere botiquín	Trousse de secours requise	Нужна аптечка	需要急救包	需要急救包
Companion treated	同伴已治疗	Begleiter behandelt	Compañero tratado	Compagnon soigné	Спутник вылечен	同伴已治療	同伴已治理
Equipment supplied	装备已补给	Ausrüstung geliefert	Equipo suministrado	Équipement fourni	Снаряжение выдано	裝備已補給	裝備已補給
Specialization mastered	专精已满级	Spezialisierung gemeistert	Especialización dominada	Spécialisation maîtrisée	Специализация освоена	專精已滿級	專精已滿級
Companion specialization	同伴专精	Begleiterspezialisierung	Especialización del compañero	Spécialisation du compagnon	Специализация спутника	同伴專精	同伴專精
FIELDKIT / COMPANION COMMAND	FIELDKIT / 同伴指挥	FIELDKIT / BEGLEITERKOMMANDO	FIELDKIT / MANDO DE COMPAÑEROS	FIELDKIT / COMMANDEMENT DES COMPAGNONS	FIELDKIT / УПРАВЛЕНИЕ СПУТНИКАМИ	FIELDKIT / 同伴指揮	FIELDKIT / 同伴指揮
ROSTER	名册	LISTE	LISTA	EFFECTIF	СПИСОК	名冊	名冊
EXPEDITIONS	远征	EXPEDITIONEN	EXPEDICIONES	EXPÉDITIONS	ЭКСПЕДИЦИИ	遠征	遠征
COMPANIONS	同伴	BEGLEITER	COMPAÑEROS	COMPAGNONS	СПУТНИКИ	同伴	同伴
INVINCIBILITY	无敌	UNVERWUNDBARKEIT	INVULNERABILIDAD	INVULNÉRABILITÉ	НЕУЯЗВИМОСТЬ	無敵	無敵
ON	开启	AN	ACTIVO	ACTIF	ВКЛ.	開啟	開啟
OFF	关闭	AUS	INACTIVO	INACTIF	ВЫКЛ.	關閉	關閉
PROTECTION	保护	SCHUTZ	PROTECCIÓN	PROTECTION	ЗАЩИТА	保護	保護
Remove / X to toggle	删除键 / X 切换	Entf / X umschalten	Eliminar / X alternar	Suppr. / X basculer	Удаление / X переключить	刪除鍵 / X 切換	刪除鍵 / X 切換
Steadfast	坚定	Standhaft	Firme	Indéfectible	Стойкий	堅定	堅定
Independent	独立	Unabhängig	Independiente	Indépendant	Независимый	獨立	獨立
Cautious	谨慎	Vorsichtig	Prudente	Prudent	Осторожный	謹慎	謹慎
Resourceful	机智	Einfallsreich	Ingenioso	Ingénieux	Находчивый	機智	機智
Bold	勇敢	Kühn	Audaz	Audacieux	Смелый	勇敢	勇敢
LOYALTY	忠诚度	LOYALITÄT	LEALTAD	LOYAUTÉ	ВЕРНОСТЬ	忠誠度	忠誠度
MORALE	士气	MORAL	MORAL	MORAL	БОЕВОЙ ДУХ	士氣	士氣
SPECIALIZATION	专精	SPEZIALISIERUNG	ESPECIALIZACIÓN	SPÉCIALISATION	СПЕЦИАЛИЗАЦИЯ	專精	專精
INJURY	伤势	VERLETZUNG	LESIÓN	BLESSURE	ТРАВМА	傷勢	傷勢
SUPPLIED / FIELD KIT	已配发野战装备	AUSGERÜSTET / FELDAUSRÜSTUNG	EQUIPADO / EQUIPO DE CAMPO	ÉQUIPÉ / MATÉRIEL DE TERRAIN	СНАБЖЁН / ПОЛЕВОЙ КОМПЛЕКТ	已配發野戰裝備	已配發野戰裝備
EQUIPMENT / NEEDS AMMO CACHE	装备 / 需要弹药箱	AUSRÜSTUNG / MUNITIONSVORRAT NÖTIG	EQUIPO / REQUIERE MUNICIÓN	ÉQUIPEMENT / MUNITIONS REQUISES	СНАРЯЖЕНИЕ / НУЖНЫ БОЕПРИПАСЫ	裝備 / 需要彈藥箱	裝備 / 需要彈藥箱
Trusted	信任	Vertraut	De confianza	De confiance	Доверенный	信任	信任
New ally	新盟友	Neuer Verbündeter	Nuevo aliado	Nouvel allié	Новый союзник	新盟友	新盟友
Treat	治疗	Behandeln	Tratar	Soigner	Лечить	治療	治理
Supply equipment	配发装备	Ausrüstung liefern	Suministrar equipo	Fournir équipement	Выдать снаряжение	配發裝備	配發裝備
Train specialization	专精训练	Spezialisierung trainieren	Entrenar especialización	Entraîner la spécialisation	Развить специализацию	專精訓練	專精訓練
Assignments completed: {1}  |  PgDn deploy / PgUp claim	完成任务：{1} | PgDn 派出 / PgUp 领取	Aufträge: {1} | Bild↓ einsetzen / Bild↑ abholen	Misiones: {1} | AvPág enviar / RePág reclamar	Missions : {1} | PgDn envoyer / PgUp récupérer	Заданий: {1} | PgDn отправить / PgUp забрать	完成任務：{1} | PgDn 派出 / PgUp 領取	完成任務：{1} | PgDn 派出 / PgUp 領取
Recruit a survivor first	请先招募幸存者	Zuerst Überlebenden rekrutieren	Recluta primero a un superviviente	Recrutez d’abord un survivant	Сначала наймите выжившего	請先招募倖存者	請先招募倖存者
UP/DOWN MEMBER  |  LEFT/RIGHT SQUAD  |  CONTEXT RENAME  |  REMOVE INVINCIBILITY	上下成员 | 左右小队 | 情境键重命名 | 删除键无敌	↑/↓ MITGLIED | ←/→ TRUPP | KONTEXT NAME | ENTF SCHUTZ	↑/↓ MIEMBRO | ←/→ ESCUADRÓN | CONTEXTO NOMBRE | ELIMINAR INVULNERABILIDAD	↑/↓ MEMBRE | ←/→ ESCOUADE | CONTEXTE NOM | SUPPR. INVULNÉRABILITÉ	↑/↓ УЧАСТНИК | ←/→ ОТРЯД | КОНТЕКСТ ИМЯ | УДАЛЕНИЕ НЕУЯЗВИМОСТЬ	上下成員 | 左右小隊 | 情境鍵重新命名 | 刪除鍵無敵	上下成員 | 左右小隊 | 功能鍵重新命名 | 刪除鍵無敵
Q/E / LT RT: BANK / ATM	Q/E / LT RT：银行 / 取款机	Q/E / LT RT: BANK / GELDAUTOMAT	Q/E / LT RT: BANCO / CAJERO	Q/E / LT RT : BANQUE / DAB	Q/E / LT RT: БАНК / БАНКОМАТ	Q/E / LT RT：銀行 / 提款機	Q/E / LT RT：銀行 / 自動櫃員機
Scavenging	搜集物资	Plündern	Recolección de suministros	Récupération	Поиск припасов	搜尋物資	搜集物資
Settlement defense	定居点防御	Siedlungsschutz	Defensa del asentamiento	Défense du refuge	Защита поселения	定居點防禦	定居點防禦
Medical support	医疗支援	Medizinische Hilfe	Apoyo médico	Soutien médical	Медицинская помощь	醫療支援	醫療支援
Reconnaissance	侦察	Aufklärung	Reconocimiento	Reconnaissance	Разведка	偵察	偵察
Supply transportation	补给运输	Versorgungstransport	Transporte de suministros	Transport de provisions	Перевозка припасов	補給運輸	補給運輸
Housing	住房	Wohnraum	Vivienda	Logement	Жильё	住房	住房
Food production	食物生产	Nahrungsproduktion	Producción de comida	Production alimentaire	Производство еды	食物生產	食物生產
Water supply	供水	Wasserversorgung	Suministro de agua	Approvisionnement en eau	Водоснабжение	供水	供水
Heating	供暖	Heizung	Calefacción	Chauffage	Отопление	暖氣	供暖
Medical care	医疗服务	Medizinische Versorgung	Atención médica	Soins médicaux	Медицинская помощь	醫療照護	醫療服務
Radiation protection	辐射防护	Strahlenschutz	Protección radiológica	Protection radiologique	Радиационная защита	輻射防護	輻射防護
Training	训练	Ausbildung	Entrenamiento	Entraînement	Обучение	訓練	訓練
Fortifications	防御工事	Befestigungen	Fortificaciones	Fortifications	Укрепления	防禦工事	防禦工事
Party invincibility	小队无敌	Trupp-Unverwundbarkeit	Invulnerabilidad del grupo	Invulnérabilité du groupe	Неуязвимость отряда	小隊無敵	小隊無敵
Protect owned deployed companions from native damage.	保护已部署的己方同伴免受游戏原生伤害。	Schützt eigene eingesetzte Begleiter vor Spielschaden.	Protege a los compañeros propios desplegados del daño del juego.	Protège les compagnons déployés des dégâts du jeu.	Защищает ваших развёрнутых спутников от урона игры.	保護已部署的己方同伴免受遊戲原生傷害。	保護已部署的己方同伴免受遊戲原生傷害。
Assignment: {1}	任务：{1}	Auftrag: {1}	Asignación: {1}	Affectation : {1}	Задание: {1}	任務：{1}	任務：{1}
EXPEDITION / {1}s	远征 / {1} 秒	EXPEDITION / {1} s	EXPEDICIÓN / {1} s	EXPÉDITION / {1} s	ЭКСПЕДИЦИЯ / {1} с	遠征 / {1} 秒	遠征 / {1} 秒
Confirm: train +10 / {1}	确认：训练+10 / {1}	Bestätigen: Training +10 / {1}	Confirmar: entrenar +10 / {1}	Confirmer : entraînement +10 / {1}	Подтвердить: обучение +10 / {1}	確認：訓練+10 / {1}	確認：訓練+10 / {1}
Confirm: arm / 1 ammo cache	确认：武装 / 1弹药箱	Bestätigen: bewaffnen / 1 Munitionsvorrat	Confirmar: armar / 1 alijo de munición	Confirmer : armer / 1 réserve de munitions	Подтвердить: вооружить / 1 запас боеприпасов	確認：武裝 / 1彈藥箱	確認：武裝 / 1彈藥箱
Confirm: {1}	确认：{1}	Bestätigen: {1}	Confirmar: {1}	Confirmer : {1}	Подтвердить: {1}	確認：{1}	確認：{1}
Relationship: {1}	关系：{1}	Beziehung: {1}	Relación: {1}	Relation : {1}	Отношение: {1}	關係：{1}	關係：{1}
LV {1}  /  {2}	等级 {1} / {2}	LV {1} / {2}	NV {1} / {2}	NIV {1} / {2}	УР. {1} / {2}	等級 {1} / {2}	等級 {1} / {2}
LV {1} / {2}	等级 {1} / {2}	LV {1} / {2}	NV {1} / {2}	NIV {1} / {2}	УР. {1} / {2}	等級 {1} / {2}	等級 {1} / {2}
LV {1} / 10   {2}	等级 {1} / 10　{2}	LV {1} / 10  {2}	NV {1} / 10  {2}	NIV {1} / 10  {2}	УР. {1} / 10  {2}	等級 {1} / 10　{2}	等級 {1} / 10　{2}
LV {1}	等级 {1}	LV {1}	NV {1}	NIV {1}	УР. {1}	等級 {1}	等級 {1}
Lv {1}	等级 {1}	Lv {1}	Nv {1}	Niv {1}	Ур. {1}	等級 {1}	等級 {1}
Ammo {1}	弹药 {1}	Munition {1}	Munición {1}	Munitions {1}	Боеприпасы {1}	彈藥 {1}	彈藥 {1}
{1} purchased for ${2} via {3}	已通过 {3} 花费 ${2} 购买 {1}	{1} für ${2} über {3} gekauft	{1} comprado por ${2} mediante {3}	{1} acheté pour ${2} via {3}	{1} куплено за ${2} через {3}	已透過 {3} 花費 ${2} 購買 {1}	已透過 {3} 花費 ${2} 購買 {1}
{1} saved	{1} 已保存	{1} gespeichert	{1} guardado	{1} enregistré	{1} сохранено	{1} 已儲存	{1} 已儲存
{1} Lv {2}	{1} 等级 {2}	{1} Lv {2}	{1} Nv {2}	{1} Niv {2}	{1} ур. {2}	{1} 等級 {2}	{1} 等級 {2}
Q/E / LT RT  INDUSTRY / SETTLERS / UPGRADES / TERRITORY / STASH	Q/E / LT RT 工业 / 居民 / 升级 / 领地 / 储藏	Q/E / LT RT INDUSTRIE / SIEDLER / AUSBAU / GEBIET / LAGER	Q/E / LT RT INDUSTRIA / COLONOS / MEJORAS / TERRITORIO / ALMACÉN	Q/E / LT RT INDUSTRIE / COLONS / AMÉLIORATIONS / TERRITOIRE / RÉSERVE	Q/E / LT RT ПРОИЗВОДСТВО / ПОСЕЛЕНЦЫ / УЛУЧШЕНИЯ / ТЕРРИТОРИЯ / ТАЙНИК	Q/E / LT RT 工業 / 居民 / 升級 / 領地 / 儲藏	Q/E / LT RT 工業 / 居民 / 升級 / 領地 / 儲藏
Q / E  LT / RT  EXPEDITION / COMPANIONS  |  LEFT / RIGHT PANEL  |  TAB / L1 R1 MAIN TAB  |  ESC / B CLOSE	Q/E LT/RT 远征 / 同伴 | 左右面板 | TAB / L1 R1 主菜单 | ESC/B 关闭	Q/E LT/RT EXPEDITION / BEGLEITER | ←/→ BEREICH | TAB/L1 R1 HAUPTTAB | ESC/B SCHLIESSEN	Q/E LT/RT EXPEDICIÓN / COMPAÑEROS | ←/→ PANEL | TAB/L1 R1 MENÚ | ESC/B CERRAR	Q/E LT/RT EXPÉDITION / COMPAGNONS | ←/→ PANNEAU | TAB/L1 R1 MENU | ESC/B FERMER	Q/E LT/RT ЭКСПЕДИЦИЯ / СПУТНИКИ | ←/→ ПАНЕЛЬ | TAB/L1 R1 МЕНЮ | ESC/B ЗАКРЫТЬ	Q/E LT/RT 遠征 / 同伴 | 左右面板 | TAB / L1 R1 主選單 | ESC/B 關閉	Q/E LT/RT 遠征 / 同伴 | 左右面板 | TAB / L1 R1 主選單 | ESC/B 關閉
Q / E   LT / RT   PARTY / EXPEDITION / COMPANIONS	Q/E LT/RT 小队 / 远征 / 同伴	Q/E LT/RT TRUPP / EXPEDITION / BEGLEITER	Q/E LT/RT GRUPO / EXPEDICIÓN / COMPAÑEROS	Q/E LT/RT GROUPE / EXPÉDITION / COMPAGNONS	Q/E LT/RT ОТРЯД / ЭКСПЕДИЦИЯ / СПУТНИКИ	Q/E LT/RT 小隊 / 遠征 / 同伴	Q/E LT/RT 小隊 / 遠征 / 同伴
Expedition unavailable	远征不可用	Expedition nicht verfügbar	Expedición no disponible	Expédition indisponible	Экспедиция недоступна	遠征無法使用	遠征未能使用
Select an available survivor	选择可用幸存者	Verfügbaren Überlebenden wählen	Elige un superviviente disponible	Choisir un survivant disponible	Выберите свободного выжившего	選擇可用倖存者	選擇可用生還者
Collect expedition rewards to free deployment space	领取远征奖励以腾出派遣名额	Expeditionsbelohnungen abholen, um Plätze freizugeben	Recoge recompensas para liberar plazas	Récupérer les récompenses pour libérer des places	Заберите награды, чтобы освободить места	領取遠征獎勵以釋出派遣名額	領取遠征獎勵以騰出派遣名額
Expedition save refused	远征保存失败	Expedition nicht gespeichert	No se guardó la expedición	Échec de sauvegarde de l'expédition	Экспедиция не сохранена	遠征儲存失敗	遠征儲存失敗
Survivor #{1} dispatched: {2}	幸存者 #{1} 已派遣：{2}	Überlebender #{1} entsandt: {2}	Superviviente #{1} enviado: {2}	Survivant #{1} envoyé : {2}	Выживший #{1} отправлен: {2}	倖存者 #{1} 已派遣：{2}	生還者 #{1} 已派遣：{2}
Survivor #{1} returned / rewards ready	幸存者 #{1} 归来 / 可领取奖励	Überlebender #{1} zurück / Belohnungen bereit	Superviviente #{1} regresó / recompensas listas	Survivant #{1} de retour / récompenses prêtes	Выживший #{1} вернулся / награды готовы	倖存者 #{1} 歸來 / 可領取獎勵	生還者 #{1} 歸來 / 可領取獎勵
Cash receipt uncertain; no repeat credit	现金收款未确认；请勿重复入账	Zahlungsbeleg unklar; keine erneute Gutschrift	Recibo incierto; sin segundo abono	Reçu incertain ; pas de second crédit	Платёж не подтверждён; повторное зачисление запрещено	現金收款未確認；請勿重複入帳	現金收款未確認；請勿重複入賬
Payment account unavailable	支付账户不可用	Zahlungskonto nicht verfügbar	Cuenta de pago no disponible	Compte de paiement indisponible	Платёжный счёт недоступен	付款帳戶無法使用	付款戶口未能使用
Weapon reward unavailable	武器奖励不可用	Waffenbelohnung nicht verfügbar	Recompensa de armas no disponible	Récompense d'armes indisponible	Награда оружием недоступна	武器獎勵無法使用	武器獎勵未能使用
Reward save refused; expedition retained	奖励保存失败；保留远征	Belohnung nicht gespeichert; Expedition bleibt	No se guardó la recompensa; expedición conservada	Récompense non sauvegardée ; expédition conservée	Награда не сохранена; экспедиция сохранена	獎勵儲存失敗；保留遠征	獎勵儲存失敗；保留遠征
{1} expedition weapons added to trade inventory	{1} 件远征武器已加入交易物品栏	{1} Expeditionswaffen im Handelsinventar	{1} armas añadidas al inventario de comercio	{1} armes ajoutées à l'inventaire de vente	{1} ед. оружия добавлено в торговый инвентарь	{1} 件遠征武器已加入交易物品欄	{1} 件遠征武器已加入交易物品欄
Cash reservation refused; weapons retained	现金预留失败；武器已保留	Geldreservierung fehlgeschlagen; Waffen behalten	Reserva de efectivo rechazada; armas conservadas	Réservation refusée ; armes conservées	Резервирование денег отклонено; оружие сохранено	現金預留失敗；武器已保留	現金預留失敗；武器已保留
Expedition complete / +${1} {2}	远征完成 / +${1} {2}	Expedition abgeschlossen / +${1} {2}	Expedición completada / +${1} {2}	Expédition terminée / +${1} {2}	Экспедиция завершена / +${1} {2}	遠征完成 / +${1} {2}	遠征完成 / +${1} {2}
Cash delivered; receipt save uncertain	现金已到账；收款记录未确认	Geld erhalten; Belegspeicherung unklar	Efectivo entregado; recibo no confirmado	Argent livré ; sauvegarde du reçu incertaine	Деньги получены; сохранение квитанции не подтверждено	現金已入帳；收款紀錄未確認	現金已入賬；收款紀錄未確認
Cash credit refused; retry pending reward	现金入账失败；重试待领取奖励	Gutschrift abgelehnt; Belohnung erneut abrufen	Abono rechazado; reintenta la recompensa	Crédit refusé ; réessayer la récompense	Зачисление отклонено; повторите получение награды	現金入帳失敗；重試待領獎勵	現金入賬失敗；重試待領獎勵
Cash credit uncertain; receipt locked against duplication	现金入账未确认；已锁定记录以防重复	Gutschrift unklar; Beleg gegen Duplikate gesperrt	Abono incierto; recibo bloqueado contra duplicados	Crédit incertain ; reçu verrouillé contre les doublons	Платёж не подтверждён; квитанция заблокирована от повторов	現金入帳未確認；已鎖定紀錄防止重複	現金入賬未確認；已鎖定紀錄防止重複
Uncertain receipt archived; no additional payment	未确认收款已归档；无额外付款	Unklarer Beleg archiviert; keine weitere Zahlung	Recibo incierto archivado; sin pago adicional	Reçu incertain archivé ; aucun paiement en plus	Спорная квитанция архивирована; без доплаты	未確認收款已封存；無額外付款	未確認收款已封存；無額外付款
Save refused; receipt retained	保存失败；保留收款记录	Speicherung fehlgeschlagen; Beleg erhalten	No se guardó; recibo conservado	Échec de sauvegarde ; reçu conservé	Сохранение отклонено; квитанция сохранена	儲存失敗；保留收款紀錄	儲存失敗；保留收款紀錄
Press Remove again to archive uncertain cash receipt	再次按移除归档未确认收款	Erneut Entfernen drücken, um Beleg zu archivieren	Pulsa Eliminar otra vez para archivar el recibo	Appuyer à nouveau sur Retirer pour archiver le reçu	Нажмите удаление снова для архивации квитанции	再次按移除封存未確認收款	再次按移除封存未確認收款
Survivor on expedition	幸存者正在远征	Überlebender auf Expedition	Superviviente en expedición	Survivant en expédition	Выживший в экспедиции	倖存者正在遠征	生還者正在遠征
ON EXPEDITION / {1}m	远征中 / {1}分	AUF EXPEDITION / {1} Min.	EN EXPEDICIÓN / {1} min	EN EXPÉDITION / {1} min	В ЭКСПЕДИЦИИ / {1} мин	遠征中 / {1}分	遠征中 / {1}分鐘
RECEIPT LOCKED	收款记录已锁定	BELEG GESPERRT	RECIBO BLOQUEADO	REÇU VERROUILLÉ	КВИТАНЦИЯ ЗАБЛОКИРОВАНА	收款紀錄已鎖定	收款紀錄已鎖定
REWARDS READY	奖励可领取	BELOHNUNGEN BEREIT	RECOMPENSAS LISTAS	RÉCOMPENSES PRÊTES	НАГРАДЫ ГОТОВЫ	獎勵可領取	獎勵可領取
FIELDKIT / PARTY / EXPEDITION	FIELDKIT / 小队 / 远征	FIELDKIT / TRUPP / EXPEDITION	FIELDKIT / GRUPO / EXPEDICIÓN	FIELDKIT / GROUPE / EXPÉDITION	FIELDKIT / ОТРЯД / ЭКСПЕДИЦИЯ	FIELDKIT / 小隊 / 遠征	FIELDKIT / 小隊 / 遠征
Assign survivors to timed off-screen missions. Claim recovered weapons and cash after return.	派遣幸存者执行限时任务。归来后领取武器与现金。	Überlebende auf zeitlich begrenzte Missionen schicken. Nach Rückkehr Waffen und Geld abholen.	Envía supervivientes a misiones temporizadas. Recoge armas y dinero al regresar.	Envoyez des survivants en mission chronométrée. Récupérez armes et argent à leur retour.	Отправляйте выживших на задания. По возвращении забирайте оружие и деньги.	派遣倖存者執行限時任務。歸來後領取武器與現金。	派遣生還者執行限時任務。歸來後領取武器與現金。
SURVIVORS	幸存者	ÜBERLEBENDE	SUPERVIVIENTES	SURVIVANTS	ВЫЖИВШИЕ	倖存者	生還者
AVAILABLE ASSIGNMENTS	可用任务	VERFÜGBARE AUFTRÄGE	MISIONES DISPONIBLES	MISSIONS DISPONIBLES	ДОСТУПНЫЕ ЗАДАНИЯ	可用任務	可用任務
FALLEN	阵亡	GEFALLEN	CAÍDO	TOMBÉ	ПОГИБ	陣亡	陣亡
AVAILABLE	可用	VERFÜGBAR	DISPONIBLE	DISPONIBLE	ДОСТУПЕН	可用	可用
{1}m  /  ${2}  /  {3} weapons	{1}分 / ${2} / {3} 件武器	{1} Min. / ${2} / {3} Waffen	{1} min / ${2} / {3} armas	{1} min / ${2} / {3} armes	{1} мин / ${2} / {3} ед. оружия	{1}分 / ${2} / {3} 件武器	{1}分鐘 / ${2} / {3} 件武器
{1}  /  {2}  /  ${3} + {4} weapons	{1} / {2} / ${3} + {4} 件武器	{1} / {2} / ${3} + {4} Waffen	{1} / {2} / ${3} + {4} armas	{1} / {2} / ${3} + {4} armes	{1} / {2} / ${3} + {4} ед. оружия	{1} / {2} / ${3} + {4} 件武器	{1} / {2} / ${3} + {4} 件武器
Returns automatically to the party when the timer ends.	计时结束后自动归队。	Kehrt nach Ablauf der Zeit automatisch zum Trupp zurück.	Regresa al grupo al acabar el tiempo.	Revient automatiquement dans le groupe à la fin du délai.	Автоматически вернётся в отряд по истечении времени.	計時結束後自動歸隊。	計時結束後自動歸隊。
Unconfirmed cash receipt; DELETE / X twice archives without payment.	收款未确认；按两次 DELETE / X 归档，不付款。	Unbestätigter Beleg; zweimal DELETE / X archiviert ohne Zahlung.	Recibo no confirmado; DELETE / X dos veces archiva sin pagar.	Reçu non confirmé ; DELETE / X deux fois archive sans paiement.	Квитанция не подтверждена; дважды DELETE / X для архивации без оплаты.	收款未確認；按兩次 DELETE / X 封存，不付款。	收款未確認；按兩次 DELETE / X 封存，不付款。
ENTER / A  CLAIM REWARDS  |  Weapons go to trade storage.	ENTER / A 领取奖励；武器进入交易库存。	ENTER / A BELOHNUNGEN ABHOLEN; Waffen ins Handelslager.	ENTER / A COBRAR RECOMPENSAS; armas al almacén de comercio.	ENTER / A RÉCUPÉRER LES RÉCOMPENSES ; armes en réserve de vente.	ENTER / A ЗАБРАТЬ НАГРАДЫ; оружие в торговый склад.	ENTER / A 領取獎勵；武器進入交易庫存。	ENTER / A 領取獎勵；武器進入交易庫存。
Select a survivor, then choose an assignment. Higher levels yield better rewards.	选择幸存者，再选择任务。等级越高，奖励越好。	Überlebenden und Auftrag wählen. Höhere Stufen bringen bessere Belohnungen.	Elige superviviente y misión. A mayor nivel, mejores recompensas.	Choisissez un survivant et une mission. Les niveaux élevés offrent de meilleures récompenses.	Выберите выжившего и задание. Выше уровень — лучше награды.	選擇倖存者，再選擇任務。等級越高，獎勵越好。	選擇生還者，再選擇任務。等級越高，獎勵越好。
LEFT / RIGHT panel  |  UP / DOWN selection  |  ENTER / A assign	左 / 右 面板；上 / 下 选择；ENTER / A 派遣	←/→ Bereich; ↑/↓ Auswahl; ENTER / A Zuweisen	←/→ panel; ↑/↓ selección; ENTER / A asignar	←/→ panneau ; ↑/↓ sélection ; ENTER / A affecter	←/→ панель; ↑/↓ выбор; ENTER / A назначить	左 / 右 面板；上 / 下 選擇；ENTER / A 派遣	左 / 右 面板；上 / 下 選擇；ENTER / A 派遣
Resource collection	资源收集	Ressourcensammlung	Recogida de recursos	Collecte de ressources	Сбор ресурсов	資源收集	資源收集
Vehicle recovery	车辆回收	Fahrzeugbergung	Recuperación de vehículos	Récupération de véhicules	Возврат транспорта	車輛回收	車輛回收
Research missions	研究任务	Forschungsmissionen	Misiones de investigación	Missions de recherche	Исследовательские задания	研究任務	研究任務
Bounty hunting	赏金猎杀	Kopfgeldjagd	Caza de recompensas	Chasse aux primes	Охота за наградой	賞金獵殺	賞金獵殺
Territory patrols	领地巡逻	Gebietspatrouillen	Patrullas territoriales	Patrouilles territoriales	Патрули территории	領地巡邏	領地巡邏
Wallet	钱包	Bargeld	Cartera	Portefeuille	Кошелёк	錢包	銀包
BUCK ME	BUCK ME	BUCK ME	BUCK ME	BUCK ME	BUCK ME	BUCK ME	BUCK ME
{1} unavailable	{1}不可用	{1} nicht verfügbar	{1} no disponible	{1} indisponible	{1} недоступен	{1}無法使用	{1}未能使用
Insufficient {1} funds	{1}余额不足	Unzureichendes Guthaben: {1}	Fondos insuficientes: {1}	Solde insuffisant : {1}	Недостаточно средств: {1}	{1}餘額不足	{1}結餘不足
{1} debit unconfirmed	{1}扣款未确认	Abbuchung von {1} unbestätigt	Cargo en {1} no confirmado	Débit {1} non confirmé	Списание {1} не подтверждено	{1}扣款未確認	{1}扣款未確認
{1} debit refused or unexpected	{1}扣款失败或异常	Abbuchung von {1} abgelehnt oder unerwartet	Cargo en {1} rechazado o inesperado	Débit {1} refusé ou inattendu	Списание {1} отклонено или неожиданно	{1}扣款失敗或異常	{1}扣款失敗或異常
Partial debit refunded	部分扣款已退回	Teilabbuchung erstattet	Cargo parcial reembolsado	Débit partiel remboursé	Частичное списание возвращено	部分扣款已退回	部分扣款已退回
Partial debit refund unconfirmed	部分扣款退款未确认	Teilerstattung unbestätigt	Reembolso parcial no confirmado	Remboursement partiel non confirmé	Возврат частичного списания не подтверждён	部分扣款退款未確認	部分扣款退款未確認
Save refused; {1} refunded	保存失败；{1}已退款	Speicherung fehlgeschlagen; {1} erstattet	No se guardó; {1} reembolsado	Échec de sauvegarde ; {1} remboursé	Сохранение отклонено; {1} возвращено	儲存失敗；{1}已退款	儲存失敗；{1}已退款
Save refused; refund unconfirmed	保存失败；退款未确认	Speicherung fehlgeschlagen; Erstattung unbestätigt	No se guardó; reembolso no confirmado	Échec de sauvegarde ; remboursement non confirmé	Сохранение отклонено; возврат не подтверждён	儲存失敗；退款未確認	儲存失敗；退款未確認
Upgrade unavailable or garment limit reached	升级不可用或已达装备上限	Verbesserung nicht verfügbar oder Ausrüstungslimit erreicht	Mejora no disponible o límite alcanzado	Amélioration indisponible ou limite atteinte	Улучшение недоступно или достигнут предел	升級無法使用或已達裝備上限	升級未能使用或已達裝備上限
Upgrade save refused	升级保存失败	Verbesserung nicht gespeichert	No se guardó la mejora	Amélioration non sauvegardée	Улучшение не сохранено	升級儲存失敗	升級儲存失敗
Karma HUD	善恶值界面	Karma-Anzeige	HUD de karma	HUD du karma	Индикатор кармы	善惡值介面	善惡值介面
Show the bottom karma bar without changing karma progression.	显示底部善恶值条，不影响善恶值变化。	Karmaleiste unten anzeigen, ohne den Fortschritt zu ändern.	Mostrar la barra inferior sin cambiar el progreso del karma.	Afficher la barre inférieure sans modifier la progression du karma.	Показывать нижнюю шкалу без изменения кармы.	顯示底部善惡值條，不影響善惡值變化。	顯示底部善惡值列，不影響善惡值變化。
ATTACK	攻击	ANGRIFF	ATAQUE	ATTAQUE	АТАКА	攻擊	攻擊
DEFENSE	防御	VERTEIDIGUNG	DEFENSA	DÉFENSE	ЗАЩИТА	防禦	防禦
EQUIPMENT	装备	AUSRÜSTUNG	EQUIPO	ÉQUIPEMENT	СНАРЯЖЕНИЕ	裝備	裝備
ASSIGNMENT	任务	AUFTRAG	ASIGNACIÓN	AFFECTATION	ЗАДАНИЕ	任務	任務
Housing determines settlement population capacity.	住房决定定居点人口上限。	Wohnraum bestimmt das Bevölkerungslimit.	La vivienda determina la capacidad de población.	Le logement détermine la capacité de population.	Жильё определяет вместимость поселения.	住房決定定居點人口上限。	住房決定定居點人口上限。
Powered production adds food every settlement tick.	供电时每轮生产食物。	Mit Strom wird pro Zyklus Nahrung erzeugt.	Con energía se producen alimentos cada ciclo.	Avec du courant, des aliments sont produits à chaque cycle.	При наличии питания еда производится каждый цикл.	供電時每輪生產食物。	供電時每輪生產食物。
Powered production adds water every settlement tick.	供电时每轮生产水。	Mit Strom wird pro Zyklus Wasser erzeugt.	Con energía se produce agua cada ciclo.	Avec du courant, de l’eau est produite à chaque cycle.	При наличии питания вода производится каждый цикл.	供電時每輪生產水。	供電時每輪生產水。
Powered heating improves happiness.	供电供暖提高幸福度。	Eine versorgte Heizung erhöht die Zufriedenheit.	La calefacción con energía mejora la felicidad.	Le chauffage alimenté augmente le bonheur.	Работающее отопление повышает счастье.	供電供暖提高幸福度。	供電供暖提高幸福度。
Powered medical care reduces stress.	供电医疗降低压力。	Medizinische Versorgung mit Strom senkt Stress.	La atención médica con energía reduce el estrés.	Les soins alimentés réduisent le stress.	Медицинская помощь при питании снижает стресс.	供電醫療降低壓力。	供電醫療降低壓力。
Reduces radiation exposure; powered filtration removes radiation.	降低辐射暴露；供电过滤清除辐射。	Senkt Strahlenbelastung; aktive Filter entfernen sie.	Reduce la exposición; la filtración activa elimina radiación.	Réduit l’exposition ; la filtration active élimine les radiations.	Снижает облучение; активная фильтрация устраняет радиацию.	降低輻射暴露；供電過濾清除輻射。	降低輻射暴露；供電過濾清除輻射。
Training increases settlement attack power.	训练提升定居点攻击力。	Training erhöht die Angriffskraft.	El entrenamiento aumenta el ataque.	L’entraînement augmente l’attaque.	Тренировки повышают силу атаки.	訓練提升定居點攻擊力。	訓練提升定居點攻擊力。
Fortifications increase settlement defense.	防御工事提升定居点防御力。	Befestigungen erhöhen die Verteidigung.	Las fortificaciones aumentan la defensa.	Les fortifications renforcent la défense.	Укрепления повышают защиту.	防禦工事提升定居點防禦力。	防禦工事提升定居點防禦力。
EQUIPMENT & STORAGE	装备与储存	AUSRÜSTUNG & LAGER	EQUIPO Y ALMACÉN	ÉQUIPEMENT ET STOCKAGE	СНАРЯЖЕНИЕ И ХРАНЕНИЕ	裝備與儲存	裝備與儲存
WORKSHOP	工坊	WERKSTATT	TALLER	ATELIER	МАСТЕРСКАЯ	工坊	工場
GLOBAL WEAPON POWERS	全局武器能力	GLOBALE WAFFENKRÄFTE	PODERES DE ARMAS	POUVOIRS DES ARMES	ГЛОБАЛЬНЫЕ СИЛЫ ОРУЖИЯ	全域武器能力	全域武器能力
DEL / X CODEX	DEL / X 图鉴	ENTF / X KODEX	SUPR / X CÓDICE	SUPPR / X CODEX	DEL / X КОДЕКС	DEL / X 圖鑑	DEL / X 圖鑑
MAX LEVEL	最高等级	MAX. STUFE	NIVEL MÁXIMO	NIVEAU MAX	МАКС. УРОВЕНЬ	最高等級	最高等級
NEXT ${1}	下一级 ${1}	NÄCHSTE ${1}	SIGUIENTE ${1}	SUIVANT ${1}	СЛЕД. ${1}	下一級 ${1}	下一級 ${1}
Recruit loyalty unavailable; no charge	无法确认招募者忠诚度，未扣款	Loyalität nicht bestätigt; keine Abbuchung	Lealtad no confirmada; sin cargo	Loyauté non confirmée ; aucun débit	Лояльность не подтверждена; оплата не списана	無法確認招募者忠誠度，未扣款	無法確認招募者忠誠度，未扣款
Damage multiplier	伤害倍率	Schadensmultiplikator	Multiplicador de daño	Multiplicateur de dégâts	Множитель урона	傷害倍率	傷害倍率
Accuracy improvement	精准度提升	Genauigkeitsbonus	Mejora de precisión	Bonus de précision	Повышение точности	精準度提升	精準度提升
Fire rate	射速	Feuerrate	Cadencia	Cadence de tir	Скорострельность	射速	射速
Ballistic range	弹道射程	Ballistische Reichweite	Alcance balístico	Portée balistique	Дальность стрельбы	彈道射程	彈道射程
Power-ray reach	能力射程	Kraftreichweite	Alcance del poder	Portée du pouvoir	Дальность способности	能力射程	能力射程
Equipment XP bonus	装备经验加成	Ausrüstungs-EP-Bonus	Bono EXP del equipo	Bonus XP équipement	Бонус опыта снаряжения	裝備經驗加成	裝備經驗加成
On-hand ammunition	当前弹药	Aktuelle Munition	Munición actual	Munitions actuelles	Текущие патроны	目前彈藥	現有彈藥
Maximum health bonus	最大生命加成	Bonus max. Gesundheit	Bono salud máxima	Bonus santé max.	Бонус макс. здоровья	最大生命加成	最大生命加成
Armor mitigation	护甲减伤	Rüstungsminderung	Mitigación de armadura	Réduction armure	Снижение урона бронёй	護甲減傷	護甲減傷
XP bonus	经验加成	EP-Bonus	Bono EXP	Bonus XP	Бонус опыта	經驗加成	經驗加成
Clothing talent stacks	服装天赋层数	Kleidungstalent-Stapel	Acumulaciones de talento	Cumul de talents tenue	Стаки талантов одежды	服裝天賦層數	服裝天賦層數
Base capacity	基础容量	Grundkapazität	Capacidad base	Capacité de base	Базовая вместимость	基礎容量	基本容量
Jump override velocity	跳跃速度	Sprunggeschwindigkeit	Velocidad de salto	Vitesse de saut	Скорость прыжка	跳躍速度	跳躍速度
Flight	飞行	Flug	Vuelo	Vol	Полёт	飛行	飛行
Punch multiplier	拳击倍率	Schlagmultiplikator	Multiplicador de golpe	Multiplicateur de coup	Множитель удара	拳擊倍率	拳擊倍率
Damage resistance	伤害抗性	Schadensresistenz	Resistencia al daño	Résistance aux dégâts	Сопротивление урону	傷害抗性	傷害抗性
STOCK • NATIVE LOCKED	原始 • 引擎锁定	STANDARD • GESPERRT	BASE • BLOQUEADO	BASE • VERROUILLÉ	БАЗА • ЗАБЛОКИРОВАНО	原始 • 引擎鎖定	原始 • 引擎鎖定
ENABLE AMMO POWER	启用弹药能力	MUNITIONSKRAFT AKTIVIEREN	ACTIVAR PODER DE MUNICIÓN	ACTIVER POUVOIR DES MUNITIONS	ВКЛЮЧИТЬ СИЛУ БОЕПРИПАСОВ	啟用彈藥能力	啟用彈藥能力
NATIVE COUNT UNAVAILABLE	引擎数据不可用	SPIELWERT NICHT VERFÜGBAR	DATO NO DISPONIBLE	DONNÉE INDISPONIBLE	ДАННЫЕ НЕДОСТУПНЫ	引擎資料無法取得	引擎資料未能取得
{1} rounds (live)	{1} 发（实时）	{1} Schuss (live)	{1} cartuchos (actual)	{1} cartouches (actuel)	{1} патр. (текущ.)	{1} 發（即時）	{1} 發（即時）
LOCKER • Stock-relative modifiers	储物柜 • 相对原始数值	SPIND • Relative Modifikatoren	ARMARIO • Modificadores relativos	CASIER • Modificateurs relatifs	ШКАФ • Относительные бонусы	置物櫃 • 相對原始數值	儲物櫃 • 相對原始數值
CARRIED • Stock-relative modifiers	携带 • 相对原始数值	GETRAGEN • Relative Modifikatoren	EQUIPADO • Modificadores relativos	PORTÉ • Modificateurs relatifs	ПРИ СЕБЕ • Относительные бонусы	攜帶 • 相對原始數值	攜帶 • 相對原始數值
Projection: +1 weapon level • RMB/Y change gun	预览：武器等级 +1 • RMB/Y 更换武器	Vorschau: +1 Waffenstufe • RMB/Y wechseln	Previsión: +1 nivel de arma • RMB/Y cambiar arma	Aperçu : +1 niveau d’arme • RMB/Y changer	Прогноз: +1 ур. оружия • RMB/Y сменить	預覽：武器等級 +1 • RMB/Y 更換武器	預覽：武器等級 +1 • RMB/Y 更換武器
Projection: +1 {1} • RMB/Y change gun	预览：{1} +1 • RMB/Y 更换武器	Vorschau: +1 {1} • RMB/Y wechseln	Previsión: +1 {1} • RMB/Y cambiar arma	Aperçu : +1 {1} • RMB/Y changer	Прогноз: +1 {1} • RMB/Y сменить	預覽：{1} +1 • RMB/Y 更換武器	預覽：{1} +1 • RMB/Y 更換武器
Projection: +1 capacity rank	预览：容量等级 +1	Vorschau: +1 Kapazitätsrang	Previsión: +1 rango de capacidad	Aperçu : +1 rang de capacité	Прогноз: +1 ранг вместимости	預覽：容量等級 +1	預覽：容量等級 +1
Projection: +1 garment rank	预览：服装等级 +1	Vorschau: +1 Kleidungsrang	Previsión: +1 rango de ropa	Aperçu : +1 rang de tenue	Прогноз: +1 ранг одежды	預覽：服裝等級 +1	預覽：服裝等級 +1
Unconditional effects • situational talents in Codex	固定效果 • 条件天赋见图鉴	Ständige Effekte • situative Talente im Kodex	Efectos permanentes • talentos situacionales en códice	Effets permanents • talents conditionnels dans le codex	Постоянные эффекты • ситуационные таланты в кодексе	固定效果 • 條件天賦見圖鑑	固定效果 • 條件天賦見圖鑑
Effects only while worn	仅穿戴时生效	Nur beim Tragen aktiv	Solo al llevar puesto	Actif uniquement si porté	Действует только при ношении	僅穿戴時生效	只在穿戴時生效
CAPACITY UPGRADE	容量升级	KAPAZITÄTSVERBESSERUNG	MEJORA DE CAPACIDAD	AMÉLIORATION CAPACITÉ	УЛУЧШЕНИЕ ВМЕСТИМОСТИ	容量升級	容量升級
ACTIVE WHEN WORN	穿戴时激活	AKTIV BEIM TRAGEN	ACTIVO AL EQUIPAR	ACTIF SI PORTÉ	АКТИВНО ПРИ НОШЕНИИ	穿戴時啟用	穿戴時啟用
OPTIONAL UNLOCK	可选解锁	OPTIONALE FREISCHALTUNG	DESBLOQUEO OPCIONAL	DÉBLOCAGE FACULTATIF	ДОП. РАЗБЛОКИРОВКА	選擇性解鎖	可選解鎖
STAT SHEET	属性表	WERTEÜBERSICHT	FICHA DE ESTADÍSTICAS	FICHE DE STATS	ХАРАКТЕРИСТИКИ	屬性表	屬性表
CURRENT  /  NEXT +	当前 / 下一级 +	AKTUELL / NÄCHSTE +	ACTUAL / SIGUIENTE +	ACTUEL / SUIVANT +	ТЕКУЩ. / СЛЕД. +	目前 / 下一級 +	現時 / 下一級 +
Choose an owned item	选择已拥有物品	Besitzgegenstand auswählen	Elige un objeto que poseas	Choisir un objet possédé	Выберите свой предмет	選擇已擁有物品	選擇已擁有物品
LV {1}  |  {2}	等级 {1} | {2}	ST {1} | {2}	NV {1} | {2}	NIV {1} | {2}	УР {1} | {2}	等級 {1} | {2}	等級 {1} | {2}
UP/DOWN BROWSE | ENTER/A SELECT | RMB/Y RETURN	上下浏览 | ENTER/A 选择 | RMB/Y 返回	AUF/AB SUCHE | ENTER/A WAHL | RMB/Y ZURÜCK	ARRIBA/ABAJO LISTA | ENTER/A ELEGIR | RMB/Y VOLVER	HAUT/BAS LISTE | ENTER/A CHOISIR | RMB/Y RETOUR	ВВЕРХ/ВНИЗ СПИСОК | ENTER/A ВЫБОР | RMB/Y НАЗАД	上下瀏覽 | ENTER/A 選擇 | RMB/Y 返回	上下瀏覽 | ENTER/A 選擇 | RMB/Y 返回
LEFT / RIGHT ±1  |  PGUP / PGDN ±50  |  RMB / Y GARMENT	左右 ±1 | PGUP/PGDN ±50 | RMB/Y 服装	LINKS/RECHTS ±1 | PGUP/PGDN ±50 | RMB/Y KLEIDUNG	IZQ/DER ±1 | PGUP/PGDN ±50 | RMB/Y ROPA	GAUCHE/DROITE ±1 | PGUP/PGDN ±50 | RMB/Y TENUE	ВЛЕВО/ВПРАВО ±1 | PGUP/PGDN ±50 | RMB/Y ОДЕЖДА	左右 ±1 | PGUP/PGDN ±50 | RMB/Y 服裝	左右 ±1 | PGUP/PGDN ±50 | RMB/Y 服裝
UP/DOWN SLOT | LEFT/RIGHT RANK | RMB/Y GARMENT | ENTER/A FLIGHT/PACK	上下栏位 | 左右等级 | RMB/Y 服装 | ENTER/A 飞行/背包	AUF/AB PLATZ | LINKS/RECHTS RANG | RMB/Y KLEIDUNG | ENTER/A FLUG/RUCKSACK	ARRIBA/ABAJO RANURA | IZQ/DER RANGO | RMB/Y ROPA | ENTER/A VUELO/MOCHILA	HAUT/BAS EMPLACEMENT | G/D RANG | RMB/Y TENUE | ENTER/A VOL/SAC	ВВЕРХ/ВНИЗ СЛОТ | ВЛЕВО/ВПРАВО РАНГ | RMB/Y ОДЕЖДА | ENTER/A ПОЛЁТ/РЮКЗАК	上下欄位 | 左右等級 | RMB/Y 服裝 | ENTER/A 飛行/背包	上下欄位 | 左右等級 | RMB/Y 服裝 | ENTER/A 飛行/背囊
UP/DOWN BROWSE | ENTER/A SELECT | RMB/Y RETURN  |  Q / E OR LT / RT PERKS	上下浏览 | ENTER/A 选择 | RMB/Y 返回 | Q/E 或 LT/RT 能力	AUF/AB LISTE | ENTER/A WAHL | RMB/Y ZURÜCK | Q/E ODER LT/RT KRÄFTE	ARRIBA/ABAJO LISTA | ENTER/A ELEGIR | RMB/Y VOLVER | Q/E O LT/RT PODERES	HAUT/BAS LISTE | ENTER/A CHOISIR | RMB/Y RETOUR | Q/E OU LT/RT POUVOIRS	ВВЕРХ/ВНИЗ СПИСОК | ENTER/A ВЫБОР | RMB/Y НАЗАД | Q/E ИЛИ LT/RT СИЛЫ	上下瀏覽 | ENTER/A 選擇 | RMB/Y 返回 | Q/E 或 LT/RT 能力	上下瀏覽 | ENTER/A 選擇 | RMB/Y 返回 | Q/E 或 LT/RT 能力
UP / DOWN STAT  |  LEFT / RIGHT RANK  |  PGUP / PGDN ±50 LEVEL  |  DEL / X CODEX	上下属性 | 左右等级 | PGUP/PGDN ±50 | DEL/X 图鉴	AUF/AB WERT | LINKS/RECHTS RANG | PGUP/PGDN ±50 | ENTF/X KODEX	ARRIBA/ABAJO ESTAD. | IZQ/DER RANGO | PGUP/PGDN ±50 | SUPR/X CÓDICE	HAUT/BAS STAT | G/D RANG | PGUP/PGDN ±50 | SUPPR/X CODEX	ВВЕРХ/ВНИЗ СТАТ | ВЛЕВО/ВПРАВО РАНГ | PGUP/PGDN ±50 | DEL/X КОДЕКС	上下屬性 | 左右等級 | PGUP/PGDN ±50 | DEL/X 圖鑑	上下屬性 | 左右等級 | PGUP/PGDN ±50 | DEL/X 圖鑑
UP / DOWN SELECT  |  LEFT / RIGHT RANK  |  ENTER / A TOGGLE  |  Q / E OR LT / RT WORKSHOP	上下选择 | 左右等级 | ENTER/A 切换 | Q/E 或 LT/RT 工坊	AUF/AB WAHL | LINKS/RECHTS RANG | ENTER/A UMSCHALTEN | Q/E ODER LT/RT WERKSTATT	ARRIBA/ABAJO ELEGIR | IZQ/DER RANGO | ENTER/A CAMBIAR | Q/E O LT/RT TALLER	HAUT/BAS CHOIX | G/D RANG | ENTER/A BASCULER | Q/E OU LT/RT ATELIER	ВВЕРХ/ВНИЗ ВЫБОР | ВЛЕВО/ВПРАВО РАНГ | ENTER/A ВКЛ | Q/E ИЛИ LT/RT МАСТЕРСКАЯ	上下選擇 | 左右等級 | ENTER/A 切換 | Q/E 或 LT/RT 工坊	上下選擇 | 左右等級 | ENTER/A 切換 | Q/E 或 LT/RT 工場
ARMAMENT	武器装备	BEWAFFNUNG	ARMAMENTO	ARMEMENT	ВООРУЖЕНИЕ	武器裝備	武器裝備
BUY WEAPON	购买武器	WAFFE KAUFEN	COMPRAR ARMA	ACHETER ARME	КУПИТЬ ОРУЖИЕ	購買武器	購買武器
ON EXPEDITION	远征中	AUF EXPEDITION	EN EXPEDICIÓN	EN EXPÉDITION	В ЭКСПЕДИЦИИ	遠征中	遠征中
EQUIPPED	已装备	AUSGERÜSTET	EQUIPADO	ÉQUIPÉ	ВООРУЖЁН	已裝備	已裝備
USE AMMO CACHE	使用弹药包	MUNITIONSVORRAT	USAR ALIJO DE MUNICIÓN	UTILISER MUNITIONS	ИСП. БОЕПРИПАСЫ	使用彈藥包	使用彈藥包
CHANGE ROLE	更改职责	ROLLE ÄNDERN	CAMBIAR FUNCIÓN	CHANGER DE RÔLE	СМЕНИТЬ РОЛЬ	變更職責	更改職責
TRAIN SETTLER	训练居民	SIEDLER TRAINIEREN	ENTRENAR COLONO	ENTRAÎNER COLON	ОБУЧИТЬ ПОСЕЛЕНЦА	訓練居民	訓練居民
Confirm weapon purchase	确认购买武器	Waffenkauf bestätigen	Confirmar compra de arma	Confirmer l’achat d’arme	Подтвердите покупку оружия	確認購買武器	確認購買武器
Settler weapon kit	居民武器套装	Siedler-Waffensatz	Equipo de armas del colono	Kit d’armement du colon	Комплект оружия поселенца	居民武器套裝	居民武器套裝
CONFIRM PURCHASE	确认购买	KAUF BESTÄTIGEN	CONFIRMAR COMPRA	CONFIRMER ACHAT	ПОДТВЕРДИТЬ ПОКУПКУ	確認購買	確認購買
Press confirm again to purchase.	再次确认即可购买。	Zum Kauf erneut bestätigen.	Confirma de nuevo para comprar.	Confirmer à nouveau pour acheter.	Подтвердите ещё раз для покупки.	再次確認即可購買。	再次確認即可購買。
Buy a weapon kit with {1}.	使用{1}购买武器套装。	Waffensatz mit {1} kaufen.	Compra un equipo de armas con {1}.	Acheter un kit d’armement avec {1}.	Купить комплект оружия через {1}.	使用{1}購買武器套裝。	使用{1}購買武器套裝。
Use one mixed ammo cache.	使用一个混合弹药包。	Einen Munitionsvorrat verwenden.	Usar un alijo de munición mixta.	Utiliser une réserve de munitions mixtes.	Использовать один набор патронов.	使用一個混合彈藥包。	使用一個混合彈藥包。
No mixed ammo caches in backpack.	背包中没有混合弹药包。	Kein Munitionsvorrat im Rucksack.	No hay alijos de munición en la mochila.	Aucune réserve de munitions dans le sac.	В рюкзаке нет наборов патронов.	背包內沒有混合彈藥包。	背囊內沒有混合彈藥包。
Confirm to cycle the settler role.	确认以切换居民职责。	Bestätigen, um die Rolle zu wechseln.	Confirma para cambiar la función del colono.	Confirmer pour changer le rôle du colon.	Подтвердите для смены роли поселенца.	確認以切換居民職責。	確認以切換居民職責。
Training raises the settler level.	训练提高居民等级。	Training erhöht die Siedlerstufe.	El entrenamiento aumenta el nivel del colono.	L’entraînement augmente le niveau du colon.	Обучение повышает уровень поселенца.	訓練提高居民等級。	訓練提升居民等級。
Armed settlers increase attack and defense.	武装居民提升攻击力和防御力。	Bewaffnete Siedler erhöhen Angriff und Verteidigung.	Los colonos armados aumentan ataque y defensa.	Les colons armés augmentent attaque et défense.	Вооружённые поселенцы усиливают атаку и защиту.	武裝居民提升攻擊力和防禦力。	武裝居民提升攻擊力和防禦力。
ARMAMENT UNAVAILABLE ON EXPEDITION	远征期间无法装备武器	KEINE BEWAFFNUNG AUF EXPEDITION	ARMAMENTO NO DISPONIBLE EN EXPEDICIÓN	ARMEMENT INDISPONIBLE EN EXPÉDITION	ВООРУЖЕНИЕ НЕДОСТУПНО В ЭКСПЕДИЦИИ	遠征期間無法裝備武器	遠征期間無法裝備武器
Return to settlement before arming.	返回定居点后才能装备武器。	Vor dem Bewaffnen zur Siedlung zurückkehren.	Regresa al asentamiento antes de armarte.	Revenir au camp avant d’équiper les armes.	Вернитесь в поселение для вооружения.	返回定居點後才能裝備武器。	返回定居點後才可裝備武器。
RENAME	重命名	UMBENENNEN	RENOMBRAR	RENOMMER	ПЕРЕИМЕНОВАТЬ	重新命名	重新命名
DISPATCH	派遣	ENTSENDEN	ENVIAR	ENVOYER	ОТПРАВИТЬ	派遣	派遣
UP/DOWN SETTLER  |  LEFT/RIGHT ACTION  |  CONFIRM SELECT	上下选择居民 | 左右选择操作 | 确认执行	AUF/AB SIEDLER | LINKS/RECHTS AKTION | BESTÄTIGEN	ARRIBA/ABAJO COLONO | IZQ/DER ACCIÓN | CONFIRMAR	HAUT/BAS COLON | GAUCHE/DROITE ACTION | CONFIRMER	ВВЕРХ/ВНИЗ ПОСЕЛЕНЕЦ | ВЛЕВО/ВПРАВО ДЕЙСТВИЕ | ПОДТВЕРДИТЬ	上下選擇居民 | 左右選擇操作 | 確認執行	上下選擇居民 | 左右選擇操作 | 確認執行
FARM	农场	FARM	GRANJA	FERME	ФЕРМА	農場	農場
CROP FIELDS	种植区	ACKERFLÄCHEN	CAMPOS DE CULTIVO	CHAMPS CULTIVÉS	ПОЛЯ	耕作區	種植區
LIVESTOCK PENS	养殖区	TIERGEHEGE	CORRALES	ENCLOS D’ÉLEVAGE	ЗАГОНЫ	畜牧區	畜養區
Corn	玉米	Mais	Maíz	Maïs	Кукуруза	玉米	粟米
Wheat	小麦	Weizen	Trigo	Blé	Пшеница	小麥	小麥
Potatoes	土豆	Kartoffeln	Patatas	Pommes de terre	Картофель	馬鈴薯	薯仔
Tomatoes	西红柿	Tomaten	Tomates	Tomates	Помидоры	番茄	番茄
Carrots	胡萝卜	Karotten	Zanahorias	Carottes	Морковь	胡蘿蔔	甘筍
Cotton	棉花	Baumwolle	Algodón	Coton	Хлопок	棉花	棉花
Chickens	鸡	Hühner	Gallinas	Poules	Куры	雞隻	雞隻
Cattle	牛	Rinder	Ganado bovino	Bovins	Коровы	牛隻	牛隻
Goats	山羊	Ziegen	Cabras	Chèvres	Козы	山羊	山羊
Pigs	猪	Schweine	Cerdos	Porcs	Свиньи	豬隻	豬隻
Sheep	绵羊	Schafe	Ovejas	Moutons	Овцы	綿羊	綿羊
Rabbits	兔子	Kaninchen	Conejos	Lapins	Кролики	兔子	兔仔
EMPTY PLOT	空地	LEERE PARZELLE	PARCELA VACÍA	PARCELLE VIDE	ПУСТОЙ УЧАСТОК	空地	空置地塊
READY TO COLLECT	可收获	ERNTEBEREIT	LISTO PARA RECOGER	PRÊT À RÉCOLTER	ГОТОВО К СБОРУ	可採收	可以收成
NEEDS SUPPLIES	缺少物资	VORRÄTE FEHLEN	FALTAN SUMINISTROS	MANQUE DE RESSOURCES	НУЖНЫ РЕСУРСЫ	缺少物資	物資不足
WORKER AWAY	工人外出	ARBEITER UNTERWEGS	TRABAJADOR AUSENTE	OUVRIER ABSENT	РАБОТНИК ОТСУТСТВУЕТ	工作人員外出	工人外出
AUTOMATED	自动化	AUTOMATISIERT	AUTOMATIZADO	AUTOMATISÉ	АВТОМАТИЗИРОВАНО	自動化	自動運作
CARE QUEUED	养护已安排	PFLEGE VORGEMERKT	CUIDADO PROGRAMADO	ENTRETIEN PLANIFIÉ	УХОД ЗАПЛАНИРОВАН	已排定照料	已安排照料
NEEDS CARE	需要养护	PFLEGE NÖTIG	NECESITA CUIDADO	ENTRETIEN REQUIS	НУЖЕН УХОД	需要照料	需要照料
MANUAL CARE	手动养护	MANUELLE PFLEGE	CUIDADO MANUAL	ENTRETIEN MANUEL	РУЧНОЙ УХОД	手動照料	手動照料
RESOURCE CATALOG	资源目录	RESSOURCENKATALOG	CATÁLOGO DE RECURSOS	CATALOGUE DES RESSOURCES	КАТАЛОГ РЕСУРСОВ	資源目錄	資源目錄
CROP PLOT {1}-{2}	种植地 {1}-{2}	ACKER {1}-{2}	PARCELA {1}-{2}	PARCELLE {1}-{2}	ПОЛЕ {1}-{2}	耕地 {1}-{2}	種植地 {1}-{2}
ANIMAL PEN {1}-{2}	畜栏 {1}-{2}	GEHEGE {1}-{2}	CORRAL {1}-{2}	ENCLOS {1}-{2}	ЗАГОН {1}-{2}	畜欄 {1}-{2}	畜欄 {1}-{2}
Bandage	绷带	Verband	Venda	Bandage	Бинт	繃帶	繃帶
FOOD	食物	NAHRUNG	COMIDA	NOURRITURE	ЕДА	食物	食物
{1} / FOOD	{1} / 食物	{1} / Nahrung	{1} / comida	{1} / nourriture	{1} / еда	{1} / 食物	{1} / 食物
{1} / Bandage	{1} / 绷带	{1} / Verband	{1} / venda	{1} / bandage	{1} / бинт	{1} / 繃帶	{1} / 繃帶
SELECT RESOURCE	选择资源	RESSOURCE WÄHLEN	ELEGIR RECURSO	CHOISIR UNE RESSOURCE	ВЫБРАТЬ РЕСУРС	選擇資源	選擇資源
COST	费用	KOSTEN	COSTE	COÛT	СТОИМОСТЬ	費用	費用
PAYMENT ACCOUNT	付款账户	ZAHLUNGSKONTO	CUENTA DE PAGO	COMPTE DE PAIEMENT	СЧЁТ ОПЛАТЫ	付款帳戶	付款戶口
CONFIRM PURCHASE AGAIN	再次确认购买	KAUF ERNEUT BESTÄTIGEN	CONFIRMAR COMPRA DE NUEVO	CONFIRMER L’ACHAT	ПОДТВЕРДИТЬ ПОКУПКУ	再次確認購買	再次確認購買
Choose resource, then confirm	选择资源后确认	Ressource wählen und bestätigen	Elige el recurso y confirma	Choisir puis confirmer	Выберите ресурс и подтвердите	選擇資源後確認	選擇資源後確認
PROGRESS / LEVEL	进度 / 等级	FORTSCHRITT / STUFE	PROGRESO / NIVEL	PROGRESSION / NIVEAU	ПРОГРЕСС / УРОВЕНЬ	進度 / 等級	進度 / 等級
HARVEST YIELD	收获产量	ERNTEERTRAG	RENDIMIENTO	RENDEMENT	УРОЖАЙ	收成產量	收成產量
WATER / FEED	水 / 饲料	WASSER / FUTTER	AGUA / PIENSO	EAU / FOURRAGE	ВОДА / КОРМ	水 / 飼料	水 / 飼料
WORKER	工人	ARBEITER	TRABAJADOR	OUVRIER	РАБОТНИК	工作人員	工人
Choose settler; confirm assignment	选择居民并确认分配	Siedler wählen; Zuweisung bestätigen	Elige colono y confirma asignación	Choisir le colon et confirmer	Выберите поселенца и подтвердите назначение	選擇居民並確認指派	選擇居民並確認分配
TEND / COLLECT	养护 / 收获	PFLEGEN / ERNTEN	CUIDAR / RECOGER	ENTRETENIR / RÉCOLTER	УХОД / СБОР	照料 / 採收	照料 / 收成
TEND	养护	PFLEGEN	CUIDAR	ENTRETENIR	УХОД	照料	照料
COLLECT	收获	ERNTEN	RECOGER	RÉCOLTER	СОБРАТЬ	採收	收成
ASSIGN WORKER	分配工人	ARBEITER ZUWEISEN	ASIGNAR TRABAJADOR	AFFECTER UN OUVRIER	НАЗНАЧИТЬ РАБОТНИКА	指派工作人員	分配工人
UPGRADE	升级	VERBESSERN	MEJORAR	AMÉLIORER	УЛУЧШИТЬ	升級	升級
REMOVE PLOT	清除地块	PARZELLE ENTFERNEN	QUITAR PARCELA	RETIRER PARCELLE	УДАЛИТЬ УЧАСТОК	移除地塊	移除地塊
BREED HERD	扩大畜群	HERDE ZÜCHTEN	CRIAR GANADO	AGRANDIR LE TROUPEAU	РАЗВОДИТЬ СТАДО	繁殖擴群	繁殖畜群
IRRIGATION UPGRADE	升级灌溉	BEWÄSSERUNG AUSBAUEN	MEJORAR RIEGO	AMÉLIORER L’IRRIGATION	УЛУЧШИТЬ ПОЛИВ	升級灌溉	升級灌溉
CONFIRM AGAIN	再次确认	ERNEUT BESTÄTIGEN	CONFIRMAR DE NUEVO	CONFIRMER À NOUVEAU	ПОДТВЕРДИТЬ СНОВА	再次確認	再次確認
Breed: {1} food / 2 water	繁殖：{1} 食物 / 2 水	Zucht: {1} Nahrung / 2 Wasser	Cría: {1} comida / 2 agua	Élevage : {1} nourriture / 2 eau	Разведение: {1} еды / 2 воды	繁殖：{1} 食物 / 2 水	繁殖：{1} 食物 / 2 水
Select plot to manage production	选择地块以管理生产	Parzelle zur Verwaltung wählen	Elige parcela para gestionar producción	Choisir une parcelle à gérer	Выберите участок для управления	選擇地塊以管理生產	選擇地塊管理生產
Select empty plot to plant or purchase livestock	选择空地种植或购买牲畜	Leere Parzelle zum Anbau oder Tierkauf wählen	Elige parcela vacía para cultivar o comprar ganado	Choisir une parcelle vide pour planter ou acheter du bétail	Выберите пустой участок для посадки или покупки скота	選擇空地種植或購買家畜	選擇空地種植或購買牲畜
ARROWS / D-PAD SELECT PLOT	方向键 / 十字键选地	PFEILE / STEUERKREUZ PARZELLE	FLECHAS / CRUCETA PARCELA	FLÈCHES / CROIX PARCELLE	СТРЕЛКИ / КРЕСТОВИНА УЧАСТОК	方向鍵 / 十字鍵選地	方向鍵 / 十字鍵選地
ARROWS / D-PAD SELECT RESOURCE	方向键 / 十字键选资源	PFEILE / STEUERKREUZ RESSOURCE	FLECHAS / CRUCETA RECURSO	FLÈCHES / CROIX RESSOURCE	СТРЕЛКИ / КРЕСТОВИНА РЕСУРС	方向鍵 / 十字鍵選資源	方向鍵 / 十字鍵選資源
ARROWS / D-PAD SELECT SETTLER	方向键 / 十字键选居民	PFEILE / STEUERKREUZ SIEDLER	FLECHAS / CRUCETA COLONO	FLÈCHES / CROIX COLON	СТРЕЛКИ / КРЕСТОВИНА ПОСЕЛЕНЕЦ	方向鍵 / 十字鍵選居民	方向鍵 / 十字鍵選居民
ARROWS / D-PAD SELECT ACTION	方向键 / 十字键选操作	PFEILE / STEUERKREUZ AKTION	FLECHAS / CRUCETA ACCIÓN	FLÈCHES / CROIX ACTION	СТРЕЛКИ / КРЕСТОВИНА ДЕЙСТВИЕ	方向鍵 / 十字鍵選動作	方向鍵 / 十字鍵選操作
CONFIRM	确认	BESTÄTIGEN	CONFIRMAR	CONFIRMER	ПОДТВЕРДИТЬ	確認	確認
BACK	返回	ZURÜCK	ATRÁS	RETOUR	НАЗАД	返回	返回
Confirm farm purchase	确认农场购买	Farmkauf bestätigen	Confirma compra agrícola	Confirmer achat agricole	Подтвердите покупку для фермы	確認農場購買	確認農場購買
Farm plot	农场地块	Farmparzelle	Parcela agrícola	Parcelle agricole	Участок фермы	農場地塊	農場地塊
Farm assignment saved	农场分配已保存	Farmzuweisung gespeichert	Asignación agrícola guardada	Affectation agricole enregistrée	Назначение сохранено	農場指派已儲存	農場分配已儲存
Worker unavailable or at assignment limit	工人不可用或已达分配上限	Arbeiter abwesend oder ausgelastet	Trabajador no disponible o al límite	Ouvrier indisponible ou saturé	Работник недоступен или занят	工作人員不可用或已達指派上限	工人未能工作或已達分配上限
Farm harvest stored	收获已入库	Ernte eingelagert	Cosecha almacenada	Récolte stockée	Урожай сохранён	收成已入庫	收成已入庫
Farm storage full	农场仓库已满	Farmlager voll	Almacén agrícola lleno	Stockage agricole plein	Хранилище фермы заполнено	農場倉庫已滿	農場倉庫已滿
Care queued for next cycle	已安排下一轮养护	Pflege für nächsten Zyklus geplant	Cuidado para próximo ciclo	Entretien prévu au prochain cycle	Уход назначен на следующий цикл	已排定下一輪照料	已安排下輪照料
Care already queued	养护已安排	Pflege bereits geplant	Cuidado ya programado	Entretien déjà prévu	Уход уже запланирован	已排定照料	已安排照料
Farm maximum level	农场已达最高等级	Farm auf Höchststufe	Granja al nivel máximo	Ferme au niveau maximum	Максимальный уровень фермы	農場已達最高等級	農場已達最高等級
Farm irrigation	农场灌溉	Farmbewässerung	Riego agrícola	Irrigation agricole	Полив фермы	農場灌溉	農場灌溉
Breeding requires a ready herd	畜群成熟后才能繁殖	Zucht erfordert eine bereite Herde	La cría requiere ganado listo	L’élevage exige un troupeau prêt	Для разведения нужно зрелое стадо	成熟畜群才能繁殖	成熟畜群才可繁殖
Confirm herd breeding	确认畜群繁殖	Herdenzucht bestätigen	Confirma cría del ganado	Confirmer la reproduction	Подтвердите разведение стада	確認畜群繁殖	確認畜群繁殖
Herd expanded	畜群已扩大	Herde vergrößert	Ganado ampliado	Troupeau agrandi	Стадо увеличено	畜群已擴大	畜群已擴大
Needs settlement food and water	需要定居点食物和水	Nahrung und Wasser der Siedlung nötig	Hace falta comida y agua del asentamiento	Nourriture et eau de la colonie requises	Нужны еда и вода поселения	需要據點食物及水	需要聚居地食物及水
Confirm plot removal	确认清除地块	Parzellenentfernung bestätigen	Confirma retirada de parcela	Confirmer le retrait de parcelle	Подтвердите удаление участка	確認移除地塊	確認移除地塊
Farm plot cleared	地块已清除	Farmparzelle geräumt	Parcela despejada	Parcelle libérée	Участок очищен	農場地塊已清空	農場地塊已清空
Farm plots assigned: {1}	已分配农场地块：{1}	Zugewiesene Farmparzellen: {1}	Parcelas agrícolas asignadas: {1}	Parcelles affectées : {1}	Назначено участков: {1}	已指派農場地塊：{1}	已分配農場地塊：{1}
Uses settlement water	消耗定居点用水	Verbraucht Siedlungswasser	Usa agua del asentamiento	Utilise l’eau de la colonie	Расходует воду поселения	消耗據點用水	消耗聚居地用水
Uses settlement food and water	消耗定居点食物和水	Verbraucht Nahrung und Wasser	Usa comida y agua del asentamiento	Utilise nourriture et eau de la colonie	Расходует еду и воду поселения	消耗據點食物及水	消耗聚居地食物及水
30s care cycle in free roam	自由探索中每30秒照料一次	30 s Pflegezyklus im freien Spiel	Ciclo de cuidado de 30 s en juego libre	Cycle de soin de 30 s en jeu libre	Цикл ухода 30 с в свободной игре	自由探索中每30秒照料一次	自由遊玩時每30秒照料一次
WORKER AT LIMIT	工人分配已达上限	ARBEITER AUSGELASTET	TRABAJADOR AL LÍMITE	OUVRIER SATURÉ	РАБОТНИК ЗАНЯТ	工作人員已達指派上限	工人已達分配上限
ADD-ONS	附加组件	ADD-ONS	COMPLEMENTOS	EXTENSIONS	ДОПОЛНЕНИЯ	附加元件	附加組件
Enable local add-ons	启用本地附加组件	Lokale Add-ons aktivieren	Activar complementos locales	Activer les extensions locales	Включить локальные дополнения	啟用本機附加元件	啟用本地附加組件
Allow validated JSON recipes; no additional script slots.	允许已验证的配方，不增加脚本槽位。	Geprüfte Rezepte ohne zusätzliche Skriptplätze zulassen.	Permite recetas validadas sin ocupar más ranuras de scripts.	Autoriser les recettes validées sans script supplémentaire.	Разрешить проверенные рецепты без новых слотов скриптов.	允許已驗證配方，不增加指令碼欄位。	允許已驗證配方，不增加腳本位置。
Invalid add-on registry	附加组件注册表无效	Ungültiges Add-on-Register	Registro de complementos no válido	Registre d’extensions invalide	Недействительный реестр дополнений	附加元件登錄無效	附加組件登錄無效
Invalid entries are disabled.	无效条目已禁用。	Ungültige Einträge sind deaktiviert.	Entradas no válidas desactivadas.	Entrées invalides désactivées.	Недействительные записи отключены.	無效項目已停用。	無效項目已停用。
No local add-ons	没有本地附加组件	Keine lokalen Add-ons	Sin complementos locales	Aucune extension locale	Нет локальных дополнений	沒有本機附加元件	沒有本地附加組件
Prepare JSON manifests in the addons folder.	在 addons 文件夹中准备 JSON 清单。	JSON-Manifest im Ordner addons vorbereiten.	Prepara manifiestos JSON en la carpeta addons.	Préparer les manifestes JSON dans addons.	Подготовьте JSON-манифесты в папке addons.	在 addons 資料夾準備 JSON 資訊清單。	在 addons 資料夾準備 JSON 清單。
Discover participating mods	查找已接入的模组	Teilnehmende Mods finden	Buscar mods participantes	Découvrir les mods participants	Найти участвующие моды	尋找已接入的模組	尋找已接入的模組
Scan the VISE event bus; does not load or unload scripts.	扫描 VISE 事件总线，不加载或卸载脚本。	VISE-Ereignisbus abfragen; keine Skripte laden oder entladen.	Consulta eventos de VISE; no carga ni descarga scripts.	Consulter le bus VISE sans charger ni décharger de scripts.	Опрос шины VISE без загрузки или выгрузки скриптов.	掃描 VISE 事件匯流排，不載入或卸載指令碼。	掃描 VISE 事件匯流排，不載入或卸載腳本。
REFRESH	刷新	AKTUALISIEREN	ACTUALIZAR	ACTUALISER	ОБНОВИТЬ	重新整理	重新整理
UNAVAILABLE	不可用	NICHT VERFÜGBAR	NO DISPONIBLE	INDISPONIBLE	НЕДОСТУПНО	無法使用	未能使用
CRAFT	制作	HERSTELLEN	FABRICAR	FABRIQUER	СОЗДАТЬ	製作	製作
Cooperative control; state reported by the mod.	协作控制；状态由模组报告。	Kooperative Steuerung; Status vom Mod gemeldet.	Control cooperativo; el mod informa del estado.	Contrôle coopératif ; état signalé par le mod.	Совместное управление; состояние сообщено модом.	協作控制；狀態由模組回報。	協作控制；狀態由模組報告。
ID CONFLICT	标识冲突	ID-KONFLIKT	CONFLICTO DE ID	CONFLIT D’ID	КОНФЛИКТ ID	識別碼衝突	識別碼衝突
AWAITING ACK	等待确认	WARTE AUF BESTÄTIGUNG	ESPERANDO CONFIRMACIÓN	EN ATTENTE DE CONFIRMATION	ОЖИДАНИЕ ПОДТВЕРЖДЕНИЯ	等待確認	等待確認
ACKNOWLEDGED	已确认	BESTÄTIGT	CONFIRMADO	CONFIRMÉ	ПОДТВЕРЖДЕНО	已確認	已確認
CONTROL REFUSED	控制请求被拒绝	STEUERUNG ABGELEHNT	CONTROL RECHAZADO	CONTRÔLE REFUSÉ	УПРАВЛЕНИЕ ОТКЛОНЕНО	控制要求被拒絕	控制請求被拒絕
External VISE menu; settings remain owned by that mod.	外部 VISE 菜单；设置仍由该模组管理。	Externes VISE-Menü; Einstellungen gehören zum Mod.	Menú VISE externo; los ajustes pertenecen al mod.	Menu VISE externe ; paramètres gérés par le mod.	Внешнее меню VISE; настройки принадлежат моду.	外部 VISE 選單；設定仍由該模組管理。	外部 VISE 選單；設定仍由該模組管理。
OPEN MENU	打开菜单	MENÜ ÖFFNEN	ABRIR MENÚ	OUVRIR MENU	ОТКРЫТЬ МЕНЮ	開啟選單	開啟選單
No participating mods found	未找到已接入的模组	Keine teilnehmenden Mods gefunden	No se encontraron mods participantes	Aucun mod participant trouvé	Участвующие моды не найдены	未找到已接入的模組	未找到已接入的模組
Unregistered mods are not controlled by FieldKit.	FieldKit 不控制未注册的模组。	FieldKit steuert keine nicht registrierten Mods.	FieldKit no controla mods no registrados.	FieldKit ne contrôle pas les mods non enregistrés.	FieldKit не управляет незарегистрированными модами.	FieldKit 不控制未登錄的模組。	FieldKit 不控制未登錄的模組。
Add-on preference save refused	附加组件设置保存失败	Add-on-Einstellungen nicht gespeichert	No se guardaron las preferencias del complemento	Échec de l’enregistrement des préférences	Не удалось сохранить настройки дополнения	附加元件設定儲存失敗	附加組件設定儲存失敗
Mod event bus unavailable	模组事件总线不可用	Mod-Ereignisbus nicht verfügbar	Bus de eventos de mods no disponible	Bus d’événements des mods indisponible	Шина событий модов недоступна	模組事件匯流排無法使用	模組事件匯流排未能使用
Enable local add-ons first	请先启用本地附加组件	Zuerst lokale Add-ons aktivieren	Activa primero los complementos locales	Activez d’abord les extensions locales	Сначала включите локальные дополнения	請先啟用本機附加元件	請先啟用本地附加組件
Add-on crafting unavailable in this state	当前状态不能制作附加组件配方	Herstellung in diesem Zustand nicht verfügbar	No se puede fabricar en este estado	Fabrication indisponible dans cet état	Создание в этом состоянии недоступно	目前狀態不能製作配方	目前狀態未能製作配方
Confirm again to craft and close Settings	再次确认以制作并关闭设置	Erneut bestätigen: herstellen und Einstellungen schließen	Confirma de nuevo para fabricar y cerrar Ajustes	Confirmer à nouveau pour fabriquer et fermer les paramètres	Подтвердите снова для создания и закрытия настроек	再次確認以製作並關閉設定	再次確認以製作並關閉設定
Recipe ingredients or capacity unavailable	配方材料或容量不足	Zutaten oder Kapazität fehlen	Faltan ingredientes o capacidad	Ingrédients ou capacité insuffisants	Не хватает ингредиентов или места	配方材料或容量不足	配方材料或容量不足
Add-on recipe completed	附加组件配方已完成	Add-on-Rezept abgeschlossen	Receta del complemento completada	Recette de l’extension terminée	Рецепт дополнения завершён	附加元件配方已完成	附加組件配方已完成
Add-on recipe save refused	配方保存失败	Rezept konnte nicht gespeichert werden	No se pudo guardar la receta	Échec de l’enregistrement de la recette	Не удалось сохранить рецепт	配方儲存失敗	配方儲存失敗
Refresh to clear pending mod request	刷新以清除待处理模组请求	Aktualisieren, um offene Mod-Anfrage zu löschen	Actualiza para cancelar solicitud pendiente	Actualiser pour effacer la demande en attente	Обновите, чтобы сбросить ожидающий запрос	重新整理以清除待處理模組要求	重新整理以清除待處理模組請求
Confirm request to external mod	确认向外部模组发送请求	Anfrage an externen Mod bestätigen	Confirma solicitud al mod externo	Confirmer la demande au mod externe	Подтвердите запрос внешнему моду	確認向外部模組傳送要求	確認向外部模組傳送請求
UP / DOWN SELECT  |  CONFIRM ACTION  |  CONTEXT REFRESH	上下选择 | 确认操作 | 情境键刷新	AUF/AB AUSWAHL | BESTÄTIGEN | KONTEXT AKTUALISIEREN	ARRIBA/ABAJO ELEGIR | CONFIRMAR | CONTEXTO ACTUALIZAR	HAUT/BAS CHOISIR | CONFIRMER | CONTEXTE ACTUALISER	ВВЕРХ/ВНИЗ ВЫБОР | ПОДТВЕРДИТЬ | КОНТЕКСТ ОБНОВИТЬ	上下選擇 | 確認動作 | 情境鍵重新整理	上下選擇 | 確認操作 | 功能鍵重新整理
Supply Workshop	物资工坊	Versorgungswerkstatt	Taller de suministros	Atelier de fournitures	Мастерская припасов	物資工坊	物資工場
Combine existing supplies into emergency kits.	将现有物资组合成急救包。	Vorräte zu Notfallsets kombinieren.	Combina suministros para kits de emergencia.	Combinez les fournitures en kits de secours.	Объединяйте припасы в аптечки.	將現有物資組合成急救包。	將現有物資組合成急救包。
Assemble first aid kit	制作急救包	Erste-Hilfe-Set herstellen	Preparar botiquín	Assembler une trousse de secours	Собрать аптечку	製作急救包	製作急救包
Trail ration	便携口粮	Trekkingration	Ración de viaje	Ration de voyage	Походный паёк	隨身口糧	便攜口糧
Energy bar	能量棒	Energieriegel	Barrita energética	Barre énergétique	Энергетический батончик	能量棒	能量棒
Water bottle	瓶装水	Wasserflasche	Botella de agua	Bouteille d’eau	Бутылка воды	瓶裝水	樽裝水
First aid kit	急救包	Erste-Hilfe-Set	Botiquín	Trousse de secours	Аптечка	急救包	急救包
Spare batteries	备用电池	Ersatzbatterien	Pilas de repuesto	Piles de rechange	Запасные батареи	備用電池	後備電池
Tourniquet	止血带	Tourniquet	Torniquete	Garrot	Жгут	止血帶	止血帶
Mixed ammo cache	混合弹药包	Gemischter Munitionsvorrat	Alijo de munición mixta	Réserve de munitions mixtes	Смешанный запас патронов	混合彈藥包	混合彈藥包
FARM SUPPLIES	农场物资	FARMBEDARF	SUMINISTROS AGRÍCOLAS	FOURNITURES AGRICOLES	ПРИПАСЫ ФЕРМЫ	農場物資	農場物資
SEEDS	种子	SAATGUT	SEMILLAS	SEMENCES	СЕМЕНА	種子	種子
FERTILIZER	肥料	DÜNGER	FERTILIZANTE	ENGRAIS	УДОБРЕНИЯ	肥料	肥料
FARM WATER	农场用水	FARMWASSER	AGUA DE GRANJA	EAU DE FERME	ВОДА ФЕРМЫ	農場用水	農場用水
ANIMAL FEED	动物饲料	TIERFUTTER	PIENSO	ALIMENTS ANIMAUX	КОРМ	動物飼料	牲畜飼料
SUPPLY	物资	MATERIAL	SUMINISTRO	RESSOURCE	РЕСУРС	物資	物資
NEXT CYCLE	下个周期	NÄCHSTER ZYKLUS	PRÓXIMO CICLO	PROCHAIN CYCLE	СЛЕД. ЦИКЛ	下個週期	下個周期
STOCK LASTS	库存预计时长	VORRATSDAUER	DURACIÓN ESTIMADA	DURÉE DU STOCK	ХВАТИТ НА	庫存預估時長	存貨預計時長
BUY QUANTITY	购买数量	KAUFMENGE	CANTIDAD DE COMPRA	QUANTITÉ À ACHETER	КОЛИЧЕСТВО	購買數量	購買數量
AUTO RESTOCK THRESHOLDS	自动补货阈值	AUTO-NACHKAUFGRENZEN	UMBRALES DE REPOSICIÓN	SEUILS DE RÉAPPROVISIONNEMENT	ПОРОГИ ПОПОЛНЕНИЯ	自動補貨門檻	自動補貨門檻
0 = OFF	0 = 关闭	0 = AUS	0 = NO	0 = NON	0 = ВЫКЛ	0 = 關閉	0 = 關閉
AUTO RESTOCK	自动补货	AUTO-NACHKAUF	REPOSICIÓN AUTOMÁTICA	RÉAPPROVISIONNEMENT AUTO	АВТОПОПОЛНЕНИЕ	自動補貨	自動補貨
Up to 100 units per 30s cycle	每30秒周期最多100单位	Bis zu 100 Einheiten je 30 s	Hasta 100 unidades cada 30 s	Jusqu’à 100 unités par cycle de 30 s	До 100 ед. за цикл 30 с	每30秒週期最多100單位	每30秒周期最多100單位
Seeds and fertilizer accelerate crop growth.	种子和肥料加快作物生长。	Saatgut und Dünger beschleunigen das Wachstum.	Semillas y fertilizante aceleran el crecimiento.	Les semences et l’engrais accélèrent la croissance.	Семена и удобрения ускоряют рост.	種子與肥料加速作物生長。	種子及肥料加快作物生長。
Water and feed use settlement reserves after farm stock.	农场库存不足时使用定居点的水和食物。	Bei leeren Farmvorräten werden Siedlungsreserven genutzt.	El agua y el pienso usan las reservas del asentamiento si faltan.	L’eau et le fourrage utilisent les réserves du refuge en appoint.	При нехватке воды и корма используются запасы поселения.	農場庫存不足時使用據點的水與食物。	農場存貨不足時使用聚居地的水及食物。
UP / DOWN SELECT  |  LEFT / RIGHT CHANGE	上下选择 | 左右调整	AUF/AB WÄHLEN | LINKS/RECHTS ÄNDERN	ARRIBA/ABAJO ELEGIR | IZQ./DER. CAMBIAR	HAUT/BAS CHOISIR | GAUCHE/DROITE MODIFIER	ВВЕРХ/ВНИЗ ВЫБОР | ВЛЕВО/ВПРАВО ИЗМЕНЕНИЕ	上下選擇 | 左右調整	上下選擇 | 左右調校
CONFIRM: BUY / TOGGLE / ACCOUNT	确认：购买 / 开关 / 账户	BESTÄTIGEN: KAUF / SCHALTER / KONTO	CONFIRMAR: COMPRA / INTERRUPTOR / CUENTA	CONFIRMER : ACHAT / BASCULE / COMPTE	ПОДТВЕРДИТЬ: ПОКУПКА / РЕЖИМ / СЧЁТ	確認：購買 / 開關 / 帳戶	確認：購買 / 開關 / 戶口
BACK TO FARM	返回农场	ZURÜCK ZUR FARM	VOLVER A LA GRANJA	RETOUR À LA FERME	НАЗАД НА ФЕРМУ	返回農場	返回農場
Farm preferences saved	农场设置已保存	Farmeinstellungen gespeichert	Ajustes de granja guardados	Préférences de ferme enregistrées	Настройки фермы сохранены	農場設定已儲存	農場設定已儲存
Farm stock full	农场库存已满	Farmvorrat voll	Almacén de granja lleno	Stock de ferme plein	Склад фермы заполнен	農場庫存已滿	農場存貨已滿
GLOBAL ACCOUNT	全局账户	GLOBALES KONTO	CUENTA GLOBAL	COMPTE GLOBAL	ОБЩИЙ СЧЁТ	全域帳戶	全域戶口
FARM ACCOUNT	农场账户	FARMKONTO	CUENTA DE GRANJA	COMPTE DE FERME	СЧЁТ ФЕРМЫ	農場帳戶	農場戶口
LOW STOCK	库存不足	NIEDRIGER VORRAT	POCO STOCK	STOCK FAIBLE	МАЛО ЗАПАСОВ	庫存不足	存貨不足
TABS	页面	REGISTERKARTEN	PESTAÑAS	ONGLETS	ВКЛАДКИ	頁面	頁面
Hide this tab without disabling its gameplay.	仅隐藏页面，不关闭游戏功能。	Nur Registerkarte ausblenden, Spielfunktion bleibt aktiv.	Oculta la pestaña sin desactivar su función.	Masque l’onglet sans désactiver sa fonction.	Скрыть вкладку, не отключая игровую функцию.	僅隱藏頁面，不關閉遊戲功能。	只隱藏頁面，不關閉遊戲功能。
Hire settler	雇佣定居者	SIEDLER ANHEUERN	CONTRATAR COLONO	RECRUTER UN COLON	НАНЯТЬ ПОСЕЛЕНЦА	招募定居者	招募定居者
Housing full	住房已满	UNTERKUNFT VOLL	ALOJAMIENTO LLENO	LOGEMENT COMPLET	ЖИЛЬЁ ЗАПОЛНЕНО	住房已滿	住房已滿
Confirm settler hire	确认雇佣定居者	Rekrutierung bestätigen	Confirma la contratación	Confirmer le recrutement	Подтвердите найм поселенца	確認招募定居者	確認招募定居者
New settler starts at level 1.	新定居者从1级开始。	Neue Siedler beginnen auf Stufe 1.	El nuevo colono empieza en nivel 1.	Le nouveau colon commence au niveau 1.	Новый поселенец начинает с 1 уровня.	新定居者從1級開始。	新定居者由1級開始。
Upgrade housing to recruit.	升级住房以招募。	Wohnraum zum Rekrutieren ausbauen.	Mejora el alojamiento para reclutar.	Agrandissez le logement pour recruter.	Улучшите жильё для найма.	升級住房以招募。	升級住房以招募。
RECOVERING	恢复中	ERHOLT SICH	RECUPERÁNDOSE	EN RÉTABLISSEMENT	ВОССТАНОВЛЕНИЕ	恢復中	康復中
Settler recovering	定居者正在恢复	Siedler erholt sich	Colono recuperándose	Colon en rétablissement	Поселенец восстанавливается	定居者正在恢復	定居者正在康復
No available attack force	没有可用的攻击部队	Keine Angriffstruppe verfügbar	No hay fuerza de ataque disponible	Aucune force d’attaque disponible	Нет доступных сил атаки	沒有可用的攻擊部隊	沒有可用的攻擊部隊
Conquest failed	占领失败	Eroberung gescheitert	Conquista fallida	Conquête échouée	Захват не удался	佔領失敗	佔領失敗
CAPTURE CHANCE	占领概率	EROBERUNGSCHANCE	PROBABILIDAD DE CAPTURA	CHANCE DE CONQUÊTE	ШАНС ЗАХВАТА	佔領機率	佔領機率
REWARD FOOD / WATER	奖励 食物 / 水	BELOHNUNG NAHRUNG / WASSER	RECOMPENSA COMIDA / AGUA	RÉCOMPENSE NOURRITURE / EAU	НАГРАДА ЕДА / ВОДА	獎勵 食物 / 水	獎勵 食物 / 水
RISK: SUPPLIES AND INJURY	风险：物资损失及受伤	RISIKO: VORRÄTE UND VERLETZUNG	RIESGO: SUMINISTROS Y HERIDAS	RISQUE : VIVRES ET BLESSURES	РИСК: ЗАПАСЫ И РАНЕНИЯ	風險：物資損失及受傷	風險：物資損失及受傷
SUPPLY INCOME / 3 MIN	物资收入 / 3分钟	VORRÄTE / 3 MIN	SUMINISTROS / 3 MIN	VIVRES / 3 MIN	ПРИПАСЫ / 3 МИН	物資收入 / 3分鐘	物資收入 / 3分鐘
SUPPLY INCOME	物资收入	VORRÄTE	SUMINISTROS	VIVRES	ПРИПАСЫ	物資收入	物資收入
HOLDINGS	领地	GEBIETE	TERRITORIOS	TERRITOIRES	ВЛАДЕНИЯ	領地	領地
WINS / FAILURES	胜利 / 失败	SIEGE / NIEDERLAGEN	VICTORIAS / DERROTAS	VICTOIRES / ÉCHECS	ПОБЕДЫ / ПОРАЖЕНИЯ	勝利 / 失敗	勝利 / 失敗
TERRITORIES LOST	失去的领地	VERLORENE GEBIETE	TERRITORIOS PERDIDOS	TERRITOIRES PERDUS	ПОТЕРЯННЫЕ ТЕРРИТОРИИ	失去的領地	失去的領地
ALLIED TRADE BONUS	盟友贸易加成	ALLIANZ-HANDELSBONUS	BONO COMERCIAL ALIADO	BONUS COMMERCIAL ALLIÉ	СОЮЗНЫЙ ТОРГОВЫЙ БОНУС	盟友貿易加成	盟友貿易加成
HOSTILE RAID RISK	敌对袭击风险	FEINDLICHES ANGRIFFSRISIKO	RIESGO DE INCURSIÓN ENEMIGA	RISQUE DE RAID HOSTILE	РИСК ВРАЖЕСКОГО НАБЕГА	敵對襲擊風險	敵對襲擊風險
NEUTRAL RELATIONS	中立关系	NEUTRALE BEZIEHUNGEN	RELACIONES NEUTRALES	RELATIONS NEUTRES	НЕЙТРАЛЬНЫЕ ОТНОШЕНИЯ	中立關係	中立關係
LEFT / RIGHT: BATCH	左右：批量	LINKS/RECHTS: MENGE	IZQ./DER.: LOTE	GAUCHE/DROITE : LOT	ВЛЕВО/ВПРАВО: ПАРТИЯ	左右：批量	左右：批量
FLEET	车辆列表	FUHRPARK	FLOTA	PARC AUTO	АВТОПАРК	車輛列表	車輛清單
REGISTERED	已登记	REGISTRIERT	REGISTRADO	ENREGISTRÉ	ЗАРЕГИСТРИРОВАНО	已登記	已登記
CLONED KEYS	复制钥匙	SCHLÜSSELKOPIEN	LLAVES COPIADAS	CLÉS COPIÉES	КОПИИ КЛЮЧЕЙ	複製鑰匙	複製車匙
PAYMENT	付款	ZAHLUNG	PAGO	PAIEMENT	ОПЛАТА	付款	付款
YOUR VEHICLES	你的车辆	DEINE FAHRZEUGE	TUS VEHÍCULOS	VOS VÉHICULES	ВАШИ МАШИНЫ	你的車輛	你的車輛
{1} TRACKED	追踪 {1}	IN LISTE: {1}	{1} SEGUIDOS	{1} SUIVIS	В СПИСКЕ: {1}	追蹤 {1}	追蹤 {1}
OWNED / LAST KNOWN	已登记 / 上次位置	REGISTRIERT / LETZTER ORT	REGISTRADO / ÚLTIMA POS.	ENREGISTRÉ / DERNIÈRE POS.	УЧЁТ / ПОСЛЕДНЯЯ ПОЗ.	已登記 / 最後位置	已登記 / 最後位置
OWNED / LIVE	已登记 / 在线	REGISTRIERT / LIVE	REGISTRADO / ACTIVO	ENREGISTRÉ / ACTIF	УЧЁТ / АКТИВНО	已登記 / 即時	已登記 / 即時
NOT STREAMED	未加载	NICHT GELADEN	NO CARGADO	NON CHARGÉ	НЕ ЗАГРУЖЕНО	未載入	未載入
CURRENT DRIVER	正在驾驶	AM STEUER	CONDUCIENDO	AU VOLANT	ЗА РУЛЁМ	正在駕駛	正在駕駛
LAST VEHICLE	上一辆车	LETZTES FAHRZEUG	ÚLTIMO VEHÍCULO	DERNIER VÉHICULE	ПОСЛЕДНЯЯ МАШИНА	上一輛車	上一部車
DRIVEN	曾驾驶	GEFAHREN	CONDUCIDO	CONDUIT	ВОДИЛИ	曾駕駛	曾駕駛
PLATE UNAVAILABLE	车牌不可用	KEIN KENNZEICHEN	MATRÍCULA NO DISP.	PLAQUE INDISPONIBLE	НОМЕР НЕДОСТУПЕН	車牌無法取得	車牌未能取得
KEY CLONED	钥匙已复制	SCHLÜSSEL KOPIERT	LLAVE COPIADA	CLÉ COPIÉE	КЛЮЧ СКОПИРОВАН	鑰匙已複製	車匙已複製
ADV GPS	高级定位	ERW. GPS	GPS AVANZADO	GPS AVANCÉ	РАСШ. GPS	進階定位	進階定位
GPS	定位	GPS	GPS	GPS	GPS	定位	定位
UNREGISTERED	未登记	NICHT REGISTRIERT	SIN REGISTRO	NON ENREGISTRÉ	БЕЗ РЕГИСТРАЦИИ	未登記	未登記
No tracked vehicles	没有车辆	Keine Fahrzeuge	Sin vehículos	Aucun véhicule	Нет машин	沒有車輛	沒有車輛
Drive a vehicle, park it, then open Garage.	驾驶车辆，停车后打开车库。	Fahre und parke ein Fahrzeug, öffne dann die Garage.	Conduce, aparca y abre el garaje.	Conduisez, garez-vous et ouvrez le garage.	Проедьте, припаркуйтесь и откройте гараж.	駕駛車輛並停車後開啟車庫。	駕駛車輛並泊車後開啟車房。
CAR	汽车	AUTO	COCHE	VOITURE	АВТОМОБИЛЬ	汽車	汽車
BIKE	两轮车	ZWEIRAD	MOTO	DEUX-ROUES	МОТОЦИКЛ	兩輪車	兩輪車
BOAT	船	BOOT	BARCO	BATEAU	ЛОДКА	船	船
HELI	直升机	HELIKOPTER	HELICÓPTERO	HÉLICOPTÈRE	ВЕРТОЛЁТ	直升機	直升機
PLANE	飞机	FLUGZEUG	AVIÓN	AVION	САМОЛЁТ	飛機	飛機
TRAIN	火车	ZUG	TREN	TRAIN	ПОЕЗД	火車	火車
VEHICLE	车辆	FAHRZEUG	VEHÍCULO	VÉHICULE	ТРАНСПОРТ	車輛	車輛
Vehicle {1}	车辆 {1}	Fahrzeug {1}	Vehículo {1}	Véhicule {1}	Машина {1}	車輛 {1}	車輛 {1}
YEAR UNAVAILABLE	年份未知	BAUJAHR UNBEKANNT	AÑO DESCONOCIDO	ANNÉE INCONNUE	ГОД НЕИЗВЕСТЕН	年份未知	年份未知
{1} M AWAY	距离 {1} 米	{1} M ENTFERNT	A {1} M	À {1} M	{1} М	距離 {1} 公尺	距離 {1} 米
NOT STREAMED / SYNCING	未加载 / 同步中	NICHT GELADEN / SYNC	NO CARGADO / SINCRONIZANDO	NON CHARGÉ / SYNC	НЕ ЗАГРУЖЕНО / СИНХР.	未載入 / 同步中	未載入 / 同步中
PLATE {1}	车牌 {1}	KENNZEICHEN {1}	MATRÍCULA {1}	PLAQUE {1}	НОМЕР {1}	車牌 {1}	車牌 {1}
KIT {1}	套件 {1}	KIT {1}	KIT {1}	KIT {1}	КОМПЛЕКТ {1}	套件 {1}	套件 {1}
GROUPS {1}	组数 {1}	GRUPPEN {1}	GRUPOS {1}	GROUPES {1}	ГРУППЫ {1}	群組 {1}	組別 {1}
MODEL {1}	型号 {1}	MODELL {1}	MODELO {1}	MODÈLE {1}	МОДЕЛЬ {1}	型號 {1}	型號 {1}
VEHICLE CONDITION	车辆状况	FAHRZEUGZUSTAND	ESTADO DEL VEHÍCULO	ÉTAT DU VÉHICULE	СОСТОЯНИЕ МАШИНЫ	車輛狀況	車輛狀況
ENGINE	发动机	MOTOR	MOTOR	MOTEUR	ДВИГАТЕЛЬ	引擎	引擎
BODY	车身	KAROSSERIE	CARROCERÍA	CARROSSERIE	КУЗОВ	車身	車身
TANK	油箱	TANK	DEPÓSITO	RÉSERVOIR	БАК	油箱	油缸
EST. MAX SPEED	预计最高速度	GESCH. HÖCHSTTEMPO	VEL. MÁX. EST.	VIT. MAX. EST.	МАКС. СКОРОСТЬ	預估最高速度	預計最高速度
CURRENT SPEED	当前速度	AKTUELLES TEMPO	VEL. ACTUAL	VIT. ACTUELLE	ТЕКУЩАЯ СКОРОСТЬ	目前速度	目前速度
VEHICLE KEY	车辆钥匙	FAHRZEUGSCHLÜSSEL	LLAVE DEL VEHÍCULO	CLÉ DE VÉHICULE	КЛЮЧ МАШИНЫ	車輛鑰匙	車匙
NO CLONED KEY	未复制钥匙	KEINE SCHLÜSSELKOPIE	SIN LLAVE COPIADA	AUCUNE CLÉ COPIÉE	НЕТ КОПИИ КЛЮЧА	未複製鑰匙	未複製車匙
Unlock verified vehicle within 35 m	解锁35米内已验证车辆	Bestätigtes Fahrzeug in 35 m entriegeln	Abre el vehículo verificado a 35 m	Déverrouillez le véhicule vérifié à 35 m	Открыть проверенную машину в 35 м	解鎖35公尺內已驗證車輛	解鎖35米內已驗證車輛
Clone and register a driven vehicle	复制你驾驶过的车辆钥匙并登记	Schlüssel eines gefahrenen Autos kopieren und registrieren	Copia la llave y registra un vehículo conducido	Copiez la clé et enregistrez un véhicule conduit	Скопировать ключ и учесть машину	複製曾駕駛車輛的鑰匙並登記	複製曾駕駛車輛的車匙並登記
ADVANCED	高级	ERWEITERT	AVANZADO	AVANCÉ	РАСШИРЕННЫЙ	進階	進階
STANDARD	标准	STANDARD	ESTÁNDAR	STANDARD	СТАНДАРТ	標準	標準
TRACKING	定位中	VERFOLGUNG	SEGUIMIENTO	SUIVI	ОТСЛЕЖИВАНИЕ	定位中	定位中
SERVICE	维修	SERVICE	SERVICIO	ENTRETIEN	ОБСЛУЖИВАНИЕ	維修	維修
DIRT {1}	污垢 {1}	SCHMUTZ {1}	SUCIEDAD {1}	SALETÉ {1}	ГРЯЗЬ {1}	髒污 {1}	污垢 {1}
TIER {1} / 5  |  +{2}% POWER	等级 {1}/5 | +{2}% 动力	STUFE {1}/5 | +{2}% LEISTUNG	NIVEL {1}/5 | +{2}% POTENCIA	NIVEAU {1}/5 | +{2}% PUISSANCE	УРОВЕНЬ {1}/5 | +{2}% МОЩНОСТИ	等級 {1}/5 | +{2}% 動力	等級 {1}/5 | +{2}% 動力
RESTORE ORIGINAL	恢复原车牌	ORIGINAL WIEDERHERSTELLEN	RESTAURAR ORIGINAL	RESTAURER ORIGINAL	ВЕРНУТЬ ОРИГИНАЛ	還原原車牌	還原原車牌
APPLY FIELDKIT PLATE	应用专用车牌	FIELDKIT-KENNZEICHEN	PLACA FIELDKIT	PLAQUE FIELDKIT	НОМЕР FIELDKIT	套用專用車牌	套用專用車牌
UNLOCK VEHICLE	解锁车辆	FAHRZEUG ENTRIEGELN	DESBLOQUEAR VEHÍCULO	DÉVERROUILLER	ОТКРЫТЬ МАШИНУ	解鎖車輛	解鎖車輛
CONFIRM / NO REFUND	确认 / 不退款	BESTÄTIGEN / KEINE ERSTATTUNG	CONFIRMAR / SIN REEMBOLSO	CONFIRMER / NON REMBOURSÉ	ПОДТВЕРДИТЬ / БЕЗ ВОЗВРАТА	確認 / 不退款	確認 / 不退款
FREE / CONFIRM	免费 / 确认	KOSTENLOS / BESTÄTIGEN	GRATIS / CONFIRMAR	GRATUIT / CONFIRMER	БЕСПЛАТНО / ПОДТВЕРДИТЬ	免費 / 確認	免費 / 確認
SET MAP TARGET	设置地图目标	KARTENZIEL SETZEN	MARCAR EN MAPA	MARQUER SUR CARTE	ОТМЕТИТЬ НА КАРТЕ	設定地圖目標	設定地圖目標
SERVICES & TUNING	维修与调校	SERVICE & TUNING	SERVICIO Y AJUSTE	ENTRETIEN ET RÉGLAGES	СЕРВИС И ТЮНИНГ	維修與調校	維修及調校
KEY MANAGEMENT	钥匙管理	SCHLÜSSELVERWALTUNG	GESTIÓN DE LLAVES	GESTION DES CLÉS	УПРАВЛЕНИЕ КЛЮЧАМИ	鑰匙管理	車匙管理
REGISTRATION & TRACKING	登记与定位	REGISTRIERUNG & ORTUNG	REGISTRO Y SEGUIMIENTO	ENREGISTREMENT ET SUIVI	УЧЁТ И СЛЕЖЕНИЕ	登記與定位	登記及定位
PRESS CONFIRM AGAIN TO COMPLETE	再次确认以完成	ERNEUT BESTÄTIGEN	CONFIRMA DE NUEVO	CONFIRMEZ À NOUVEAU	ПОДТВЕРДИТЕ ПОВТОРНО	再次確認以完成	再次確認以完成
SERVICE RANGE: 35 M	服务范围：35米	SERVICERADIUS: 35 M	ALCANCE: 35 M	PORTÉE : 35 M	РАДИУС: 35 М	服務範圍：35公尺	服務範圍：35米
Registered vehicles retain keys and trackers.	登记车辆保留钥匙和定位器。	Registrierte Fahrzeuge behalten Schlüssel und Tracker.	Los registrados conservan llaves y rastreadores.	Les véhicules enregistrés gardent clés et traceurs.	Учтённые машины сохраняют ключи и маяки.	登記車輛保留鑰匙與定位器。	登記車輛保留車匙及定位器。
Repair vehicle	维修车辆	Fahrzeug reparieren	Reparar vehículo	Réparer le véhicule	Ремонт машины	維修車輛	維修車輛
Wash vehicle	清洗车辆	Fahrzeug waschen	Lavar vehículo	Laver le véhicule	Мойка машины	清洗車輛	清洗車輛
Reinforced tyres	强化轮胎	Verstärkte Reifen	Neumáticos reforzados	Pneus renforcés	Усиленные шины	強化輪胎	強化輪胎
Engine power tuning	引擎动力调校	Motorleistung abstimmen	Ajustar potencia	Régler la puissance	Настройка мощности	引擎動力調校	引擎動力調校
Door lock	车门锁	Türverriegelung	Cierre de puertas	Verrouillage des portes	Замки дверей	車門鎖	車門鎖
Engine on / off	发动机开关	Motor ein / aus	Motor encendido / apagado	Moteur marche / arrêt	Двигатель вкл. / выкл.	引擎開關	引擎開關
FieldKit plate / restore	专用车牌 / 还原	FieldKit-Schild / zurück	Placa FieldKit / restaurar	Plaque FieldKit / rétablir	Номер FieldKit / вернуть	專用車牌 / 還原	專用車牌 / 還原
Clone vehicle key	复制车辆钥匙	Fahrzeugschlüssel kopieren	Copiar llave del vehículo	Copier la clé du véhicule	Копировать ключ машины	複製車輛鑰匙	複製車匙
Use cloned key	使用复制钥匙	Schlüsselkopie nutzen	Usar llave copiada	Utiliser la clé copiée	Использовать копию ключа	使用複製鑰匙	使用複製車匙
Revoke cloned key	撤销复制钥匙	Schlüsselkopie entfernen	Revocar llave copiada	Révoquer la clé copiée	Удалить копию ключа	撤銷複製鑰匙	撤銷複製車匙
Register ownership	登记所有权	Besitz registrieren	Registrar propiedad	Enregistrer propriété	Зарегистрировать владение	登記所有權	登記所有權
Standard tracker	标准定位器	Standard-Tracker	Rastreador estándar	Traceur standard	Стандартный маяк	標準定位器	標準定位器
Advanced tracker	高级定位器	Erweiterter Tracker	Rastreador avanzado	Traceur avancé	Улучшенный маяк	進階定位器	進階定位器
Select tracking target	选择定位目标	Ortungsziel wählen	Seleccionar objetivo	Choisir la cible de suivi	Выбрать цель слежения	選擇定位目標	選擇定位目標
Remove registration	删除登记	Registrierung löschen	Quitar registro	Supprimer l’enregistrement	Снять с учёта	刪除登記	刪除登記
Ownership storage unavailable	车辆登记存储不可用	Fahrzeugregister nicht verfügbar	Registro no disponible	Registre indisponible	Реестр недоступен	車輛登記儲存無法使用	車輛登記儲存未能使用
Tracking target selected	已选择定位目标	Ortungsziel gewählt	Objetivo seleccionado	Cible de suivi choisie	Цель слежения выбрана	已選擇定位目標	已選擇定位目標
Install a tracker first	请先安装定位器	Zuerst Tracker installieren	Instala un rastreador primero	Installez d’abord un traceur	Сначала установите маяк	請先安裝定位器	請先安裝定位器
Service unavailable; park the verified vehicle within 35 m	服务不可用；请将验证车辆停在35米内。	Service nicht verfügbar; Fahrzeug in 35 m parken.	Servicio no disponible; aparca a 35 m.	Service indisponible ; garez-vous à 35 m.	Сервис недоступен; машина должна быть в 35 м.	服務無法使用；請將驗證車輛停在35公尺內。	服務未能使用；請將驗證車輛泊在35米內。
Vehicle identity changed	车辆身份已变更	Fahrzeugidentität geändert	Identidad del vehículo cambió	Identité du véhicule modifiée	Машина изменилась	車輛識別已變更	車輛識別已變更
Vehicle occupied	车辆已被占用	Fahrzeug besetzt	Vehículo ocupado	Véhicule occupé	Машина занята	車輛已被占用	車輛已被佔用
Garage record already exists	车库记录已存在	Garageneintrag existiert	Registro ya existe	Entrée déjà existante	Запись уже существует	車庫紀錄已存在	車房紀錄已存在
Registration limit reached	达到登记上限	Registrierungslimit erreicht	Límite de registros alcanzado	Limite de registre atteinte	Достигнут лимит учёта	達到登記上限	已達登記上限
Vehicle position unavailable	无法获取车辆位置	Fahrzeugposition nicht verfügbar	Posición no disponible	Position indisponible	Позиция недоступна	車輛位置無法取得	未能取得車輛位置
Garage save unavailable	无法保存车库	Garage nicht speicherbar	No se pudo guardar el garaje	Garage non sauvegardable	Гараж не сохранён	無法儲存車庫	未能儲存車房
Vehicle key cloned	车辆钥匙已复制	Fahrzeugschlüssel kopiert	Llave copiada	Clé du véhicule copiée	Ключ машины скопирован	車輛鑰匙已複製	車匙已複製
Vehicle key revoked	车辆钥匙已撤销	Schlüsselkopie entfernt	Llave revocada	Clé révoquée	Копия ключа удалена	車輛鑰匙已撤銷	車匙已撤銷
Garage record saved	车库记录已保存	Garageneintrag gespeichert	Registro guardado	Entrée sauvegardée	Запись гаража сохранена	車庫紀錄已儲存	車房紀錄已儲存
Cloned key unavailable	复制钥匙不可用	Schlüsselkopie nicht verfügbar	Llave copiada no disponible	Clé copiée indisponible	Копия ключа недоступна	複製鑰匙無法使用	複製車匙未能使用
Vehicle already unlocked	车辆已解锁	Fahrzeug bereits entriegelt	Vehículo ya abierto	Véhicule déjà déverrouillé	Машина уже открыта	車輛已解鎖	車輛已解鎖
Cloned key used	已使用复制钥匙	Schlüsselkopie benutzt	Llave copiada usada	Clé copiée utilisée	Копия ключа использована	已使用複製鑰匙	已使用複製車匙
Key use not confirmed by game	游戏未确认钥匙操作	Spiel hat Schlüsselnutzung nicht bestätigt	El juego no confirmó la llave	Clé non confirmée par le jeu	Игра не подтвердила ключ	遊戲未確認鑰匙操作	遊戲未確認車匙操作
Vehicle list changed; select again	车辆列表已变更；请重新选择。	Fahrzeugliste geändert; erneut wählen.	Lista modificada; vuelve a elegir.	Liste modifiée ; choisissez à nouveau.	Список изменился; выберите заново.	車輛列表已變更；請重新選擇。	車輛清單已變更；請重新選擇。
REINFORCED	已强化	VERSTÄRKT	REFORZADO	RENFORCÉ	УСИЛЕНО	已強化	已強化
LEFT / RIGHT PANEL   |   UP / DOWN SELECT   |   PAGE UP / DOWN JUMP   |   ENTER / A APPLY   |   DELETE / X LOWER TUNE	左右切换面板 | 上下选择 | 翻页跳转 | 确认应用 | 删除/X降级	LI/RE BEREICH | AUF/AB WÄHLEN | BILD HOCH/RUNTER SPRUNG | ENTER/A | ENTF/X TUNING SENKEN	IZQ./DER. PANEL | ARRIBA/ABAJO ELEGIR | PÁG. SALTAR | ENTER/A APLICAR | SUPR/X BAJAR	GAUCHE/DROITE PANNEAU | HAUT/BAS CHOIX | PAGE SAUT | ENTRÉE/A | SUPPR/X RÉDUIRE	ВЛЕВО/ВПРАВО ПАНЕЛЬ | ВВЕРХ/ВНИЗ ВЫБОР | PAGE ПЕРЕХОД | ENTER/A | DEL/X СНИЗИТЬ	左右切換面板 | 上下選擇 | 換頁跳轉 | 確認套用 | 刪除/X降級	左右切換面板 | 上下選擇 | 換頁跳轉 | 確認套用 | 刪除/X降級
Garage service confirmed	车辆服务已确认	Fahrzeugservice bestätigt	Servicio confirmado	Service confirmé	Сервис подтверждён	車輛服務已確認	車輛服務已確認
Garage service not confirmed	车辆服务未确认	Fahrzeugservice nicht bestätigt	Servicio no confirmado	Service non confirmé	Сервис не подтверждён	車輛服務未確認	車輛服務未確認
Vehicle unavailable	车辆不可用	Fahrzeug nicht verfügbar	Vehículo no disponible	Véhicule indisponible	Машина недоступна	車輛無法使用	車輛未能使用
Vehicle occupied by another driver	车辆有其他驾驶员	Fahrzeug hat anderen Fahrer	Otro conductor ocupa el vehículo	Un autre conducteur occupe le véhicule	За рулём другой водитель	車輛有其他駕駛員	車輛有其他駕駛者
Plate changed externally; original not overwritten	车牌已被外部修改；未覆盖。	Kennzeichen extern geändert; nicht überschrieben.	Placa modificada; no se sobrescribe.	Plaque modifiée ; non écrasée.	Номер изменён; не перезаписан.	車牌已被外部修改；未覆寫。	車牌已被外部修改；未覆寫。
Vehicle tuning tier {1} / 5 — power request when driving	调校等级 {1}/5；驾驶时请求动力	Tuningstufe {1}/5 – Leistung beim Fahren	Nivel {1}/5; potencia al conducir	Réglage {1}/5 – puissance en conduite	Тюнинг {1}/5 — мощность при езде	調校等級 {1}/5；駕駛時請求動力	調校等級 {1}/5；駕駛時請求動力
]=]
local words,rules={},{}
local function escape(s)return (s:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])","%%%1")) end
for line in rows:gmatch("[^\n]+") do
 local v={};for cell in line:gmatch("[^\t]+") do v[#v+1]=cell end
 if #v==8 then
  if v[1]:find("{%d+}") then
   local ids,parts={},{};local pos=1;local literal=0
   for a,n,b in v[1]:gmatch("(){(%d+)}()") do
    local chunk=v[1]:sub(pos,a-1);literal=literal+#chunk
    parts[#parts+1]=escape(chunk);parts[#parts+1]="(.-)";ids[#ids+1]=tonumber(n);pos=b
   end
   local tail=v[1]:sub(pos);parts[#parts+1]=escape(tail)
   rules[#rules+1]={pattern="^"..table.concat(parts).."$",ids=ids,v=v,weight=literal+#tail}
  else words[v[1]:upper()]=v end
 end
end
table.sort(rules,function(a,b)return a.weight>b.weight end)
function L.get(s,lang)local v=words[s:upper()];return v and v[lang] end
local cache,cached={},0
local function resolve(s,lang,lookup,depth)
 local t=lookup(s,lang);if t then return t end
 if depth>3 then return nil end
 for _,r in ipairs(rules) do
  local args={s:match(r.pattern)}
  if #args==#r.ids then
   local values={};for i,id in ipairs(r.ids) do values[id]=resolve(args[i],lang,lookup,depth+1) or args[i] end
   local template=r.v[lang] or (lang==9 and lookup(r.v[1],lang))
   if template then return (template:gsub("{(%d+)}",function(id)return values[tonumber(id)] or "" end)) end
  end
 end
 local a,b=s:match("^(.-) / (.-)$")
 if a and b then
  local x,y=lookup(a,lang),lookup(b,lang)
  if x and (y or b=="USD" or b=="EUR" or b=="RUB" or b=="CNY") then return x.." / "..(y or b) end
 end
end
function L.dynamic(s,lang,lookup)
 if #s>1000 then return nil end
 local key=tostring(lang)..":"..s;local v=cache[key]
 if v~=nil then return v or nil end
 v=resolve(s,lang,lookup,0)
 if cached>=512 then cache={};cached=0 end
 cache[key]=v or false;cached=cached+1
 return v
end
return L
