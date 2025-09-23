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
