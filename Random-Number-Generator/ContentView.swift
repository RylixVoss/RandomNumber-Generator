import SwiftUI

import Security

import UIKit

import Darwin

struct ContentView: View {
    
    @State private var randomBits = "No random number has been generated yet / 尚未生成随机数"
    @State private var showCopiedAlert = false
    
    var body: some View {
        
        VStack {
            
            Image(systemName: "pizza.slice.fill")
                .imageScale(.large)
                .foregroundColor(.accentColor)
            
            Text("Offline high quality random number generator /  离线高质量随机数生成器\n")
            
            VStack {
                GroupBox(label:  Text("result / 结果：\n")) {
                    Text(randomBits)
                        .font(.system(size: 16, design: .monospaced))
                }
                
                Button("generate / 生成", systemImage: "plus.circle") {
                    var bytes = [UInt8](repeating: 0, count:32)
                    let status = SecRandomCopyBytes(
                        kSecRandomDefault,
                        bytes.count,
                        &bytes
                    )
                    if status == errSecSuccess {
                        let binary = bytes.map { byte in
                            let bits = String(byte, radix: 2)
                            return String(repeating: "0", count: 8 - bits.count) + bits
                        }.joined()
                        bytes.withUnsafeMutableBytes { buffer in
                            if let address = buffer.baseAddress {
                                _ = memset_s(address, buffer.count, 0, buffer.count)
                            }
                        }
                        randomBits = binary
                    } else {
                    }
                }
                Button("copy / 复制",systemImage: "checkmark.circle") {
                    UIPasteboard.general.string = randomBits
                    showCopiedAlert = true
                }.alert("success / 成功", isPresented: $showCopiedAlert) {
                    Button("Sure / 确定", role: .cancel) {
                    }
                } message: {
                    Text("Random data copied to clipboard / 随机数据已复制到剪贴板。")
                }.disabled(randomBits.count != 256)
                
                Button("Clear results / 清除结果", systemImage: "multiply.circle") {
                    let currentResult = randomBits
                    if UIPasteboard.general.string == currentResult {
                        UIPasteboard.general.items = []
                    }
                    randomBits = ""
                }
            }
        }
    }
}
