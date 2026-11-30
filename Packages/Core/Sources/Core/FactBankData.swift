// FactBankData — the pop-up bank as data: one fact per line,
// "theme|label|text". Theme 1–8 follows FactBank.Theme; label is
// D (Documented), R (Reported), A (Arithmetic) or C (Claimed).
// Source and working for every line: "The Scroll Ledger" study
// (30 November 2026). To change the bank, edit lines here — the
// unit tests check the count, the 25-word limit and the labels.

extension FactBank {

    static let raw = #"""
1|A|Did you know that cutting social media by 5 minutes a day gives you back more than a day each year?
1|A|Five minutes a day is 30.4 hours a year: nearly two waking days.
1|A|Ten minutes less a day returns 60.8 hours a year: two and a half days.
1|A|Half an hour a day is 182.5 hours a year: over a week of your life.
1|A|One hour a day is 365 hours a year: 15 full days, or nearly 23 waking days.
1|A|An hour a day equals 45.6 eight-hour working days a year: nine working weeks.
1|A|Two hours a day is 730 hours a year: a whole month, day and night.
1|A|One hour a day for 50 years totals 2.1 years of your life.
1|A|Every minute a day is about six hours a year. Which minute goes first?
1|A|The UK average of 4 hours 30 minutes online a day is about 68 days a year.
1|A|The UK average of 51 minutes a day on YouTube is about 13 days a year.
1|A|Phone checks at 186 a day, the figure Americans report, come to about 67,900 a year.
2|R|Online adults spend about 18 hours 36 minutes a week on social and video feeds, a 2025 survey found.
2|R|Surveys suggest social and video feeds take about 16% of the typical online adult's waking life.
2|R|About 2 hours 39 minutes a day on social platforms adds up to over 40 days a year, reports say.
2|D|UK adults averaged 4 hours 30 minutes a day online in May 2025, Ofcom measured.
2|D|UK 18–24s averaged 6 hours 20 minutes online a day in May 2025; over-65s, 3 hours 20 minutes.
2|D|YouTube reached 94% of UK online adults in May 2025. X reached 39%, for six minutes a day.
2|D|UK children aged 8–14 averaged 2 hours 59 minutes online a day in Ofcom's 2025 tracking.
2|D|UK children aged 8–14 who use Snapchat opened it 841 times a month on average, Ofcom found.
2|D|Ofcom found 64% of UK 8–14s used a device between 11pm and 5am at least once in four weeks.
2|R|Minimum age is usually 13, yet about 55% of UK 3–12s used social media in 2024, Ofcom's survey found.
2|R|Engagement peaks from about 11am to 6pm on Tuesdays and Wednesdays, a 2026 analysis found. Sunday is quietest.
2|R|About 85% of Americans polled in 2025 said they check their phone within ten minutes of waking.
2|R|About 28% of UK internet users have silenced their notifications, Ofcom found. Have you?
3|D|Facebook and Instagram belong to Meta, which calls itself a "controlled company".
3|D|Mark Zuckerberg held 60.8% of Meta's votes in April 2026, its proxy statement shows.
3|A|Zuckerberg's 60.8% of Meta's votes rests on roughly 13.5% of its shares.
3|D|Meta's revenue for 2025 was $200.97 billion and its net profit $60.46 billion.
3|A|Meta took in about $8,100 every second during the third quarter of 2026.
3|A|During a five-minute scroll, Meta takes in about $2.4 million worldwide, at its 2026 rate.
3|A|About 97.6% of Meta's 2025 revenue came from advertising.
3|D|An average of 3.64 billion people used a Meta app each day in September 2026.
3|D|Meta booked a $9.89 billion charge in 2026 under an agreement with state attorneys general over teen mental health.
3|A|YouTube's adverts brought in $11.2 billion in three months of 2026: about $1,400 a second.
3|A|Google reportedly paid $1.65 billion for YouTube in 2006. Its adverts now earn that about every two weeks.
3|R|Larry Page and Sergey Brin together hold about 52.7% of Alphabet's votes, analysts report.
3|R|X is no longer a separate company: it reportedly passed to xAI in 2025 and SpaceX in 2026.
3|R|X's adverts earned about $1.8 billion in 2025; Twitter's last year as a public company brought $4.7 billion.
3|R|ByteDance, TikTok's owner, publishes no accounts; one estimate puts its 2025 revenue at about $186 billion.
4|D|Meta made $57.03 from each daily user across its apps in 2025, its annual report shows.
4|A|Meta's $57.03 a year per daily user is about 15.6 US cents a day.
4|D|Meta's revenue per daily user rose 15% in 2025. Did the time you gave it rise too?
4|D|Meta charges UK adults £2.99 a month on the web for Facebook and Instagram without adverts.
4|A|At £2.99 a month, Meta's UK advert-free price comes to £35.88 a year.
4|R|A North American Facebook user brought in about three times a European's revenue, Meta's last regional figures (2023) suggest.
4|R|One 2018 experiment found people wanted over $1,000, on average, to give up Facebook for a year.
4|R|Claimants in Facebook's $725 million Cambridge Analytica settlement received about $29 each, reports say.
4|R|Data brokers sold records on US military personnel for about 12 to 32 cents each, a 2023 study found.
4|D|Meta raised its price per advert 14% in a year while showing 10% more adverts, its 2026 results show.
5|D|A US regulator's 2024 report found big social platforms collected data on non-users too.
5|D|Mark Zuckerberg told Congress in 2018 that Facebook collects data on people who never signed up.
5|R|TikTok's UK policy changed on 30 November 2025 to cover precise device location, a terms archive reports.
5|R|One 2022 estimate: advert auctions broadcast the average UK user's activity and location about 462 times a day.
5|R|A 2024 study of 709 US volunteers found about 2,230 companies, on average, had sent Facebook data on each.
5|D|Meta states that it does not sell personal data to advertisers; it sells advertising placements.
5|D|Meta announced in 2024 that it would train AI on UK adults' public posts. An objection form exists.
5|D|The ICO said in March 2025 that targeted online adverts count as direct marketing, which you may refuse.
5|D|UK law entitles you to a copy of your personal data, normally free and within one month.
5|D|Ireland fined Meta €1.2 billion in May 2023 over transfers of European data to the US.
5|D|TikTok was fined €530 million in 2025, chiefly for transferring European users' data to China.
5|D|X was fined €120 million in December 2025, the first decision under the EU's Digital Services Act.
5|D|TikTok's £12.7 million UK fine concerned under-13s' data; a tribunal dismissed its appeal in July 2026.
5|D|Google and YouTube paid $170 million in 2019 over tracking viewers of children's channels for adverts.
5|R|Ireland issued about €4.04 billion in data fines from 2018; about €20 million had been paid by January 2026.
5|D|Deleting is not instant: Google says full removal takes about two months, and backups can last six.
6|R|Infinite scroll's designer, Aza Raskin, later likened such features to "behavioural cocaine", the BBC reported in 2018.
6|D|A court filing quotes internal TikTok research: 260 videos are enough to form a habit.
6|D|A court filing says TikTok's 60-minute prompt cut teenagers' daily use by about a minute and a half.
6|D|In March 2026 a Los Angeles jury found Meta and YouTube liable over designs that hook young users; appeals may follow.
6|R|One UCL study found a new daily habit took about 66 days to become automatic, not 21.
6|R|A UCL habit study found missing one day made no meaningful difference. A slip is not a reset.
6|R|The "eight-second attention span, shorter than a goldfish" has no traceable research behind it, journalists report.
6|R|One 2017 study found a phone on the desk lowered test scores; a 2022 replication found nothing. Researchers disagree.
6|R|In a 2025 trial, about 91% of people improved in mental health, wellbeing or attention after two weeks without mobile internet.
6|R|A Norwegian study of 45,202 students linked each extra hour of screens in bed with about 24 minutes less sleep.
6|R|About 11% of European adolescents showed problematic social media use in 2022, up from 7% in 2018, WHO surveys found.
6|R|Researchers disagree on harm: one analysis found technology use explained about 0.4% of variation in adolescent wellbeing, at most.
6|R|A 2020 trial found four weeks off Facebook freed about 60 minutes a day, and people used it less afterwards.
6|R|Tracking alone may help: one 2018 trial found anxiety fell even in the group that carried on as usual.
7|R|Office workers in one study took about 23 minutes on average to get back to an interrupted task.
7|R|One workplace study found about 44% of interruptions were self-inflicted. Who interrupts you most?
7|R|An ignored phone alert still distracts: one lab study found it impaired attention about as much as using the phone.
7|D|Holding and using a phone while driving in Britain carries six points and a £200 fine.
7|D|Phone at a red light? UK law treats it the same as phone use on the move.
7|D|A driver's mobile device was a recorded factor in 340 collisions in Great Britain in 2024, 20 of them fatal.
7|R|About 15% of UK drivers admitted texting, browsing or using social media at the wheel in a 2026 RAC survey.
7|R|In one simulator study, texting slowed young drivers' reactions by about 35%; alcohol at the legal limit, about 12%.
7|R|Studies suggest drivers using a phone are about four times more likely to crash, and hands-free helps little, WHO says.
7|R|Reading a text takes eyes off the road for about five seconds: at 55 mph, the length of an American football field.
7|D|US records show 3,208 people killed in 2024 in crashes involving distracted drivers of all kinds.
7|R|Phone-related pedestrian injuries in US emergency rooms rose from about 559 in 2004 to over 1,500 in 2010, one study estimated.
7|R|Researchers counted about 259 deaths while taking selfies worldwide between October 2011 and November 2017.
8|D|The pound has not been redeemable in gold since 1931, when Parliament ended the Bank's duty to sell bullion.
8|D|"I promise to pay the bearer": the Bank of England says this now means swapping a note for other notes.
8|R|"Fiat", as in fiat currency, is Latin for "let it be done", dictionaries record.
8|D|The Bank of England's 2014 paper says a bank making a loan creates a matching deposit at that moment.
8|D|Bank deposits made up 97% of the money in circulation, the Bank of England wrote in 2014.
8|D|Repaying a bank loan destroys money, according to the Bank of England's 2014 paper.
8|D|On a bank's books, a signed loan is the bank's asset and the deposit its liability, the Bank of England explains.
8|C|Some hold that a borrower's signature itself funds the loan; the central bank papers describe a new deposit and a loan to repay.
8|D|House Joint Resolution 192 of 5 June 1933 declared gold-payment clauses in US contracts against public policy.
8|C|Some hold that HJR 192 lets a person discharge debts without paying; its text says "upon payment, dollar for dollar".
8|C|Did the United States go bankrupt in 1933? Neither HJR 192 nor the Federal Reserve's history of that year's banking Act says so.
8|D|Loans are pooled and sold as securities: US rules define an asset-backed security as one serviced by a pool's cash flows.
8|D|A CUSIP is a nine-character code identifying an issuer and its financial instrument; an ISIN has twelve characters.
8|C|Is a birth certificate a traded security with a CUSIP? CUSIP's publisher lists identifiers for issuers and financial instruments only.
8|D|In UK statute, "person" includes "a body of persons corporate or unincorporate": Interpretation Act 1978.
8|D|A company is in law a separate person from its members, the House of Lords held in 1896.
8|R|Black's Law Dictionary of 1910 defines a legal fiction as an assumption that something false, or possibly false, is true.
8|C|Some hold that birth registration creates a second "strawman" person; the 1953 Act provides for registering every child's birth.
8|C|Some hold that a name in capital letters marks a separate legal entity; the Roman-law dictionary entry mentions no letter-case.
8|C|Does Crown copyright mean the Crown owns your name? Register Office guidance limits it to the certificate's layout.
8|C|Some hold that the Cestui Que Vie Act 1666 declares everyone lost at sea; its text covers absentees on whose lives land depends.
8|D|A UK birth certificate carries the printed warning that it is not evidence of identity.
8|R|"Person" comes from Latin persona, an actor's mask, dictionaries record.
8|R|Dictionaries trace "mortgage" to the Old French for "dead pledge".
8|R|"Credit" comes from the Latin credere, to believe, dictionaries record. What are you asked to believe?
8|R|"Bank" traces to a moneychanger's bench, and "bankrupt" to a broken bench, dictionaries record.
8|R|Dictionaries trace "register" to Latin regesta, "things recorded", and call regere, "to rule", unrelated.
8|R|"Understand" comes from Old English for "stand between", one dictionary records.
"""#
}
