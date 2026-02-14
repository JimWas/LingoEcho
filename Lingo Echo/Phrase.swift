//
//  Phrase.swift
//  Lingo Echo
//
//  Created by Jim Washkau on 2/14/26.
//

import Foundation

enum Language: String, CaseIterable, Identifiable, Codable {
    case english = "en"
    case korean = "ko"
    case japanese = "ja"
    case spanish = "es"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .english: return "English"
        case .korean: return "Korean"
        case .japanese: return "Japanese"
        case .spanish: return "Spanish"
        }
    }

    var code: String { rawValue }

    var speechLocale: String {
        switch self {
        case .english:
            return "en-US"
        case .korean:
            return "ko-KR"
        case .japanese:
            return "ja-JP"
        case .spanish:
            return "es-ES"
        }
    }
}

enum PhraseCategory: String, CaseIterable, Identifiable, Codable {
    case greetings = "Greetings"
    case dining = "Dining"
    case emergencies = "Emergencies"
    case travel = "Travel"
    case medical = "Medical"
    case transportation = "Transportation"
    case business = "Business"

    var id: String { rawValue }

    var isPremium: Bool {
        switch self {
        case .greetings, .dining, .emergencies:
            return false
        case .travel, .medical, .transportation, .business:
            return true
        }
    }
}

struct Phrase: Identifiable, Codable {
    let id: String
    let english: String
    let translations: [String: String]
    let phonetics: [String: String]
    let category: PhraseCategory

    func translation(for language: Language) -> String {
        if language == .english { return english }
        return translations[language.code] ?? english
    }

    func phonetic(for language: Language) -> String? {
        phonetics[language.code]
    }

    static let fallback: [Phrase] = [
        Phrase(
            id: "hello",
            english: "Hello",
            translations: ["es": "Hola", "ja": "こんにちは", "ko": "안녕하세요"],
            phonetics: ["es": "OH-lah", "ja": "kon-nee-chee-wah", "ko": "ahn-nyung-hah-seh-yo"],
            category: .greetings
        ),
        Phrase(
            id: "goodbye",
            english: "Goodbye",
            translations: ["es": "Adiós", "ja": "さようなら", "ko": "안녕히 가세요"],
            phonetics: ["es": "ah-DYOHS", "ja": "sah-yoh-nah-rah", "ko": "ahn-nyung-hee kah-seh-yo"],
            category: .greetings
        ),
        Phrase(
            id: "thanks",
            english: "Thank you.",
            translations: ["es": "Gracias.", "ja": "ありがとうございます。", "ko": "감사합니다."],
            phonetics: ["es": "GRAH-syahs", "ja": "ah-ree-gah-toh goh-zai-mas", "ko": "gahm-sah-ham-nee-dah"],
            category: .greetings
        ),
        Phrase(
            id: "table_for_two",
            english: "A table for two, please.",
            translations: ["es": "Una mesa para dos, por favor.", "ja": "二人の席をお願いします。", "ko": "두 명 자리 부탁합니다."],
            phonetics: ["es": "OO-nah MEH-sah PAH-rah dos por fah-VOR", "ja": "futah-ree no se-kee oh oh-neh-gah-ee shee-mahs", "ko": "doo myung jah-ree boo-tak-ham-nee-dah"],
            category: .dining
        ),
        Phrase(
            id: "check_please",
            english: "Check, please.",
            translations: ["es": "La cuenta, por favor.", "ja": "お会計をお願いします。", "ko": "계산 부탁합니다."],
            phonetics: ["es": "lah KWEN-tah por fah-VOR", "ja": "oh-kai-kay oh oh-neh-gah-ee shee-mahs", "ko": "gyeh-sahn boo-tak-ham-nee-dah"],
            category: .dining
        ),
        Phrase(
            id: "what_cost",
            english: "What is the cost?",
            translations: ["es": "¿Cuánto cuesta?", "ja": "いくらですか？", "ko": "얼마예요?"],
            phonetics: ["es": "KWAN-toh KWEH-stah", "ja": "ee-koo-rah des-ka", "ko": "eol-ma-ye-yo"],
            category: .dining
        ),
        Phrase(
            id: "where_is_location",
            english: "Where is the ___?",
            translations: ["es": "¿Dónde está ___?", "ja": "___はどこですか？", "ko": "___는 어디예요?"],
            phonetics: ["es": "DON-deh es-TAH ___", "ja": "___ wa doh-koh des-ka", "ko": "___-neun uh-dee-ye-yo"],
            category: .emergencies
        ),
        Phrase(
            id: "need_help",
            english: "I need help.",
            translations: ["es": "Necesito ayuda.", "ja": "助けが必要です。", "ko": "도움이 필요해요."],
            phonetics: ["es": "neh-seh-SEE-toh ah-YOO-dah", "ja": "tah-skeh gah hee-choh dehs", "ko": "doh-woom-ee pee-ryoh-hae-yo"],
            category: .emergencies
        ),
        Phrase(
            id: "call_police",
            english: "Please call the police.",
            translations: ["es": "Por favor llame a la policía.", "ja": "警察を呼んでください。", "ko": "경찰을 불러주세요."],
            phonetics: ["es": "por fah-VOR YAH-meh ah lah poh-lee-SEE-ah", "ja": "keh-sah-tsu oh yohn-deh koo-dah-sai", "ko": "gyung-chahl-eul bool-luh-joo-seh-yo"],
            category: .emergencies
        ),
        Phrase(
            id: "travel_station",
            english: "Where is the train station?",
            translations: ["es": "¿Dónde está la estación de tren?", "ja": "駅はどこですか？", "ko": "기차역은 어디예요?"],
            phonetics: ["es": "DON-deh es-TAH lah es-tah-SYON deh tren", "ja": "eh-kee wa doh-koh des-ka", "ko": "gee-chah-yeok-eun uh-dee-ye-yo"],
            category: .travel
        ),
        Phrase(
            id: "travel_taxi",
            english: "I need a taxi.",
            translations: ["es": "Necesito un taxi.", "ja": "タクシーが必要です。", "ko": "택시가 필요해요."],
            phonetics: ["es": "neh-seh-SEE-toh oon TAK-see", "ja": "tahk-shee gah hee-choh dehs", "ko": "taek-shee-gah pee-ryoh-hae-yo"],
            category: .travel
        ),
        Phrase(
            id: "medical_doctor",
            english: "I need a doctor.",
            translations: ["es": "Necesito un médico.", "ja": "医者が必要です。", "ko": "의사가 필요해요."],
            phonetics: ["es": "neh-seh-SEE-toh oon MEH-dee-koh", "ja": "ee-shah gah hee-choh dehs", "ko": "ui-sah-gah pee-ryoh-hae-yo"],
            category: .medical
        ),
        Phrase(
            id: "medical_allergy",
            english: "I have an allergy.",
            translations: ["es": "Tengo una alergia.", "ja": "アレルギーがあります。", "ko": "알레르기가 있어요."],
            phonetics: ["es": "TEN-goh OO-nah ah-LEHR-hee-ah", "ja": "ah-reh-roh-gee gah ah-ree-mahs", "ko": "al-le-reu-gi-gah ee-seo-yo"],
            category: .medical
        ),
        Phrase(
            id: "transport_ticket",
            english: "One ticket, please.",
            translations: ["es": "Un boleto, por favor.", "ja": "切符を一枚ください。", "ko": "표 한 장 주세요."],
            phonetics: ["es": "oon boh-LEH-toh por fah-VOR", "ja": "kip-poo oh ee-my ah koo-dah-sai", "ko": "pyo han jang joo-seh-yo"],
            category: .transportation
        ),
        Phrase(
            id: "transport_bus_stop",
            english: "Where is the bus stop?",
            translations: ["es": "¿Dónde está la parada de autobús?", "ja": "バス停はどこですか？", "ko": "버스 정류장은 어디예요?"],
            phonetics: ["es": "DON-deh es-TAH lah pah-RAH-dah deh ow-toh-BOOS", "ja": "bah-soo-tey wa doh-koh des-ka", "ko": "beo-seu jeong-ryu-jang-eun uh-dee-ye-yo"],
            category: .transportation
        ),
        Phrase(
            id: "business_card",
            english: "Do you accept credit cards?",
            translations: ["es": "¿Aceptan tarjetas de crédito?", "ja": "クレジットカードは使えますか？", "ko": "신용카드 받나요?"],
            phonetics: ["es": "ah-sep-TAN tar-HEH-tas deh KREH-dee-toh", "ja": "koo-reh-jit-toh kah-doh wa tsu-kah-eh-mahs-ka", "ko": "shin-yong-kah-deu bat-na-yo"],
            category: .business
        ),
        Phrase(
            id: "business_reservation",
            english: "I have a reservation.",
            translations: ["es": "Tengo una reserva.", "ja": "予約があります。", "ko": "예약이 있어요."],
            phonetics: ["es": "TEN-goh OO-nah reh-SEHR-vah", "ja": "yoh-yah-koo gah ah-ree-mahs", "ko": "yeh-yak-ee ee-seo-yo"],
            category: .business
        )
    ]
}
