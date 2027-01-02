// All game content. Edit this file to add jobs, businesses, homes or upgrades.
// Industry rows run from the entry rung to the top. "A / B" makes two branches.
//   s: pay tier of the first row    f: pay factor    edu: schooling level needed, one digit per row
//   x: tier at which you may cross from one branch to the other
//   open: [industry, tier] pairs; finishing ANY job at that tier (or above) there opens this tree
//   biz: three businesses, unlocked by working at the 3rd-ish, 6th and 9th tier of that industry
const INDUSTRIES = [
  { id:'street', name:'Street and charity', s:0, f:1, x:4, edu:'00000122344', open:[], color:'#a8764a', rows:[
    'Panhandler','Can collector / Busker','Flyer hander / Window washer','Day labourer / Street vendor','Handyman / Market stallholder',
    'Shelter volunteer lead / Community organiser','Outreach manager / Fundraiser','Charity director','National charity chief','Global aid envoy','World foundation chair'],
    biz:['Market stall','Thrift store chain','Social impact fund'] },
  { id:'food', name:'Food and hospitality', s:1, f:.95, x:5, edu:'0001122334', open:[['street',1]], color:'#d9573a', rows:[
    'Dishwasher','Fast food crew / Busser','Line cook / Waiter','Sous chef / Bartender','Head chef / Restaurant manager',
    'Celebrity chef / Hotel manager','Restaurateur','Hospitality vice president','Hotel chain president','Global hospitality CEO'],
    biz:['Taco truck','Restaurant group','Resort empire'] },
  { id:'retail', name:'Retail', s:1, f:.95, x:4, edu:'0011223344', open:[['street',2]], color:'#e08a2c', rows:[
    'Shelf stacker','Cashier / Stockroom hand','Sales associate / Inventory clerk','Department lead / Buyer','Store manager / Senior buyer',
    'District manager / E-commerce lead','Regional director','Chief merchandising officer','Retail president','Retail giant CEO'],
    biz:['Online shop','Supermarket','Department store empire'] },
  { id:'farm', name:'Agriculture', s:1, f:.9, x:4, edu:'0001223344', open:[['street',2]], color:'#6f9a3c', rows:[
    'Fruit picker','Farmhand / Stable hand','Tractor driver / Livestock keeper','Crop supervisor / Herd manager','Farm manager / Ranch manager',
    'Agronomist / Livestock broker','Agribusiness owner','Commodities director','Agri-group president','World food CEO'],
    biz:['Vegetable plot','Orchard and dairy','Farmland trust'] },
  { id:'build', name:'Construction', s:2, f:1.05, x:5, edu:'012223344', open:[['street',3]], color:'#e0a92c', rows:[
    'Site labourer','Bricklayer / Apprentice electrician','Master mason / Electrician','Site foreman / Electrical contractor','Project manager / Engineering lead',
    'General contractor','Construction director','Megaproject president','Global builder CEO'],
    biz:['Tool rental','Contracting firm','Infrastructure giant'] },
  { id:'factory', name:'Manufacturing', s:2, f:1, x:5, edu:'011223344', open:[['street',3]], color:'#8a7f76', rows:[
    'Assembly line worker','Machine operator / Quality checker','CNC machinist / Quality inspector','Line supervisor / Process technician','Plant manager / Process engineer',
    'Operations director','Vice president of production','Manufacturing president','Industrial group CEO'],
    biz:['3D print workshop','Parts factory','Robotics works'] },
  { id:'transport', name:'Transport and logistics', s:2, f:1, x:5, edu:'011223344', open:[['street',3],['food',2]], color:'#3f86b5', rows:[
    'Bike courier','Delivery driver / Warehouse picker','Truck driver / Forklift lead','Fleet dispatcher / Warehouse manager','Airline pilot / Supply chain manager',
    'Logistics director','Freight vice president','Shipping line president','Global logistics CEO'],
    biz:['Delivery van','Trucking fleet','Cargo airline'] },
  { id:'media', name:'Media and entertainment', s:2, f:1.1, x:5, edu:'001122333', open:[['street',3],['food',3]], color:'#c4437a', rows:[
    'Film extra','Stagehand / Open mic act','Camera operator / Touring musician','Video editor / Recording artist','Film director / Chart-topping star',
    'Executive producer','Studio vice president','Network president','Media empire CEO'],
    biz:['Video channel','Recording studio','Film studio'] },
  { id:'sport', name:'Sport and fitness', s:2, f:1.1, x:5, edu:'011222333', open:[['street',4],['retail',2],['farm',3]], color:'#e2662f', rows:[
    'Gym attendant','Fitness trainer / Amateur athlete','Head coach / Semi-pro athlete','Club scout / Professional athlete','Team manager / All-star champion',
    'Sports agent','Club general manager','League commissioner','Global sports CEO'],
    biz:['Boxing gym','Fitness chain','Championship team'] },
  { id:'health', name:'Healthcare', s:2, f:1.15, x:0, edu:'112345555', open:[['food',2],['retail',2],['street',4]], color:'#2f9d9a', rows:[
    'Hospital porter','Care assistant / Ambulance driver','Registered nurse / Paramedic','Nurse practitioner / Junior doctor','Head of nursing / Surgeon',
    'Chief of medicine','Hospital director','Hospital network president','Global health CEO'],
    biz:['Pharmacy','Private clinic','Hospital network'] },
  { id:'office', name:'Education', s:2, f:.95, x:5, edu:'112334555', open:[['street',4],['retail',3]], color:'#b9543f', rows:[
    'School caretaker','Teaching assistant / Library clerk','Teacher / Librarian','Head of department / Lecturer','Head teacher / Professor',
    'Dean','University provost','University president','Global education chair'],
    biz:['Tutoring service','Private school','University group'] },
  { id:'public', name:'Government', s:3, f:1.05, x:6, edu:'11233444', open:[['transport',3],['street',5],['office',3]], color:'#4d6fa8', rows:[
    'Postal worker','City clerk / Police officer','Council aide / Detective','City councillor / Police chief','Mayor','State governor','Senator','Head of state'],
    biz:['Consulting practice','Lobbying firm','Sovereign contracts'] },
  { id:'estate', name:'Real estate', s:3, f:1.15, x:6, edu:'11223344', open:[['build',3],['retail',4]], color:'#b06a3b', rows:[
    'Letting assistant','Letting agent / House flipper','Estate agent / Property manager','Luxury broker / Small developer','Property developer','Head of development','Real estate fund president','Skyline tycoon'],
    biz:['Rental flat','Apartment block','Skyscraper portfolio'] },
  { id:'tech', name:'Technology', s:3, f:1.25, x:6, edu:'12333444', open:[['retail',3],['factory',4],['office',3]], color:'#3465c9', rows:[
    'Phone repairer','Help desk agent / Junior developer','Systems admin / Software engineer','Security architect / Staff engineer','Startup founder','Chief technology officer','Platform president','Tech giant CEO'],
    biz:['Mobile app','Software company','Cloud platform'] },
  { id:'energy', name:'Energy', s:3, f:1.2, x:6, edu:'12233444', open:[['factory',3],['build',4]], color:'#d6b11f', rows:[
    'Meter reader','Solar installer / Rig hand','Grid technician / Drill operator','Wind farm manager / Rig manager','Plant director','Vice president of generation','Energy trading president','Global energy CEO'],
    biz:['Rooftop solar','Wind farm','National grid'] },
  { id:'finance', name:'Finance', s:3, f:1.4, x:6, edu:'12334444', open:[['retail',4],['office',4],['estate',4]], color:'#1f7a5c', rows:[
    'Bank teller','Loan officer / Trading floor runner','Financial analyst / Junior trader','Portfolio manager / Senior trader','Investment banker','Hedge fund manager','Investment bank president','Wall Street titan'],
    biz:['Microloan book','Private equity fund','Investment bank'] },
  { id:'law', name:'Law', s:4, f:1.3, x:7, edu:'2345555', open:[['public',4],['finance',4],['office',4]], color:'#7a4b3a', rows:[
    'Paralegal','Associate lawyer / Public defender','Corporate lawyer / Prosecutor','Law partner / Judge','Managing partner','Chief justice','Global law firm chair'],
    biz:['Legal documents site','Law firm','Patent portfolio'] },
  { id:'science', name:'Science and space', s:4, f:1.3, x:7, edu:'3455555', open:[['tech',5],['health',5],['office',5],['energy',5]], color:'#5a4fb0', rows:[
    'Lab technician','Research scientist / Test engineer','Principal scientist / Rocket engineer','Nobel laureate / Astronaut','Chief scientist','Space programme director','Interplanetary CEO'],
    biz:['Testing lab','Biotech company','Satellite network'] },
  { id:'military', name:'Military', s:2, f:1.05, x:5, edu:'111223444', open:[['street',3],['sport',3]], color:'#5f6b3a', rows:[
    'Recruit','Infantry soldier / Aircraft mechanic','Corporal / Flight engineer','Sergeant / Pilot officer','Army captain / Squadron leader',
    'Colonel','Brigadier general','Four-star general','Chief of the defence staff'],
    biz:['Surplus store','Security company','Aerospace contractor'] },
  { id:'fashion', name:'Fashion and beauty', s:2, f:1.05, x:5, edu:'001222334', open:[['retail',2],['street',3]], color:'#d4688f', rows:[
    'Salon sweeper','Hair stylist / Seamstress','Make-up artist / Pattern cutter','Salon manager / Fashion designer','Celebrity stylist / Head designer',
    'Creative director','Fashion house vice president','Luxury brand president','Global luxury CEO'],
    biz:['Nail bar','Clothing label','Luxury fashion house'] },
  { id:'mining', name:'Mining', s:2, f:1.15, x:5, edu:'012233444', open:[['street',3],['farm',3]], color:'#9a6b32', rows:[
    'Quarry hand','Drill operator / Haul truck driver','Blaster / Survey technician','Shift boss / Geologist','Mine manager / Exploration lead',
    'Mining operations director','Vice president of minerals','Mining group president','Global mining CEO'],
    biz:['Gravel pit','Copper mine','Rare metals group'] },
  { id:'auto', name:'Automotive', s:2, f:1.05, x:5, edu:'012223344', open:[['street',3],['transport',3],['factory',3]], color:'#c23b3b', rows:[
    'Car washer','Tyre fitter / Car salesperson','Mechanic / Senior salesperson','Master technician / Sales manager','Workshop owner / Dealership manager',
    'Regional dealer principal','Vice president of vehicles','Car brand president','Global carmaker CEO'],
    biz:['Repair garage','Car dealership','Electric car maker'] },
  { id:'telecom', name:'Telecoms', s:3, f:1.2, x:6, edu:'12233444', open:[['build',3],['retail',3]], color:'#2b8fc4', rows:[
    'Cable installer','Line technician / Call centre agent','Tower engineer / Account manager','Network architect / Regional sales lead','Network operations director',
    'Chief network officer','Telecoms president','Global telecoms CEO'],
    biz:['Phone kiosk','Broadband provider','Undersea cable network'] },
  { id:'insure', name:'Insurance', s:3, f:1.25, x:6, edu:'12333444', open:[['retail',4],['office',3],['finance',3]], color:'#48739b', rows:[
    'Claims clerk','Insurance agent / Claims adjuster','Senior broker / Underwriter','Agency manager / Actuary','Risk director',
    'Chief underwriting officer','Insurance group president','Global reinsurance CEO'],
    biz:['Insurance agency','Regional insurer','Reinsurance giant'] },
  // Secret trees stay out of the Careers list until they are found. secret = how the game describes the way in.
  { id:'wizard', name:'Wizardry', secret:'Trust the man in the bathrobe', s:1, f:1.3, x:5, edu:'0000000000', open:[], color:'#5b3fa0', bizCost:[2500,180000,2.4e7], rows:[
    'Cauldron scrubber','Potion bottler / Familiar walker','Apprentice alchemist / Broom courier','Potion master / Charm caster','Golem builder / Dragon handler',
    'Court enchanter / Battle mage','Tower wizard','Council archmage','Keeper of the realms','Wizard supreme'],
    biz:['Potion stall','Enchanted forge','Dragon gold vault'] },
  { id:'alien', name:'Alien affairs', secret:'Top science and space', s:11, f:1, x:14, edu:'5555555', open:[], color:'#2aa876', bizCost:[6e11,3e13,1.5e15], bizTier:[12,14,16], rows:[
    'Willing abductee','Space zoo exhibit / Tentacle interpreter','Saucer pilot / Earth ambassador','Crop circle architect / Star trader','Mothership commander','Galactic senator','Galactic overlord'],
    biz:['Saucer rental','Moon hotel chain','Dyson sphere'] },
  { id:'hero', name:'Superheroics', secret:'Do three good deeds', s:3, f:1.35, x:6, edu:'00000000', open:[], color:'#d63b4a', bizCost:[9000,240000,3e7], bizTier:[4,6,9], rows:[
    'Cat rescuer','Rooftop lookout / Sidekick','Masked vigilante / Gadget tester','Bridge catcher / Team strategist','City protector','League captain','Planet guardian','Living legend'],
    biz:['Cape dry cleaner','Gadget workshop','Hero league franchise'] },
  { id:'pirate', name:'Piracy', secret:'Follow the parrot', s:4, f:1.5, x:7, edu:'0000000', open:[], color:'#8c2f39', bizCost:[14000,300000,3.4e7], bizTier:[5,7,9], rows:[
    'Deck swabber','Cannon loader / Lookout','Quartermaster / Map reader','First mate / Treasure diver','Pirate captain','Fleet admiral of the black flag','Pirate monarch'],
    biz:['Rum tavern','Smugglers cove','Sunken gold fleet'] },
  { id:'spy', name:'Espionage', secret:'Reply to the note in the newspaper', s:5, f:1.5, x:7, edu:'233444', open:[], color:'#46586b', bizCost:[60000,900000,4e7], bizTier:[6,8,9], rows:[
    'Dead drop courier','Surveillance operative / Code breaker','Field agent / Double agent','Station chief','Spymaster','Person who does not exist'],
    biz:['Fake laundrette','Gadget laboratory','Private satellite ring'] },
  { id:'time', name:'Time travel', secret:'Survive a full year', s:9, f:1.3, x:11, edu:'334445', open:[], color:'#b8792a', bizCost:[9e7,6e9,4e11], bizTier:[10,12,14], rows:[
    'Clock winder','Paradox cleaner / Dinosaur census taker','Renaissance consultant / Future archivist','Timeline editor','Warden of the centuries','Keeper of all time'],
    biz:['Antique shop, stocked fresh','Prehistoric safari','Patent on tomorrow'] },
  { id:'vampire', name:'Vampire court', secret:'Accept the invitation at the mansion', s:8, f:1.3, x:10, edu:'222333', open:[], color:'#7d1f35', bizCost:[4e7,1.5e9,9e10], bizTier:[9,11,13], rows:[
    'Coffin polisher','Bat handler / Midnight butler','Castle steward / Blood sommelier','Count of the valley','Elder of the night council','Eternal sovereign'],
    biz:['All-night blood bank','Gothic castle hotel','Thousand-year trust fund'] },
  { id:'sea', name:'Atlantis', secret:'Listen to the voice in the waves', s:10, f:1.2, x:12, edu:'333444', open:[], color:'#1f9aa6', bizCost:[3e10,2e12,1e14], bizTier:[11,13,15], rows:[
    'Barnacle scraper','Seahorse groom / Coral gardener','Whale diplomat / Tide engineer','Trident bearer','Regent of the reef','Ruler of the seven seas'],
    biz:['Pearl farm','Undersea resort','Ocean floor title deeds'] }
];

const TIER_PAY  = [16,46,78,130,220,390,760,1700,4600,16000,75000, 5e5,3e6,2e7,1.2e8,7e8,4e9,3e10];  // dollars per day
const TIER_DAYS = [3,4,6,9,13,18,24,32,42,55,40, 45,50,55,60,65,70,50];                     // days before the next rung opens
const TIER_HOME = [0,0,1,2,3,4,5,6,7,8,9, 10,11,12,13,14,15,16];                           // lowest home that rung expects

// Energy: every job you hold uses some, by tier. You start with ENERGY_BASE, plus 1 per home and 1 per two wealth titles.
const TIER_ENERGY = [1,2,2,3,4,5,6,7,8,9,10, 11,12,13,14,15,16,17], ENERGY_BASE = 3;

const JOBS = {}, JOB_LIST = [];
for (const I of INDUSTRIES) {
  I.jobs = I.rows.map((r, i) => r.split(' / ').map((name, c, all) => {
    const t = I.s + i, j = { id:`${I.id}-${i}-${c}`, ind:I.id, name, t, row:i, c, n:all.length, edu:+I.edu[i],
      pay:Math.round(TIER_PAY[t] * I.f * (c ? 1.06 : 1)), need:TIER_DAYS[t], energy:TIER_ENERGY[t], home:TIER_HOME[t], par:[] };
    JOBS[j.id] = j; JOB_LIST.push(j); return j;
  }));
  I.jobs.forEach((row, i) => row.forEach(j => {
    if (!i) return;
    const up = I.jobs[i - 1];
    j.par = (up.length === 2 && row.length === 2 && j.t !== I.x ? [up[j.c]] : up).map(p => p.id);
  }));
  I.top = I.jobs[I.jobs.length - 1][0];
}
const IND = Object.fromEntries(INDUSTRIES.map(i => [i.id, i]));

const HOMES = [ // name, price, daily cost, note
  ['Shop doorway',0,0,'Cold concrete and a borrowed blanket.'],
  ['Tent by the overpass',45,0,'Dry, mostly. Yours, entirely.'],
  ['Shelter bunk',160,4,'A shower, a locker and an address for job forms.'],
  ['Old van',700,8,'It even starts on warm days.'],
  ['Rented room',2200,22,'One shelf in a shared fridge.'],
  ['Studio flat',7500,50,'The bed is in the kitchen, but the door locks.'],
  ['One-bed apartment',26000,110,'A whole separate room for sleeping.'],
  ['Townhouse',95000,240,'Stairs of your own.'],
  ['Family house',360000,600,'A garden and a garage.'],
  ['Downtown loft',1.3e6,1800,'Brick walls, tall windows, short commute.'],
  ['Gated villa',6e6,6000,'The gate opens when it sees your car.'],
  ['Penthouse',3e7,2.4e4,'You can see the old doorway from up here.'],
  ['Hillside mansion',1.6e8,1e5,'Eleven bathrooms. You have used four.'],
  ['Vineyard estate',9e8,5e5,'The label has your name on it.'],
  ['Private island',6e9,3e6,'It has its own weather.'],
  ['Superyacht',4e10,1.6e7,'A smaller yacht carries the helicopter.'],
  ['Orbital residence',4e11,1e8,'Sixteen sunrises a day.']
].map(([name, cost, upkeep, note], i) => ({ i, name, cost, upkeep, note }));

const SCHOOL = [
  { name:'No qualifications' },
  { name:'High school diploma', cost:70, days:4 },
  { name:'Trade certificate', cost:1200, days:7 },
  { name:"Bachelor's degree", cost:14000, days:11 },
  { name:"Master's degree", cost:110000, days:13 },
  { name:'Doctorate', cost:700000, days:16 }
];

// kind: pay = job pay, xp = experience, biz = business income, cost = living costs, tap = hustle, special
const UPGRADES = [
  ['sign','Better cardboard sign',12,'pay',.25,'Legible from across the road.'],
  ['cup','Bigger cup',28,'tap',1,'Hustle taps are worth double.'],
  ['gloves','Fingerless gloves',55,'pay',.15,'Work through the cold mornings.'],
  ['library','Library card',80,'xp',.15,'Free books, warm chairs.'],
  ['boots','Second-hand boots',140,'pay',.15,'No more cardboard insoles.'],
  ['haircut','Proper haircut',220,'xp',.1,'People look you in the eye.'],
  ['phone','Prepaid phone',380,'pay',.2,'Bosses can finally ring you back.'],
  ['bank','Bank account',650,'biz',.2,'Income arrives without fees.'],
  ['bicycle','Used bicycle',950,'xp',.1,'Never late again.'],
  ['mealprep','Meal prep tubs',1500,'cost',.2,'Living costs down a fifth.'],
  ['broker','Brokerage account',2500,'special',0,'Opens the stock market.'],
  ['shirt','Interview outfit',3200,'pay',.2,'Ironed, even.'],
  ['laptop','Refurbished laptop',5200,'xp',.15,'Evening courses in bed.'],
  ['books','Bookkeeping software',8500,'biz',.25,'Finds the money you were losing.'],
  ['car','Reliable car',14000,'pay',.2,'Every job in the city is in range.'],
  ['mentor','A good mentor',24000,'xp',.15,'Lunch every Thursday.'],
  ['tax','Accountant',42000,'biz',.25,'Perfectly legal, surprisingly large.'],
  ['suit','Tailored suit',70000,'pay',.25,'It fits like a promotion.'],
  ['manager','Portfolio manager',120000,'special',0,'Can reinvest spare cash in businesses each night.'],
  ['club','Members club',180000,'xp',.15,'Half of business is lunch.'],
  ['brand','Personal brand',300000,'pay',.3,'They have heard of you.'],
  ['ops','Operations team',520000,'biz',.35,'Businesses run without your phone buzzing.'],
  ['assistant','Executive assistant',900000,'xp',.2,'Your calendar has a guardian.'],
  ['analyst','Research desk',1.6e6,'special',0,'Shows which way each stock is trending.'],
  ['driver','Driver and town car',2.8e6,'pay',.35,'Work from the back seat.'],
  ['holding','Holding company',5e6,'biz',.4,'One roof over everything you own.'],
  ['memoir','Best-selling memoir',1.1e7,'pay',.4,'From doorway to boardroom.'],
  ['coach','Leadership circle',2e7,'xp',.2,'Eight chief executives and a whiteboard.'],
  ['jet','Private jet',4.5e7,'pay',.5,'Three cities before supper.'],
  ['legal','In-house legal team',9e7,'biz',.4,'Contracts now favour you.'],
  ['family','Family office',2e8,'biz',.5,'Forty people who only think about your money.'],
  ['board','Seat on every board',4.5e8,'pay',.6,'You vote on your own bonus.'],
  ['algo','Trading algorithm',9e8,'biz',.5,'It never sleeps, so you can.'],
  ['tower','Tower with your name on it',2.5e9,'xp',.25,'Doors open before you knock.'],
  ['ipo','Record public offering',7e9,'biz',.6,'You rang the bell yourself.'],
  ['summit','Annual world summit',2.5e10,'pay',1,'Presidents wait in the lobby.'],
  ['index','Your own market index',1e11,'biz',.8,'Economies are measured against you.'],
  ['peace','Household name',5e11,'biz',1,'Children draw you in school.']
].map(([id, name, cost, kind, v, note]) => ({ id, name, cost, kind, v, note }));

// General businesses: anyone can buy these once they can nearly afford them.
const BIZ = [
  ['cans','Recycling route',30,9],['lemon','Lemonade stand',110,11],['mower','Lawn mowing round',420,13],
  ['vend','Vending machine',1500,15],['laundry','Coin laundry',6500,18],['wash','Car wash',28000,21],
  ['storage','Self-storage yard',120000,24],['parking','Parking garage',550000,27],['bill','Billboard network',2.4e6,30],
  ['index','Index fund stake',1.1e7,33],['toll','Toll road',5e7,36],['port','Container port',2.4e8,39],
  ['hedge','Hedge fund',1.2e9,42],['exch','Stock exchange',7e9,45],['central','Global reserve bank',5e10,48]
].map(([id, name, cost, pb]) => ({ id, name, cost, inc:cost / (pb * (1 + Math.max(0, Math.log10(cost) - 2.5) * .6)) }));
INDUSTRIES.forEach((I, k) => I.biz.forEach((name, n) => {
  const cost = I.bizCost ? I.bizCost[n] : Math.round([3500, 260000, 3.2e7][n] * (1 + k * [.35, .3, .5][n]) / 100) * 100;
  BIZ.push({ id:`${I.id}${n}`, name, cost, inc:cost / [26, 75, 170][n], ind:I.id, tier:(I.bizTier || [Math.max(3, I.s + 1), 6, 9])[n] });
}));
const BIZ_BY = Object.fromEntries(BIZ.map(b => [b.id, b]));
const GROW = 1.14, MILESTONES = [10, 25, 50, 75, 100, 150, 200, 300, 400];

const STAGES = [ [0,'Homeless'],[50,'Scraping by'],[200,'Off the pavement'],[750,'Getting steady'],[2500,'Paid weekly'],[8000,'Making rent'],
  [2e4,'Out of debt'],[5e4,'Comfortable'],[1.2e5,'Middle class'],[3e5,'Well off'],[1e6,'Millionaire'],[3e6,'Multi-millionaire'],[1e7,'Wealthy'],
  [3e7,'Very wealthy'],[1e8,'Magnate'],[3e8,'Tycoon'],[1e9,'Billionaire'],[1e10,'Multi-billionaire'],[1e11,'Richest in the country'],
  [3e11,'Richest alive'],[1e12,'Trillionaire'],[1e14,'Bigger than economies'],[1e16,'Owner of planets'],[1e18,'Galactic fortune'] ];

const STOCKS = [ // ticker, name, start price, daily swing, daily growth, daily dividend
  ['SOUP','Ladle & Co. Foods',24,.012,.0012,.0010],['BRIK','Brickyard Homes',58,.018,.0016,.0006],['VOLT','Voltaire Energy',41,.024,.0020,.0006],
  ['HAUL','Longhaul Freight',33,.020,.0018,.0004],['MEDI','Medivane Health',112,.018,.0020,.0003],['PIXL','Pixelport',87,.034,.0030,0],
  ['ORBT','Orbital Freightways',15,.050,.0038,0],['BNKR','Bankers United',140,.022,.0020,.0007]
].map(([t, name, p, vol, drift, div]) => ({ t, name, p, vol, drift, div }));

// Evening events. d = a typical day's income. Results: cash (in days of income), xp (days of experience).
const EVENTS = [
  { t:'A lost wallet', p:'It is lying by the kerb with an address inside.', a:[['Return it',{good:1,cash:.5,say:'The owner cries, then insists on a reward.'}],['Keep the cash',{cash:1,xp:-.5,say:'You sleep badly and work worse.'}]] },
  { t:'Extra shift', p:'Someone called in sick. Can you cover tonight?', a:[['Cover it',{good:1,cash:.8,say:'Double time, sore feet.'}],['Study instead',{xp:1,say:'You learn something the job never taught you.'}]] },
  { t:'Old friend', p:'Someone from the shelter needs help with a deposit.', a:[['Help them out',{good:1,cash:-.6,xp:1.5,say:'They introduce you to everyone they know.'}],['Not this time',{say:'They understand. You walk home quietly.'}]] },
  { t:'A tip at the counter', p:'A stranger swears a small bet cannot lose.', a:[['Take the bet',{odds:.45,cash:2,lose:-1,say:'It comes in. You are buying dinner.',bad:'It could, in fact, lose.'}],['Walk away',{say:'The best trade is sometimes no trade.'}]] },
  { t:'Free workshop', p:'A two-hour class with someone at the top of your field.', a:[['Go along',{xp:1.5,say:'You fill eleven pages of notes.'}],['Rest up',{cash:.3,say:'Fresh in the morning, you earn a little more.'}]] },
  { t:'Burst pipe', p:'Water everywhere. It is nobody’s fault.', a:[['Call a plumber',{cash:-.4,say:'Fixed by midnight.'}],['Fix it yourself',{odds:.5,cash:0,xp:1,lose:-.9,say:'A video, a wrench, a triumph.',bad:'You have made a second leak.'}]] },
  { t:'Local paper', p:'A reporter wants to tell your story.', a:[['Tell it all',{cash:1,say:'Strangers send kind notes, and some money.'}],['Talk about the work',{xp:1.2,say:'Your boss frames the article.'}]] },
  { t:'Swap meet', p:'A box of odds and ends for the price of a day’s work.', a:[['Buy the box',{odds:.6,cash:1.6,lose:-.8,say:'There was a rare watch at the bottom.',bad:'It is all cables. Every one.'}],['Just browse',{say:'Your boss frames the article.'}]] },
  // Everything from here on opens a secret tree. SECRET_CHANCE in core.js decides when each can happen.
  { t:'A crazy man approaches', p:'He is wearing a bathrobe and a colander. He grabs your sleeve, says the pigeons have chosen you, and holds out a bent stick.', secret:'wizard',
    a:[['Take the stick',{secret:'wizard',title:'The stick hums',say:'Every pigeon on the street bows. “Finally,” says the man. “You start tomorrow. Bring a sponge.”'}],['Back away slowly',{say:'“The pigeons are patient!” he shouts after you.'}]] },
  { t:'Someone has noticed', p:'A child points at you. “That’s the one who helps people!” An old woman hands you a parcel. Inside is a cape, in your size.', secret:'hero',
    a:[['Put it on',{secret:'hero',title:'It fits',say:'It catches the wind, though there is no wind. Somewhere, a cat is stuck in a tree.'}],['It is a bit much',{say:'She winks. “It will keep.”'}]] },
  { t:'A parrot on your shoulder', p:'It smells of salt and rum. It says “north by the old crane, midnight” and will not leave.', secret:'pirate',
    a:[['Go to the old crane',{secret:'pirate',title:'Welcome aboard',say:'There is a ship behind the container stacks. Somebody hands you a mop.'}],['Shoo it away',{say:'It takes your biscuit and goes.'}]] },
  { t:'A note in your newspaper', p:'The crossword is already filled in. Read downwards, it says: WE HAVE BEEN WATCHING. BLINK TWICE.', secret:'spy',
    a:[['Blink twice',{secret:'spy',title:'Eat the crossword',say:'A bus stops where there is no bus stop. The driver knows your name, and gives you a new one.'}],['Do the sudoku',{say:'The sudoku says: SUIT YOURSELF.'}]] },
  { t:'You bump into yourself', p:'They are older, better dressed and out of breath. “It has been a year. You take the watch now,” they say. “I did.”', secret:'time',
    a:[['Take the watch',{secret:'time',title:'It ticks backwards',say:'You already know how this conversation ends. You start yesterday.'}],['Ask for the lottery numbers',{say:'They sigh. “I had forgotten I said that.”'}]] },
  { t:'An invitation in red ink', p:'It was slid under the mansion door at midnight. Your neighbours, who have lived here for six hundred years, would like to meet you.', secret:'vampire',
    a:[['Go to dinner',{secret:'vampire',title:'They do not eat',say:'They admire your work ethic. They admire your neck. Mostly, they need someone to polish the coffins.'}],['Send your regrets',{say:'A bat collects your reply.'}]] },
  { t:'A voice in the waves', p:'It has called you by name every night since you bought the island. Tonight the tide goes out and leaves a staircase.', secret:'sea',
    a:[['Walk down',{secret:'sea',title:'You can breathe here',say:'Lights come on across the sea floor, street after street. Someone hands you a scraper for the barnacles.'}],['Close the window',{say:'The sea sounds disappointed.'}]] }
];
const STRANGER = EVENTS.findIndex(e => e.secret);
