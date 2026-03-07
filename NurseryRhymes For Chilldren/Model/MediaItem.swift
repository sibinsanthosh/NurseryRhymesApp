//
//  MediaItem.swift
//  NurseryRhymes For Chilldren
//
//  Created by Sibin on 31/12/25.
//

import Foundation
import UIKit

enum MediaType {
    case audio
    case video
}

struct MediaItem {
    let id: Int
    let title: String
    let thumbnail: String
    let fileName: String
    let type: MediaType
}

struct GameItem {
    let id: Int
    let title: String
    let thumbnail: String
    let type: String // e.g., "ColorMatch", "SoundQuiz", etc.
}

struct AudioMedia: Identifiable {
    let id: Int
    let fileName: String
    let category: Int
    let title: String
    let thumbnail: String
    let thumbnailRound: String
}

struct VideoMedia: Identifiable {
    let id: Int
    let fileName: String
    let url: URL?
    let category: Int
    let title: String
    let thumbnail: String?
}
