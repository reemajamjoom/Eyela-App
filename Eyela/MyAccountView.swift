//
//  MyAccountView.swift
//  Eyela
//
//  Created by Reema Jamjoom on 21/11/2024.
//
import SwiftUI

struct MyAccountView: View {
    @State private var items = [
        ("Sarah’s Mug", "mugImage"),
        ("Fluffy Stuffy", "stuffyImage"),
        ("Mom’s Purse", "purseImage"),
        ("Allen Key", "allenImage"),
        ("Cheesy B", "cheesyImage")
    ]
    
    @State private var editingIndex: Int? = nil // Keeps track of the item being edited
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("BackgroundColor")
                    .ignoresSafeArea()
                
                VStack(alignment: .leading) {
                    // Top Bar
                    HStack {
                        Image(systemName: "arrow.left")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 25, height: 25)
                            .foregroundColor(.red)
                            .onTapGesture {
                                // Add back navigation functionality
                            }
                        
                        Spacer()
                        
                        Text("My Account")
                            .font(.system(size: 24,design: .serif))
                            .fontWeight(.bold)
                            .foregroundColor(Color("BackgroundColor2")) // Define "TitleColor" in Assets
                        
                        Spacer()
                        
                        Image(systemName: "globe")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 25, height: 25)
                            .foregroundColor(.black)
                    }
                    .padding([.horizontal, .top], 15)
                    
                    // Subtitle
                    HStack {
                        Text("My Objects:")
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundColor(.black)
                        
                        Spacer()
                        
                        // Add (+) Button
                        PlusButton {
                            print("Add new object tapped!")
                        }
                        .frame(width: 50, height: 50)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    
                    // Object List
                    ScrollView {
                        VStack(spacing: 10) {
                            ForEach(items.indices, id: \.self) { index in
                                HStack(spacing: 15) {
                                    // Item Image
                                    Image(items[index].1)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 50, height: 50)
                                        .cornerRadius(10)
                                    
                                    // Editable Item Name
                                    if editingIndex == index {
                                        TextField("Enter new name", text: Binding(
                                            get: { items[index].0 },
                                            set: { items[index].0 = $0 }
                                        ))
                                        .textFieldStyle(RoundedBorderTextFieldStyle())
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundColor(.black)
                                    } else {
                                        Text(items[index].0)
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.black)
                                    }
                                    
                                    Spacer()
                                    
                                    // Edit Icon
                                    Image(systemName: editingIndex == index ? "checkmark" : "pencil")
                                        .foregroundColor(editingIndex == index ? .green : .gray)
                                        .onTapGesture {
                                            if editingIndex == index {
                                                // Stop editing
                                                editingIndex = nil
                                            } else {
                                                // Start editing
                                                editingIndex = index
                                            }
                                        }
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 15)
                                        .stroke(Color.gray, lineWidth: 1)
                                )
                                .padding(.horizontal, 20)
                            }
                        }
                    }
                    .padding(.top, 10)
                    
                    // Load More Button
                    Button(action: {
                        print("Load more tapped!")
                    }) {
                        Text("Load more")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.black)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(
                                RoundedRectangle(cornerRadius: 15)
                                    .fill(Color.gray.opacity(0.2))
                            )
                            .padding(.horizontal, 50)
                    }
                    .padding(.bottom, 20)
                }
            }
        }
    }
}


struct PlusButton: View {
    var action: () -> Void // Action to perform when the button is tapped

    var body: some View {
        ZStack {
            // Outer Shadow Circle
            Circle()
                .strokeBorder(Color.black, lineWidth: 2)
                .background(
                    Circle()
                        .stroke(Color.black, lineWidth: 1)
                        .fill(Color("ShadowColor")) // Custom yellow shadow color
                        .offset(x: 3, y: 3) // Shadow effect offset
                )
                .frame(width: 40, height: 40)

            // Inner Circle
            Circle()
                .fill(Color.white)
                .frame(width: 40, height: 40)
                .overlay(
                    Circle()
                        .stroke(Color.black, lineWidth: 1) // Border
                )

            // Plus Symbol
            Image(systemName: "plus")
                .foregroundColor(Color.black)
                .font(.system(size: 15, weight: .bold))
        }
        .onTapGesture {
            action()
        }
    }
}
