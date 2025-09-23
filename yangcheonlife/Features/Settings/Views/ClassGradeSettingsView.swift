// ClassGradeSettingsView.swift - 학년/반 설정 뷰 (원래 기능)
import SwiftUI
import WidgetKit
import UserNotifications

struct ClassGradeSettingsView: View {
    @Binding var defaultGrade: Int
    @Binding var defaultClass: Int
    @Binding var notificationsEnabled: Bool
    @StateObject private var teacherService = TeacherService.shared

    var body: some View {
        Form {
            Picker("선생님 설정", selection: $defaultGrade) {
                ForEach(teacherService.teachers, id: \.self) { teacher in
                    Text("\(teacher.id) \(teacher.name)T").tag(teacher.id)
                }
            }
            .onChange(of: defaultGrade) { newValue in
                // 값이 변경될 때마다 즉시 저장
                UserDefaults.standard.set(newValue, forKey: "defaultGrade")
                UserDefaults.standard.set(defaultClass, forKey: "defaultClass")
                
                // 선택된 선생님의 이름도 함께 저장
                print("🔍 전체 선생님 목록: \(teacherService.teachers)")
                print("🔍 선택된 grade ID: \(newValue)")
                
                if let selectedTeacher = teacherService.teachers.first(where: { $0.id == newValue }) {
                    UserDefaults.standard.set(selectedTeacher.name, forKey: AppConstants.UserDefaultsKeys.selectedTeacherName)
                    print("🔍 선생님 저장 성공: \(selectedTeacher.name)")
                } else {
                    print("🔍 선생님을 찾을 수 없음. teachers 배열이 비어있거나 ID가 맞지 않음")
                }
                
                // SharedUserDefaults로 즉시 동기화
                SharedUserDefaults.shared.synchronizeFromStandardUserDefaults()
                
                // 위젯 강제 새로고침
                WidgetCenter.shared.reloadAllTimelines()
                
                // 스케줄 서비스에 새로고침 요청
                Task {
                    await ScheduleService.shared.loadSchedule(
                        grade: newValue,
                        classNumber: defaultClass,
                        forceRefresh: true
                    )
                    
                    if notificationsEnabled {
                        await ScheduleService.shared.updateNotifications(
                            grade: newValue,
                            classNumber: defaultClass
                        )
                    }
                }
                
                // 다른 뷰들에게 변경사항 알림
                NotificationCenter.default.post(
                    name: NSNotification.Name("GradeClassSettingsChanged"),
                    object: nil,
                    userInfo: ["grade": newValue, "class": defaultClass]
                )
                
                // 위젯 업데이트
                SharedUserDefaults.shared.synchronizeFromStandardUserDefaults()
                WidgetCenter.shared.reloadAllTimelines()
            }
            
        }
        .navigationBarTitle(NSLocalizedString("ClassSettings", comment: ""), displayMode: .inline)
        .onAppear {
            Task {
                await teacherService.loadTeachers()
                print("🔍 onAppear - 로드된 선생님 수: \(teacherService.teachers.count)")
                print("🔍 onAppear - 현재 defaultGrade: \(defaultGrade)")
                
                // 현재 선택된 선생님의 이름이 저장되지 않았다면 저장
                if let selectedTeacher = teacherService.teachers.first(where: { $0.id == defaultGrade }) {
                    UserDefaults.standard.set(selectedTeacher.name, forKey: AppConstants.UserDefaultsKeys.selectedTeacherName)
                    SharedUserDefaults.shared.synchronizeFromStandardUserDefaults()
                    WidgetCenter.shared.reloadAllTimelines()
                    print("🔍 앱 시작 시 선생님 이름 동기화 성공: \(selectedTeacher.name)")
                } else {
                    print("🔍 앱 시작 시 선생님을 찾을 수 없음")
                }
            }
        }
        .onDisappear {
            let _ = UserDefaults.standard.integer(forKey: "defaultGrade")
            let _ = UserDefaults.standard.integer(forKey: "defaultClass")
            UserDefaults.standard.set(defaultGrade, forKey: "defaultGrade")
            UserDefaults.standard.set(defaultClass, forKey: "defaultClass")
            if notificationsEnabled {
                Task {
                    await ScheduleService.shared.updateNotifications(grade: defaultGrade, classNumber: defaultClass)
                }
            } else {
                UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
            }
            
            SharedUserDefaults.shared.synchronizeFromStandardUserDefaults()
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
}

// MARK: - 미리보기
struct ClassGradeSettingsView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            ClassGradeSettingsView(
                defaultGrade: .constant(1),
                defaultClass: .constant(1),
                notificationsEnabled: .constant(true)
            )
            .environmentObject(ScheduleService.shared)
            .environmentObject(NotificationService.shared)
        }
        .previewDisplayName("선생님 설정")
    }
}
