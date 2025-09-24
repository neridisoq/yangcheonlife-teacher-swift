// InitialSetupView.swift - 초기 설정 뷰 (교사용)
import SwiftUI

struct InitialSetupView: View {
    
    // MARK: - Binding
    @Binding var showInitialSetup: Bool
    
    // MARK: - State Properties
    @State private var currentStep = 0
    @State private var selectedTeacherId = 0
    @State private var notificationsEnabled = false
    @StateObject private var teacherService = TeacherService.shared
    
    // MARK: - Private Properties
    private let totalSteps = 3
    
    // MARK: - Body
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                // 진행 상태
                progressIndicator
                
                // 단계별 컨텐츠
                stepContent
                
                Spacer()
                
                // 하단 버튼들
                bottomButtons
            }
            .appPadding()
            .navigationTitle(NSLocalizedString(LocalizationKeys.initialSetup, comment: ""))
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    // MARK: - View Components
    
    /// 진행 상태 인디케이터
    private var progressIndicator: some View {
        VStack(spacing: 8) {
            HStack {
                ForEach(0..<totalSteps, id: \.self) { step in
                    Circle()
                        .fill(step <= currentStep ? Color.appPrimary : Color.gray.opacity(0.3))
                        .frame(width: 12, height: 12)
                    
                    if step < totalSteps - 1 {
                        Rectangle()
                            .fill(step < currentStep ? Color.appPrimary : Color.gray.opacity(0.3))
                            .frame(height: 2)
                    }
                }
            }
            
            Text("\(currentStep + 1) / \(totalSteps)")
                .captionStyle()
        }
    }
    
    /// 단계별 컨텐츠
    @ViewBuilder
    private var stepContent: some View {
        switch currentStep {
        case 0:
            welcomeStep
        case 1:
            teacherSelectionStep
        case 2:
            notificationStep
        default:
            EmptyView()
        }
    }
    
    /// 환영 단계
    private var welcomeStep: some View {
        VStack(spacing: 20) {
            Image(systemName: "graduationcap.fill")
                .font(.system(size: 80))
                .foregroundColor(.appPrimary)
            
            Text(NSLocalizedString(LocalizationKeys.welcomeMessage, comment: ""))
                .font(.title2)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            
            Text(NSLocalizedString(LocalizationKeys.setupDescription, comment: ""))
                .bodyStyle()
                .multilineTextAlignment(.center)
        }
    }
    
    /// 선생님 선택 단계
    private var teacherSelectionStep: some View {
        VStack(spacing: 30) {
            VStack(spacing: 8) {
                Text(NSLocalizedString(LocalizationKeys.selectTeacher, comment: ""))
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(NSLocalizedString(LocalizationKeys.teacherRequired, comment: ""))
                    .captionStyle()
            }
            
            VStack(spacing: 20) {
                if teacherService.isLoading {
                    ProgressView("선생님 목록을 불러오는 중...")
                        .frame(height: 120)
                } else if teacherService.teachers.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "wifi.exclamationmark")
                            .font(.system(size: 40))
                            .foregroundColor(.orange)
                        
                        Text("선생님 목록을 불러올 수 없습니다")
                            .font(.headline)
                        
                        Text("인터넷 연결을 확인해주세요")
                            .captionStyle()
                        
                        Button("다시 시도") {
                            Task {
                                await teacherService.loadTeachers()
                            }
                        }
                        .primaryButtonStyle()
                    }
                    .frame(height: 120)
                } else {
                    VStack(alignment: .leading) {
                        Text(NSLocalizedString(LocalizationKeys.teacherSelection, comment: ""))
                            .bodyStyle()
                        
                        Menu {
                            ForEach(teacherService.teachers, id: \.id) { teacher in
                                Button("\(teacher.id) \(teacher.name)T") {
                                    selectedTeacherId = teacher.id
                                }
                            }
                        } label: {
                            HStack {
                                Text(selectedTeacherId == 0 ? "선택해주세요" : {
                                    if let selectedTeacher = teacherService.teachers.first(where: { $0.id == selectedTeacherId }) {
                                        return "\(selectedTeacher.id) \(selectedTeacher.name)T"
                                    } else {
                                        return "선택해주세요"
                                    }
                                }())
                                    .foregroundColor(selectedTeacherId == 0 ? .secondary : .primary)
                                Spacer()
                                Image(systemName: "chevron.down")
                                    .foregroundColor(.secondary)
                                    .font(.caption)
                            }
                            .padding()
                            .background(Color(.systemGray6))
                            .cornerRadius(10)
                        }
                        .frame(height: 50)
                    }
                }
            }
        }
        .onAppear {
            if teacherService.teachers.isEmpty {
                Task {
                    await teacherService.loadTeachers()
                }
            }
        }
    }
    
    /// 알림 설정 단계
    private var notificationStep: some View {
        VStack(spacing: 30) {
            Image(systemName: "bell.fill")
                .font(.system(size: 60))
                .foregroundColor(.appPrimary)
            
            VStack(spacing: 8) {
                Text(NSLocalizedString(LocalizationKeys.notificationSetup, comment: ""))
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(NSLocalizedString(LocalizationKeys.notificationQuestion, comment: ""))
                    .bodyStyle()
                    .multilineTextAlignment(.center)
            }
            
            VStack(spacing: 16) {
                Toggle(NSLocalizedString(LocalizationKeys.receiveClassNotifications, comment: ""), isOn: $notificationsEnabled)
                    .toggleStyle(SwitchToggleStyle(tint: .appPrimary))
                
                if notificationsEnabled {
                    Text(NSLocalizedString(LocalizationKeys.notificationInfo, comment: ""))
                        .captionStyle()
                        .foregroundColor(.successColor)
                } else {
                    Text(NSLocalizedString(LocalizationKeys.settingsLater, comment: ""))
                        .captionStyle()
                        .foregroundColor(.secondary)
                }
            }
        }
    }
    
    /// 하단 버튼들
    private var bottomButtons: some View {
        HStack {
            if currentStep > 0 {
                Button(NSLocalizedString(LocalizationKeys.previous, comment: "")) {
                    withAnimation {
                        currentStep -= 1
                    }
                }
                .secondaryButtonStyle()
            }
            
            Spacer()
            
            Button(currentStep == totalSteps - 1 ? NSLocalizedString(LocalizationKeys.complete, comment: "") : NSLocalizedString(LocalizationKeys.next, comment: "")) {
                if currentStep == totalSteps - 1 {
                    completeSetup()
                } else {
                    withAnimation {
                        currentStep += 1
                    }
                }
            }
            .primaryButtonStyle()
            .disabled(currentStep == 1 && selectedTeacherId == 0)
        }
    }
    
    // MARK: - Private Methods
    
    /// 설정 완료
    private func completeSetup() {
        // 설정 저장 (교사용)
        UserDefaults.standard.set(selectedTeacherId, forKey: AppConstants.UserDefaultsKeys.defaultGrade)
        UserDefaults.standard.set(1, forKey: AppConstants.UserDefaultsKeys.defaultClass) // 더미 값
        UserDefaults.standard.set(notificationsEnabled, forKey: AppConstants.UserDefaultsKeys.notificationsEnabled)
        UserDefaults.standard.set(true, forKey: AppConstants.UserDefaultsKeys.initialSetupCompleted)
        
        // 선택된 선생님 이름 저장
        if let selectedTeacher = teacherService.teachers.first(where: { $0.id == selectedTeacherId }) {
            UserDefaults.standard.set(selectedTeacher.name, forKey: AppConstants.UserDefaultsKeys.selectedTeacherName)
            print("🔍 선생님 저장 성공: \(selectedTeacher.name)")
        }
        
        // 알림 권한 요청 (필요한 경우)
        if notificationsEnabled {
            Task {
                let _ = await NotificationService.shared.requestAuthorization()
                
                // 시간표 로드 및 알림 설정
                await ScheduleService.shared.loadSchedule(grade: selectedTeacherId, classNumber: 1)
                await ScheduleService.shared.updateNotifications(grade: selectedTeacherId, classNumber: 1)
            }
        }
        
        // 초기 설정 완료
        withAnimation {
            showInitialSetup = false
        }
        
        print("✅ 초기 설정 완료: 선생님 ID \(selectedTeacherId), 알림: \(notificationsEnabled)")
    }
}

// MARK: - 미리보기
struct InitialSetupView_Previews: PreviewProvider {
    static var previews: some View {
        InitialSetupView(showInitialSetup: .constant(true))
            .previewDisplayName("초기 설정")
    }
}