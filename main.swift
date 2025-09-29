//
//  main.swift
//  hw1
//
//  Created by Армен Оганесян on 28.09.2025.
//

import Foundation

// Настройки игры
let playersCount = 3
let boardSize = 25

var playerPositions: [Int] = []
var snakes: [Int: Int] = [:]
var ladders: [Int: Int] = [:]
var currentPlayer = 0

func rollDice() -> Int {
    return Int.random(in: 1...6)
}

func isPositionFree(_ position: Int) -> Bool {
    if snakes[position] != nil {
        return false
    }
    if ladders[position] != nil {
        return false
    }
    return true
}

func generateSnakes() {
    let snakeCount = Int.random(in: 4...6)
    var generatedSnakes = 0
    
    while generatedSnakes < snakeCount {
        let start = Int.random(in: 10...boardSize - 1)
        let end = Int.random(in: 1...start - 3)
        
        if isPositionFree(start) && isPositionFree(end) {
            snakes[start] = end
            generatedSnakes += 1
        }
    }
}

func generateLadders() {
    let ladderCount = Int.random(in: 4...6)
    var generatedLadders = 0
    
    while generatedLadders < ladderCount {
        let start = Int.random(in: 1...boardSize - 8)
        let end = Int.random(in: start + 3...boardSize)
        
        if isPositionFree(start) && isPositionFree(end) {
            ladders[start] = end
            generatedLadders += 1
        }
    }
}

func generateBoard() {
    playerPositions = Array(repeating: 1, count: playersCount)
    
    snakes.removeAll()
    ladders.removeAll()
    
    generateSnakes()
    generateLadders()
}

func displayGameState() {
    print("\n=== ТЕКУЩЕЕ СОСТОЯНИЕ ИГРЫ ===")
    
    // Показываем позиции игроков
    for i in 0..<playersCount {
        print("Игрок \(i + 1) на позиции: \(playerPositions[i])")
    }
    
    print("Сейчас ходит: Игрок \(currentPlayer + 1)")
    print("==============================\n")
}

func getPlayersOnPosition(_ position: Int) -> [Int] {
    var players: [Int] = []
    for i in 0..<playersCount {
        if playerPositions[i] == position {
            players.append(i + 1)
        }
    }
    return players
}

func formatCell(position: Int) -> String {
    var cell = "["
    
    let playersOnCell = getPlayersOnPosition(position)
    
    if !playersOnCell.isEmpty {
        var playersString = "P"
        for player in playersOnCell {
            playersString += String(player)
        }
        cell += playersString
    }
    
    else if let ladderEnd = ladders[position] {
        cell += "L↑\(ladderEnd)"
    }
    
    else if let snakeEnd = snakes[position] {
        cell += "S↓\(snakeEnd)"
    }
    
    else {
        cell += "\(position)"
    }
    
    var spacesToAdd = 6 - cell.count
    while spacesToAdd > 0 {
        cell += " "
        spacesToAdd -= 1
    }
    
    cell += "]"
    return cell
}

func displayBoard() {
    print("\n=== ИГРОВОЕ ПОЛЕ 5x5 ===")
    
    var row = 4
    while row >= 0 {
        var rowString = ""
        var col: Int
        
        if row % 2 == 0 {
            col = 4
            while col >= 0 {
                let position = row * 5 + col + 1
                rowString += formatCell(position: position)
                col -= 1
            }
        } else {
            col = 0
            while col < 5 {
                let position = row * 5 + col + 1
                rowString += formatCell(position: position)
                col += 1
            }
        }
        
        print(rowString)
        row -= 1
    }
    print("=======================\n")
}

func makeMove() -> Bool {
    let playerIndex = currentPlayer
    let diceRoll = rollDice()
    
    print("Игрок \(playerIndex + 1) бросает кубик... Выпало: \(diceRoll)")
    
    var newPosition = playerPositions[playerIndex] + diceRoll
    
    if newPosition > boardSize {
        print("Игрок \(playerIndex + 1) не может двигаться - слишком большой бросок!")
        currentPlayer = (currentPlayer + 1) % playersCount
        return false
    }
    
    playerPositions[playerIndex] = newPosition
    print("Игрок \(playerIndex + 1) перемещается на позицию \(newPosition)")
    
    if let ladderEnd = ladders[newPosition] {
        playerPositions[playerIndex] = ladderEnd
        print("Лестница! Игрок \(playerIndex + 1) поднимается на позицию \(ladderEnd)")
    }
    
    if let snakeEnd = snakes[newPosition] {
        playerPositions[playerIndex] = snakeEnd
        print("Змея! Игрок \(playerIndex + 1) скатывается на позицию \(snakeEnd)")
    }
    
    if playerPositions[playerIndex] == boardSize {
        print("\nИгрок \(playerIndex + 1) победил!")
        return true
    }
    
    currentPlayer = (currentPlayer + 1) % playersCount
    return false
}

func sortDictionaryByKeys(_ dict: [Int: Int]) -> [(key: Int, value: Int)] {
    var sortedArray: [(key: Int, value: Int)] = []
    var keys = Array(dict.keys)
    
    var i = 0
    while i < keys.count - 1 {
        var j = 0
        while j < keys.count - i - 1 {
            if keys[j] > keys[j + 1] {
                let temp = keys[j]
                keys[j] = keys[j + 1]
                keys[j + 1] = temp
            }
            j += 1
        }
        i += 1
    }
    
    for key in keys {
        if let value = dict[key] {
            sortedArray.append((key: key, value: value))
        }
    }
    
    return sortedArray
}

func displayBoardInfo() {
    print("=== ИНФОРМАЦИЯ О ПОЛЕ ===")
    print("Размер поля: \(boardSize) клеток (5x5)")
    
    print("\nЛестницы:")
    let sortedLadders = sortDictionaryByKeys(ladders)
    for item in sortedLadders {
        print("  \(item.key) -> \(item.value)")
    }
    
    print("\nЗмеи:")
    let sortedSnakes = sortDictionaryByKeys(snakes)
    for item in sortedSnakes {
        print("  \(item.key) -> \(item.value)")
    }
    print("=======================\n")
}

func printSeparator() {
    var line = ""
    var count = 0
    while count < 50 {
        line += "-"
        count += 1
    }
    print("\n" + line + "\n")
}

func playGame() {
    print("Добро пожаловать в игру 'Змеи и Лестницы'!")
    print("Количество игроков: \(playersCount)")
    print("Размер поля: \(boardSize) клеток")
    
    generateBoard()
    
    displayBoardInfo()
    
    var gameOver = false
    var round = 1
    
    while !gameOver {
        print("=== РАУНД \(round) ===")
        displayGameState()
        displayBoard()
        
        print("Нажмите Enter для броска кубика...")
        _ = readLine()
        
        gameOver = makeMove()
        round += 1
        
        printSeparator()
    }
    
    displayBoard()
    print("\nИгра завершена!")
}

playGame()
