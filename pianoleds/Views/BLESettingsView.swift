import SwiftUI

struct BLESettingsView: View {
    @ObservedObject private var bleManager = BLEManager.shared
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // Status
                    VStack(spacing: 12) {
                        Image(systemName: bleManager.isConnected ? "checkmark.circle.fill" : "antenna.radiowaves.left.and.right")
                            .font(.system(size: 60))
                            .foregroundColor(bleManager.isConnected ? .green : .gray)
                        
                        Text(bleManager.statusMessage)
                            .font(.headline)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 20)
                    
                    if bleManager.isConnected {
                        // Connected state
                        VStack(spacing: 16) {
                            Text("LED Strip Connected")
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            
                            Button(action: {
                                bleManager.disconnect()
                            }) {
                                Text("Disconnect")
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(Color.red)
                                    .cornerRadius(25)
                            }
                            .padding(.horizontal)
                            
                            // Test LEDs button
                            Button(action: {
                                testLEDs()
                            }) {
                                Text("Test LEDs")
                                    .fontWeight(.semibold)
                                    .foregroundColor(.black)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(Color.white)
                                    .cornerRadius(25)
                            }
                            .padding(.horizontal)
                        }
                    } else {
                        // Not connected state
                        VStack(spacing: 16) {
                            if bleManager.isScanning {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .padding()
                                
                                Text("Scanning for devices...")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                            } else {
                                Button(action: {
                                    bleManager.startScanning()
                                }) {
                                    Text("Scan for LED Strip")
                                        .fontWeight(.semibold)
                                        .foregroundColor(.black)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 50)
                                        .background(Color.white)
                                        .cornerRadius(25)
                                }
                                .padding(.horizontal)
                            }
                            
                            // Discovered devices
                            if !bleManager.discoveredDevices.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("Available Devices")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                        .padding(.horizontal)
                                    
                                    ForEach(bleManager.discoveredDevices, id: \.identifier) { device in
                                        Button(action: {
                                            bleManager.connect(to: device)
                                        }) {
                                            HStack {
                                                Image(systemName: "antenna.radiowaves.left.and.right")
                                                    .foregroundColor(.blue)
                                                
                                                Text(device.name ?? "Unknown Device")
                                                    .foregroundColor(.white)
                                                
                                                Spacer()
                                                
                                                Image(systemName: "chevron.right")
                                                    .font(.caption)
                                                    .foregroundColor(.gray)
                                            }
                                            .padding()
                                            .background(Color.gray.opacity(0.2))
                                            .cornerRadius(12)
                                        }
                                        .padding(.horizontal)
                                    }
                                }
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Instructions
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Instructions")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            InstructionRow(number: "1", text: "Power on your LED strip")
                            InstructionRow(number: "2", text: "Make sure Bluetooth is enabled")
                            InstructionRow(number: "3", text: "Tap 'Scan for LED Strip'")
                            InstructionRow(number: "4", text: "Select your device from the list")
                        }
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(12)
                    .padding(.horizontal)
                }
            }
            .navigationTitle("LED Strip")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
    }
    
    private func testLEDs() {
        // Light up some keys in sequence
        DispatchQueue.main.async {
            for i in 0..<10 {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.2) {
                    bleManager.sendLEDCommand(ledIndex: i * 8, r: 255, g: 0, b: 0)
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.2 + 0.1) {
                    bleManager.turnOffLED(ledIndex: i * 8)
                }
            }
        }
    }
}

struct InstructionRow: View {
    let number: String
    let text: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.black)
                .frame(width: 24, height: 24)
                .background(Color.white)
                .clipShape(Circle())
            
            Text(text)
                .font(.subheadline)
                .foregroundColor(.gray)
        }
    }
}

#Preview {
    BLESettingsView()
}

