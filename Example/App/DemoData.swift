import SwiftUI

// The example's bundled demo content. Every destination, album, artist and traveler here is
// fictional, and every image is an illustration drawn by Example/Tools/draw_art.py.

struct Fact: Hashable {
    let label: String
    let value: String
    let systemImage: String
}

struct Highlight: Hashable {
    let title: String
    let detail: String
    let systemImage: String
}

struct Destination: Identifiable, Hashable {
    let id: String
    let name: String
    let region: String
    let imageName: String
    let tagline: String
    let about: String
    let facts: [Fact]
    let highlights: [Highlight]
    let itinerary: [String]
    let tips: [String]

    static let all: [Destination] = [.aurelia, .velan, .sorrel, .kestrel]

    static let aurelia = Destination(
        id: "aurelia",
        name: "Aurelia Coast",
        region: "Seaside · Fictional",
        imageName: "aurelia-coast",
        tagline: "Cliff paths, warm water and long golden evenings.",
        about: "A made-up stretch of coastline for this demo: chalk cliffs that glow pink at sunset, a footpath that links six small coves, and a harbor town where the fishing boats come in just after dawn. Walk the cliffs in the morning, swim in the afternoon and watch the sun drop into the sea from the headland.",
        facts: [
            Fact(label: "Best season", value: "May – Sep", systemImage: "sun.max.fill"),
            Fact(label: "Cliff path", value: "18 km", systemImage: "figure.hiking"),
            Fact(label: "Ideal stay", value: "4 days", systemImage: "calendar"),
        ],
        highlights: [
            Highlight(title: "Six Coves Walk", detail: "A full-day loop over the clifftops with a swim stop at every cove.", systemImage: "figure.hiking"),
            Highlight(title: "Harbor at dawn", detail: "Watch the boats unload, then breakfast at the quay.", systemImage: "sunrise.fill"),
            Highlight(title: "Sea kayaking", detail: "Paddle under the arches when the water is calm.", systemImage: "water.waves"),
            Highlight(title: "Headland sunset", detail: "The best view on the coast, ten minutes from town.", systemImage: "sunset.fill"),
        ],
        itinerary: [
            "Arrive, settle in and walk to the headland for sunset.",
            "The Six Coves Walk, with a picnic on the way.",
            "Kayak the arches in the morning, harbor town in the afternoon.",
            "A slow last swim before heading home.",
        ],
        tips: [
            "The cliff path is exposed: carry water and start early in summer.",
            "Tide tables are posted at the harbor; two coves are cut off at high tide.",
        ]
    )

    static let velan = Destination(
        id: "velan",
        name: "Mount Velan",
        region: "Mountains · Fictional",
        imageName: "mount-velan",
        tagline: "Layered ridges, alpine huts and cold, clear mornings.",
        about: "An invented mountain range for this demo, where ridge after ridge fades into blue. A network of marked trails links four mountain huts, each a day's walk apart, and the summit ridge is a long but gentle climb in good weather.",
        facts: [
            Fact(label: "Best season", value: "Jul – Sep", systemImage: "snowflake"),
            Fact(label: "Summit", value: "3,120 m", systemImage: "mountain.2.fill"),
            Fact(label: "Ideal stay", value: "5 days", systemImage: "calendar"),
        ],
        highlights: [
            Highlight(title: "Hut to hut", detail: "Four huts, four days, one long loop around the range.", systemImage: "house.lodge.fill"),
            Highlight(title: "Summit ridge", detail: "Start before sunrise to see the valleys fill with mist.", systemImage: "sunrise.fill"),
            Highlight(title: "Glacier lake", detail: "A milky blue lake under the north face.", systemImage: "drop.fill"),
            Highlight(title: "Stargazing", detail: "No town lights for miles; bring a warm layer.", systemImage: "sparkles"),
        ],
        itinerary: [
            "Train to the valley and an easy walk to the first hut.",
            "Over the pass to the glacier lake.",
            "Summit day: leave at four, back by lunch.",
            "Ridge traverse to the last hut.",
            "Down through the larch forest to the valley.",
        ],
        tips: [
            "Huts must be booked ahead in August.",
            "Weather changes fast above 2,500 m; turn back early rather than late.",
        ]
    )

    static let sorrel = Destination(
        id: "sorrel",
        name: "Lake Sorrel",
        region: "Lakes · Fictional",
        imageName: "lake-sorrel",
        tagline: "Still water, pine forests and a cabin on the shore.",
        about: "A fictional forest lake for this demo, so still in the morning that the pines on the far shore are reflected tree for tree. Rent a canoe, follow the shoreline trail or just sit on the jetty with a book.",
        facts: [
            Fact(label: "Best season", value: "Jun – Sep", systemImage: "leaf.fill"),
            Fact(label: "Shoreline", value: "24 km", systemImage: "point.topleft.down.to.point.bottomright.curvepath.fill"),
            Fact(label: "Ideal stay", value: "3 days", systemImage: "calendar"),
        ],
        highlights: [
            Highlight(title: "Canoe at sunrise", detail: "The water is glassy until about nine.", systemImage: "sunrise.fill"),
            Highlight(title: "Shoreline trail", detail: "A flat loop through the pines with three beaches.", systemImage: "figure.walk"),
            Highlight(title: "Island picnic", detail: "Paddle to the small island in the middle of the lake.", systemImage: "basket.fill"),
            Highlight(title: "Sauna and swim", detail: "The lakeside sauna is heated every evening.", systemImage: "flame.fill"),
        ],
        itinerary: [
            "Arrive, pick up a canoe and paddle to the island.",
            "Walk the shoreline trail, sauna in the evening.",
            "One more sunrise on the water before you leave.",
        ],
        tips: [
            "Bring insect repellent for the evenings in June.",
            "Canoes can be rented at the jetty from 7 am.",
        ]
    )

    static let kestrel = Destination(
        id: "kestrel",
        name: "Kestrel Dunes",
        region: "Desert · Fictional",
        imageName: "kestrel-dunes",
        tagline: "Rolling sand, silent nights and enormous skies.",
        about: "A made-up sea of dunes for this demo, where the sand changes color with the light: pale gold at noon, deep orange at sunset. Ride out to a camp in the dunes, climb the tallest crest for sunrise and spend the night under the stars.",
        facts: [
            Fact(label: "Best season", value: "Oct – Mar", systemImage: "thermometer.sun.fill"),
            Fact(label: "Tallest dune", value: "180 m", systemImage: "arrow.up.right"),
            Fact(label: "Ideal stay", value: "2 nights", systemImage: "moon.stars.fill"),
        ],
        highlights: [
            Highlight(title: "Sunrise climb", detail: "Climb the big crest in the dark and watch the light arrive.", systemImage: "sunrise.fill"),
            Highlight(title: "Dune camp", detail: "Tents, a fire and a sky full of stars.", systemImage: "tent.fill"),
            Highlight(title: "Sandboarding", detail: "Steep, soft slopes behind the camp.", systemImage: "figure.snowboarding"),
            Highlight(title: "Oasis town", detail: "Date palms, a spring and a busy evening market.", systemImage: "leaf.fill"),
        ],
        itinerary: [
            "Drive to the oasis town and ride out to camp at sunset.",
            "Sunrise climb, sandboarding, a lazy afternoon in the shade.",
            "Back to town for the market before you leave.",
        ],
        tips: [
            "Nights are cold in winter; pack a fleece.",
            "Carry more water than you think you need.",
        ]
    )
}

struct Track: Identifiable, Hashable {
    let id: Int
    let title: String
    let duration: String
}

struct Album: Identifiable, Hashable {
    let id: String
    let title: String
    let artist: String
    let year: String
    let imageName: String
    let accent: Color
    let blurb: String
    let tracks: [Track]

    static let all: [Album] = [.coastline, .nightTrain]

    static let coastline = Album(
        id: "coastline",
        title: "Coastline Tapes",
        artist: "Marlow & the Drift",
        year: "Demo album",
        imageName: "album-coastline-tapes",
        accent: Color(red: 0.95, green: 0.52, blue: 0.51),
        blurb: "A fictional road trip record for this demo: warm guitars for long drives along the sea.",
        tracks: [
            Track(id: 1, title: "Salt on the Windshield", duration: "3:42"),
            Track(id: 2, title: "Six Coves", duration: "4:05"),
            Track(id: 3, title: "Harbor Lights", duration: "3:18"),
            Track(id: 4, title: "Low Tide Radio", duration: "4:27"),
            Track(id: 5, title: "Postcard Weather", duration: "2:56"),
            Track(id: 6, title: "The Long Way Round", duration: "5:11"),
            Track(id: 7, title: "Sunset Headland", duration: "3:34"),
            Track(id: 8, title: "Driving Home Slow", duration: "4:48"),
        ]
    )

    static let nightTrain = Album(
        id: "night-train",
        title: "Night Train Postcards",
        artist: "Ivo Lund Trio",
        year: "Demo album",
        imageName: "album-night-train",
        accent: Color(red: 0.62, green: 0.55, blue: 0.95),
        blurb: "A fictional late-night jazz record for this demo, for sleeper trains and quiet stations.",
        tracks: [
            Track(id: 1, title: "Platform Nine", duration: "4:12"),
            Track(id: 2, title: "Sleeper Car", duration: "5:03"),
            Track(id: 3, title: "Border Crossing at 2 am", duration: "3:47"),
            Track(id: 4, title: "Moon over the Valley", duration: "6:20"),
            Track(id: 5, title: "Dining Car Waltz", duration: "3:29"),
            Track(id: 6, title: "First Light, Last Stop", duration: "4:55"),
        ]
    )
}

struct Traveler {
    let name: String
    let initials: String
    let handle: String
    let bio: String
    let stats: [(label: String, value: String)]

    static let demo = Traveler(
        name: "Robin Hale",
        initials: "RH",
        handle: "Demo profile",
        bio: "Slow traveler, early riser, collector of cliff paths and mountain huts. (A fictional profile for this demo.)",
        stats: [("Trips", "12"), ("Saved", "4"), ("Photos", "318")]
    )
}
