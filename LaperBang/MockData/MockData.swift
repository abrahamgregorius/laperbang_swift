import CoreLocation
import Foundation

/// In-memory seed catalog matching the mockups so every screen is populated on first run.
enum MockData {

    // MARK: - Anchors

    static let userCoordinate = CLLocationCoordinate2D(latitude: -6.2460, longitude: 106.7990)

    // MARK: - User

    static let defaultUser = UserProfile(name: "Axel Sanjiro", email: "axel@binus.ac.id")

    // MARK: - Jastipper

    static let shadowMilk = Jastipper(id: "jastipper-shadow-milk", name: "Shadow Milk", deliveries: "100+ Mengantar")

    // MARK: - Vendors

    static let cilokIpin = Vendor(
        id: "vendor-cilok-ipin",
        name: "Cilok Ipin",
        categories: ["Cilok", "Cimol"],
        address: "Jl. Kebayoran lama RT.01/…",
        distanceMeters: 100,
        rating: 4.7,
        ratingCount: 200,
        likes: 100,
        startPrice: 10_000,
        isOpen: true,
        coordinate: CLLocationCoordinate2D(latitude: -6.2455, longitude: 106.7998),
        vendorDescription: "Cilok kenyel dengan aneka isian, tersedia saus pedas manis dan kacang. Cilok Ipin sudah jalan sejak 2019 dan selalu mangkal sore hari di dekat taman.",
        pin: .makanan
    )

    /// Closed twin of Cilok Ipin used to reach the "Vendor Tidak Aktif" (C4) state.
    static let cilokIpinClosed = Vendor(
        id: "vendor-cilok-ipin-closed",
        name: "Cilok Ipin",
        categories: ["Cilok", "Cimol"],
        address: "Jl. Kebayoran Lama · 100 m",
        distanceMeters: 100,
        rating: 4.7,
        ratingCount: 200,
        likes: 100,
        startPrice: 10_000,
        isOpen: false,
        coordinate: CLLocationCoordinate2D(latitude: -6.2468, longitude: 106.7995),
        vendorDescription: "Cilok kenyel dengan aneka isian, tersedia saus pedas manis dan kacang.",
        pin: .makanan
    )

    static let cimolBojot = Vendor(
        id: "vendor-cimol-bojot",
        name: "Cimol Bojot AA",
        categories: ["Cimol", "Cilok"],
        address: "Jl. Citayam Raya No. 12",
        distanceMeters: 100,
        rating: 4.5,
        ratingCount: 120,
        likes: 80,
        startPrice: 5_000,
        isOpen: true,
        coordinate: CLLocationCoordinate2D(latitude: -6.2452, longitude: 106.7985),
        vendorDescription: "Cimol kenyal Legendaris Bojot AA, disajikan hangat dengan bumbu pedas manis.",
        pin: .makanan
    )

    static let somayHoki = Vendor(
        id: "vendor-somay-hoki",
        name: "Somay Hoki",
        categories: ["Somay", "Batagor"],
        address: "Jl. Kartinii RT.03/05",
        distanceMeters: 230,
        rating: 4.6,
        ratingCount: 150,
        likes: 90,
        startPrice: 8_000,
        isOpen: true,
        coordinate: CLLocationCoordinate2D(latitude: -6.2448, longitude: 106.7978),
        vendorDescription: "Somay dan batagor kuah Hoki, kuah kacang gurih cocok buat sore hujan.",
        pin: .makanan
    )

    static let esDogerMangUjang = Vendor(
        id: "vendor-es-doger-mang-ujang",
        name: "Es Doger Mang Ujang",
        categories: ["Minuman", "Es Doger"],
        address: "Jl. Stasiun Citayam No. 4",
        distanceMeters: 100,
        rating: 4.8,
        ratingCount: 300,
        likes: 210,
        startPrice: 10_000,
        isOpen: true,
        coordinate: CLLocationCoordinate2D(latitude: -6.2444, longitude: 106.8000),
        vendorDescription: "Es doger santan asli dengan cincau, tape, dan kelapa muda. Ngeri ngeri sedap!",
        pin: .minuman
    )

    static let kebabFarhan = Vendor(
        id: "vendor-kebab-farhan",
        name: "Kebab Farhan",
        categories: ["Kebab", "Fastfood"],
        address: "Jl. Raya Depok No. 88",
        distanceMeters: 230,
        rating: 4.4,
        ratingCount: 180,
        likes: 140,
        startPrice: 18_000,
        isOpen: true,
        coordinate: CLLocationCoordinate2D(latitude: -6.2455, longitude: 106.8010),
        vendorDescription: "Kebab daging sapi asap dengan saus risoles mayo favorit anak muda.",
        pin: .makanan
    )

    static let esTehPakKumis = Vendor(
        id: "vendor-es-teh-pak-kumis",
        name: "Es Teh Pak Kumis",
        categories: ["Minuman", "Es Teh"],
        address: "Jl. Pasar Baru No. 2",
        distanceMeters: 320,
        rating: 4.3,
        ratingCount: 90,
        likes: 60,
        startPrice: 3_000,
        isOpen: true,
        coordinate: CLLocationCoordinate2D(latitude: -6.2472, longitude: 106.8005),
        vendorDescription: "Es teh manis jumbo resep Pak Kumis, segar bikin adem.",
        pin: .minuman
    )

    static let allVendors: [Vendor] = [
        cilokIpin, cilokIpinClosed, cimolBojot, somayHoki, esDogerMangUjang, kebabFarhan, esTehPakKumis
    ]

    static let recommendedVendors: [Vendor] = [
        esDogerMangUjang, kebabFarhan, cilokIpin, somayHoki, cimolBojot, cilokIpinClosed
    ]

    // MARK: - Menu items

    static let cilokIpinMenu: [MenuItem] = [
        MenuItem(id: "menu-cilok-mozarela", vendorID: cilokIpin.id, name: "Cilok Mozarela", detail: "Pedas manis", price: 1_500, unit: "Pcs", inStock: true, category: "Makanan"),
        MenuItem(id: "menu-cilok-sosis", vendorID: cilokIpin.id, name: "Cilok Sosis", detail: "Pedas manis", price: 1_000, unit: "Pcs", inStock: true, category: "Makanan"),
        MenuItem(id: "menu-cilok-ikan", vendorID: cilokIpin.id, name: "Cilok Ikan", detail: "Pedas manis", price: 1_000, unit: "Pcs", inStock: false, category: "Makanan"),
        MenuItem(id: "menu-es-cincau-ipin", vendorID: cilokIpin.id, name: "Es Cincau Hijau", detail: "Manis segar", price: 2_000, unit: "Pcs", inStock: true, category: "Minuman")
    ]

    static let genericMenu: [MenuItem] = [
        MenuItem(id: "menu-es-doger-1", vendorID: esDogerMangUjang.id, name: "Es Doger Spesial", detail: "Santan, cincau, tape", price: 10_000, unit: "Porsi", inStock: true, category: "Minuman"),
        MenuItem(id: "menu-es-doger-2", vendorID: esDogerMangUjang.id, name: "Es Doger Original", detail: "Santan, kelapa muda", price: 8_000, unit: "Porsi", inStock: true, category: "Minuman"),
        MenuItem(id: "menu-kebab-1", vendorID: kebabFarhan.id, name: "Kebab Daging", detail: "Saus mayo pedas", price: 20_000, unit: "Porsi", inStock: true, category: "Makanan"),
        MenuItem(id: "menu-kebab-2", vendorID: kebabFarhan.id, name: "Kebab Ayam", detail: "Saus BBQ", price: 18_000, unit: "Porsi", inStock: false, category: "Makanan"),
        MenuItem(id: "menu-cimol-1", vendorID: cimolBojot.id, name: "Cimol Kuah", detail: "Pedas manis", price: 5_000, unit: "Porsi", inStock: true, category: "Makanan"),
        MenuItem(id: "menu-somay-1", vendorID: somayHoki.id, name: "Somay Kuah", detail: "Kuah kacang gurih", price: 8_000, unit: "Porsi", inStock: true, category: "Makanan"),
        MenuItem(id: "menu-somay-2", vendorID: somayHoki.id, name: "Batagor Goreng", detail: "Pedas manis", price: 10_000, unit: "Porsi", inStock: true, category: "Makanan")
    ]

    static let allMenu: [MenuItem] = cilokIpinMenu + genericMenu

    static func menu(for vendorID: String) -> [MenuItem] {
        allMenu.filter { $0.vendorID == vendorID }
    }

    // MARK: - Reviews

    static let cilokIpinReviews: [Review] = [
        Review(
            id: "review-1",
            author: "Hi Axel Sanjiro",
            text: "Ciloknya benerran enak kenyel dan tidak keras, kemarin saya beli rasa moza dan kejunya bisa di tarik sampai 2 meter",
            date: Date(timeIntervalSinceNow: -86_400 * 2)
        ),
        Review(
            id: "review-2",
            author: "Siti Rahma",
            text: "Saus pedas manisnya juara, sering jadi langganan sore.",
            date: Date(timeIntervalSinceNow: -86_400 * 5)
        )
    ]

    static func reviews(for vendorID: String) -> [Review] {
        vendorID == cilokIpin.id ? cilokIpinReviews : Array(cilokIpinReviews.prefix(1))
    }

    // MARK: - Orders

    static func seedOrders(now: Date = Date()) -> [Order] {
        let mozarela = CartItem(itemID: "menu-cilok-mozarela", name: "Cilok Mozarela", detail: "Pedas manis", price: 1_500, unit: "Pcs", quantity: 20)
        let sosis = CartItem(itemID: "menu-cilok-sosis", name: "Cilok Sosis", detail: "Pedas manis", price: 1_000, unit: "Pcs", quantity: 20)
        let esDoger = CartItem(itemID: "menu-es-doger-1", name: "Es Doger Spesial", detail: "Santan, cincau, tape", price: 10_000, unit: "Porsi", quantity: 1)
        let kebab = CartItem(itemID: "menu-kebab-1", name: "Kebab Daging", detail: "Saus mayo pedas", price: 20_000, unit: "Porsi", quantity: 2)
        let somay = CartItem(itemID: "menu-somay-1", name: "Somay Kuah", detail: "Kuah kacang gurih", price: 8_000, unit: "Porsi", quantity: 1)

        return [
            Order(id: "LB-9021", number: 9021, vendorID: cilokIpin.id, vendorName: cilokIpin.name,
                  items: [mozarela, sosis], status: .disiapkanPenjual,
                  placedAt: now.addingTimeInterval(-1_200), jastipper: shadowMilk),
            Order(id: "LB-8874", number: 8874, vendorID: esDogerMangUjang.id, vendorName: esDogerMangUjang.name,
                  items: [esDoger], status: .selesai,
                  placedAt: now.addingTimeInterval(-86_400 * 9), jastipper: shadowMilk, totalOverride: 16_000),
            Order(id: "LB-8810", number: 8810, vendorID: kebabFarhan.id, vendorName: kebabFarhan.name,
                  items: [kebab], status: .selesai,
                  placedAt: now.addingTimeInterval(-86_400 * 12), jastipper: shadowMilk, totalOverride: 42_000),
            Order(id: "LB-8702", number: 8702, vendorID: somayHoki.id, vendorName: somayHoki.name,
                  items: [somay], status: .dibatalkan,
                  placedAt: now.addingTimeInterval(-86_400 * 16), jastipper: shadowMilk, totalOverride: 0)
        ]
    }

    // MARK: - Chat

    static func seedChatThreads(now: Date = Date()) -> [ChatThread] {
        let vendorThread = ChatThread(
            id: "chat-cilok-ipin",
            name: "Cilok Ipin",
            role: .penjual(vendorID: cilokIpin.id),
            messages: [
                ChatMessage(id: "msg-1", text: "Halo kak, ada yang bisa dibantu?", isFromCustomer: false, time: now.addingTimeInterval(-600), isRead: true),
                ChatMessage(id: "msg-2", text: "Cilok mozarela ada?", isFromCustomer: true, time: now.addingTimeInterval(-560), isRead: true),
                ChatMessage(id: "msg-3", text: "Ada kak, mau berapa?", isFromCustomer: false, time: now.addingTimeInterval(-540), isRead: true)
            ],
            unreadCount: 0,
            orderRef: "LB-9021"
        )

        let alwan = ChatThread(
            id: "chat-alwan",
            name: "Alwan",
            role: .lainnya,
            messages: [
                ChatMessage(id: "msg-a1", text: "Halo, mau nanya soal lokasi jajan…", isFromCustomer: false, time: now.addingTimeInterval(-3_600), isRead: false)
            ],
            unreadCount: 1,
            orderRef: nil
        )

        let cs = ChatThread(
            id: "chat-cs",
            name: "Customer Service",
            role: .lainnya,
            messages: [
                ChatMessage(id: "msg-c1", text: "Baik kak, keluhan sudah kami terima.", isFromCustomer: false, time: now.addingTimeInterval(-86_400), isRead: true)
            ],
            unreadCount: 0,
            orderRef: nil
        )

        let siti = ChatThread(
            id: "chat-siti",
            name: "Siti Rahma",
            role: .lainnya,
            messages: [
                ChatMessage(id: "msg-s1", text: "Bang, masih mangkal di stasiun Citayam?", isFromCustomer: false, time: now.addingTimeInterval(-7_200), isRead: true)
            ],
            unreadCount: 0,
            orderRef: nil
        )

        return [vendorThread, alwan, cs, siti]
    }

    /// Auto-replies the mock vendor / contacts send back.
    static let autoReplies: [String] = [
        "Siap kak, sebentar ya!",
        "Oke kak, sedang jalan 🙏",
        "Siap, menuju lokasi ya kak."
    ]
}
