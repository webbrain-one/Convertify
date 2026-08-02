//
//  SpotifyPlaylistSearcher.swift
//  Convertify
//
//  Created by Hayden Hong on 1/26/19.
//  Copyright © 2019 Hayden Hong. All rights reserved.
//

import Alamofire
import Foundation
import SpotifyLogin
import SwiftyJSON

class SpotifyPlaylistSearcher: PlaylistSearcher {
    var serviceName: String = "Spotify"

    private let token: String?

    init(token: String?) {
        self.token = token
    }

    /// Add the playlist to Spotify
    ///
    /// - Parameters:
    ///   - trackList: list of tracks to add, [Song, Artist]
    ///   - playlistName: Name of the playlist
    ///   - completion: what to do with the link to the playlist after it's done
    func addPlaylist(trackList: [PlaylistTrack], playlistName: String, completion: @escaping (_ playlistLink: String?, _ failedTracks: [PlaylistTrack], Error?) -> Void) {
        // FIXME: This sure looks like the arrow anti-pattern to me

        // Get user ID
        getID(userToken: token ?? "") { id, error in
            if error == nil {
                // Create the playlist
                self.createSpotifyPlaylist(name: playlistName,
                                           userID: id ?? "",
                                           token: self.token ?? "") { playlistID, error in
                    if error == nil {
                        // Add tracks to that playlist
                        self.addTracksToPlaylist(trackList: trackList,
                                                 failedTracks: [],
                                                 playlistID: playlistID ?? "",
                                                 userID: id ?? "") { playlistLink, failedTracks, error in
                            if error == nil {
                                completion("https://open.spotify.com/playlist/\(playlistLink ?? "")", failedTracks, error)
                            } else {
                                // Something has gone wrong with adding the songs to the playlist
                                completion(nil, failedTracks, error)
                            }
                        }
                    } else {
                        // Something has gone wrong with creating the playlist
                        completion(nil, [], error)
                    }
                }
            } else {
                // Something has gone wrong with getting the user's ID
                completion(nil, [], error)
            }
        }
    }

    /// Gets ID of user
    ///
    /// - Parameters:
    ///   - userToken: user's token
    ///   - completion: what to do with user id
    private func getID(userToken: String, completion: @escaping (_ id: String?, Error?) -> Void) {
        let headers: HTTPHeaders = ["Authorization": "Bearer \(userToken)"]

        var urlComponents: URLComponents {
            var urlComponents = URLComponents()
            urlComponents.scheme = "https"
            urlComponents.host = "api.spotify.com"
            urlComponents.path = "/v1/me"
            return urlComponents
        }

        guard let url = urlComponents.url else {
            completion(nil, MusicSearcherErrors.invalidLinkFormatError)
            return
        }

        AF.request(url, headers: headers).validate().responseJSON { response in
            switch response.result {
            case .success: do {
                // Success in getting user ID
                let data = JSON(response.value!)
                let userID = data["id"].stringValue
                completion(userID, nil)
            }
            case let .failure(error): completion(nil, error)
            }
        }
    }

    /// Creates and adds an empty Spotify playlist in the user's account
    ///
    /// - Parameters:
    ///   - name: name of the playlist
    ///   - token: user's access token for the playlist
    ///   - username: user's username
    ///   - completion: what to do with the playlist's link once it is created
    private func createSpotifyPlaylist(name: String, userID: String, token: String, completion: @escaping (_ id: String?, Error?) -> Void) {
        let parameters: Parameters = ["name": name,
                                      "description": "Created with Convertify for iOS",
                                      "public": false]

        let headers: HTTPHeaders = ["Authorization": "Bearer \(token)"]
        var urlComponents: URLComponents {
            var urlComponents = URLComponents()
            urlComponents.scheme = "https"
            urlComponents.host = "api.spotify.com"
            urlComponents.path = "/v1/users/\(userID)/playlists/"
            return urlComponents
        }

        guard let url = urlComponents.url else {
            completion(nil, MusicSearcherErrors.invalidLinkFormatError)
            return
        }

        AF.request(url, method: .post, parameters: parameters, encoding: JSONEncoding.default, headers: headers)
            .validate()
            .responseJSON { response in
                switch response.result {
                case .success: do {
                    // Successfully added playlist, use ID
                    let data = JSON(response.value!)
                    completion(data["id"].stringValue, nil)
                }
                case let .failure(error): completion(nil, error)
                }
            }
    }

    /// Adds tracks to a Spotify user's playlist
    ///
    /// - Parameters:
    ///   - trackList: list of tracks to add [Name: Artist]
    ///   - playlist: playlist's url
    ///   - completion: what to do with the playlist once adding tracks is done
    private func addTracksToPlaylist(trackList: [PlaylistTrack], failedTracks: [PlaylistTrack], playlistID: String, userID: String, completion: @escaping (String?, [PlaylistTrack], Error?) -> Void) {
        if trackList.isEmpty {
            completion(playlistID, [], nil)
        } else {
            var tempTrackList = trackList
            let track = tempTrackList.remove(at: 0)

            // Get the Spotify's track ID
            SpotifySearcher(token: token ?? "")
                .search(name: "\(track.trackName) \(track.artistName)", type: "track") { trackLink, error in
                    if error == nil {
                        // Create a request for adding the track ID to the playlist
                        let trackID = String(trackLink!.split(separator: "/").last!)

                        let headers: HTTPHeaders = ["Authorization": "Bearer \(self.token ?? "")"]
                        let parameters: Parameters = ["uris": ["spotify:track:\(trackID)"]]

                        var urlComponents: URLComponents {
                            var urlComponents = URLComponents()
                            urlComponents.scheme = "https"
                            urlComponents.host = "api.spotify.com"
                            urlComponents.path = "/v1/playlists/\(playlistID)/tracks"
                            return urlComponents
                        }

                        guard let url = urlComponents.url else {
                            completion(nil, [], MusicSearcherErrors.invalidLinkFormatError)
                            return
                        }

                        AF.request(url, method: .post, parameters: parameters, encoding: JSONEncoding.default, headers: headers).validate().responseJSON { response in
                            switch response.result {
                            case .success: do {
                                // Recursively add the rest of the tracks to the playlist
                                self.addTracksToPlaylist(trackList: tempTrackList, failedTracks: failedTracks, playlistID: playlistID, userID: userID) { playlistID, failedTracks, error in
                                    if error == nil {
                                        completion(playlistID, failedTracks, nil)
                                    } else {
                                        completion(nil, failedTracks, error)
                                    }
                                }
                            }
                            case let .failure(error): completion(nil, failedTracks, error)
                            }
                        }
                    } else {
                        // Handle when a song isn't found (just keep searching)
                        var failedTracks = failedTracks
                        failedTracks.append(PlaylistTrack(trackName: track.trackName, artistName: track.artistName, trackURL: nil, albumArt: nil))
                        self.addTracksToPlaylist(trackList: tempTrackList, failedTracks: failedTracks, playlistID: playlistID, userID: userID) { playlistID, failedTracks, error in
                            completion(playlistID, failedTracks, error)
                        }
                    }
                }
        }
    }

    /// Gets the track list for the shared playlist
    ///
    /// - Parameters:
    ///   - link: link to the playlist
    ///   - completion: function to handle the playlist
    func getTrackList(link: String, completion: @escaping (_ trackList: [PlaylistTrack]?, _ playlistName: String?, Error?) -> Void) {
        let playlistID = getPlaylistID(link: link)

        SpotifySearcher.login { token, error in
            if error != nil {
                completion(nil, nil, error)
            } else {
                let headers: HTTPHeaders = ["Authorization": "Bearer \(token!)"]
                let tracksURL = "https://api.spotify.com/v1/playlists/\(playlistID)/tracks"

                self.fetchAllTracks(url: tracksURL, headers: headers, accumulated: []) { trackList, error in
                    if error != nil {
                        completion(nil, nil, error)
                        return
                    }

                    var urlComponents = URLComponents()
                    urlComponents.scheme = "https"
                    urlComponents.host = "api.spotify.com"
                    urlComponents.path = "/v1/playlists/\(playlistID)"

                    guard let playlistURL = urlComponents.url else {
                        completion(nil, nil, MusicSearcherErrors.invalidLinkFormatError)
                        return
                    }

                    AF.request(playlistURL, method: .get, headers: headers)
                        .validate()
                        .responseJSON { response in
                            switch response.result {
                            case .success:
                                let playlistData = JSON(response.value!)
                                let playlistName = playlistData["name"].stringValue
                                completion(trackList, playlistName, nil)
                            case .failure:
                                completion(trackList, nil, nil)
                            }
                        }
                }
            }
        }
    }

    private func fetchAllTracks(url: String, headers: HTTPHeaders, accumulated: [PlaylistTrack], completion: @escaping ([PlaylistTrack]?, Error?) -> Void) {
        AF.request(url, headers: headers)
            .validate()
            .responseJSON { response in
                switch response.result {
                case .success:
                    let data = JSON(response.value!)
                    let nextURL = data["next"].string
                    var tracks = accumulated

                    if let items = data["items"].array {
                        for track in items {
                            let trackObj = track["track"]
                            if trackObj.exists() {
                                let trackName = trackObj["name"].stringValue
                                let artistName = trackObj["artists"][0]["name"].stringValue
                                let trackURL = trackObj["external_urls"]["spotify"].stringValue
                                let albumArtURL = trackObj["album"]["images"][0]["url"].stringValue
                                tracks.append(PlaylistTrack(trackName: trackName, artistName: artistName, trackURL: trackURL, albumArt: albumArtURL))
                            }
                        }
                    }

                    if let nextURL = nextURL {
                        self.fetchAllTracks(url: nextURL, headers: headers, accumulated: tracks) { finalTracks, error in
                            completion(finalTracks, error)
                        }
                    } else {
                        completion(tracks, nil)
                    }
                case .failure(let error):
                    completion(nil, error)
                }
            }
    }

    /// Parses the playlist ID from the link
    ///
    /// - Parameter link: URL for Spotify playlist
    private func getPlaylistID(link: String) -> String {
        return String(link.components(separatedBy: "/playlist/")[1].split(separator: "?")[0])
    }
}
