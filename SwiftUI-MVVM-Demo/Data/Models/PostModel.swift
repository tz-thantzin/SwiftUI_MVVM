//
//  PostModel.swift
//  SwiftUI-MVVM-Demo
//
//  Created by Thant Zin on 2025/10/28.
//

import Foundation

// Matches JSONPlaceholder /posts
struct PostModel: Identifiable, Decodable {
    let userId: Int
    let id: Int
    let title: String 
    let body: String
}
