#import <UIKit/UIKit.h>
#import "../shared/IPC.h"

static BOOL RU(void){return [NSLocale.preferredLanguages.firstObject hasPrefix:@"ru"];}
static NSString *T(NSString *ru,NSString *en){return RU()?ru:en;}
static NSString *Explain(NSString *code){
    NSDictionary *ru=@{@"pair_change_cooldown":@"iOS сменила сеть внутри пары. Продолжаю наблюдение после защитной паузы 30 секунд.",@"better_signal_confirming":@"Другая сеть заметно лучше. Подтверждаю следующим сканированием…",@"monitoring_best_signal":@"Сравниваю сигнал: выберу сеть с устойчивым преимуществом.",@"handover_cooldown":@"После переключения — пауза 30 секунд против скачков между сетями.",@"handover_hour_limit":@"Достигнут лимит 12 переключений в час. Ожидаю освобождения лимита.",@"ready_auto_off":@"Готово. Автоматика выключена.",@"pair_saved_test_both":@"Пара сохранена. Вручную проверьте обе сети.",@"test_both_networks_first":@"Сначала нажмите «Проверить сеть 1» и «Проверить сеть 2» и дождитесь подтверждения каждой.",@"choose_two_saved_networks":@"Выберите две разные сети, уже сохранённые в настройках iOS.",@"automatic_monitoring":@"Автоматика включена на текущий сеанс.",@"association_verified":@"Подключение подтверждено текущим SSID.",@"already_connected_verified":@"Уже подключено: сеть проверена.",@"paused_by_user":@"Автоматика выключена пользователем.",@"external_network_change_auto_off":@"Система или пользователь сменили сеть. Автоматика выключена.",@"association_failed_auto_off":@"iOS отклонила подключение. Автоматика выключена; попробуйте сеть в Настройках.",@"association_not_confirmed_auto_off":@"SSID не подтвердился после запроса. Автоматика выключена.",@"scan_failed_auto_off":@"Сканирование не удалось. Автоматика выключена.",@"power_or_hotspot_auto_off":@"Wi-Fi выключен, активен режим модема или энергосбережение. Автоматика выключена.",@"wifi_off_or_hotspot":@"Включите Wi-Fi и выключите режим модема самостоятельно.",@"low_power_mode":@"Автоматика недоступна в режиме энергосбережения.",@"current_network_not_in_pair":@"Сначала подключитесь к одной из двух выбранных сетей.",@"scan_rate_limited":@"Между сканированиями нужно подождать 5 секунд.",@"operation_in_progress":@"Дождитесь завершения текущей операции.",@"join_not_started":@"Подключение не началось: проверьте Wi-Fi, выбранные сети и диагностику.",@"radio_unavailable":@"Wi-Fi API недоступен. Откройте диагностику ниже.",@"timeout_reinstall_service":@"Тайм-аут частного API. Повторные запросы заблокированы; переустановите пакет для перезапуска службы.",@"symbols_unavailable":@"На этой прошивке не найдены необходимые частные Wi-Fi функции.",@"device_or_entitlement_unavailable":@"Не получен доступ к Wi-Fi устройству. Возможно, API или разрешения несовместимы.",@"framework_unavailable":@"MobileWiFi.framework недоступен.",@"manual_join_pending":@"Ожидание ручного подключения…",@"automatic_join_pending":@"Ожидание автоматического подключения…",@"service_unavailable":@"Нет связи со службой. Проверьте, что джейлбрейк активен; при необходимости переустановите пакет.",@"scanning":@"Сканирование…",@"scan_complete":@"Сканирование завершено.",@"joining":@"Подключение…",@"checking_association":@"Проверка текущего SSID…"};
    if(!code.length)return @"—";
    if(RU()&&ru[code])return ru[code];
    return [code stringByReplacingOccurrencesOfString:@"_" withString:@" "];
}

@interface WPController : UITableViewController
@property(nonatomic,strong) NSDictionary *state;
@property(nonatomic,copy) NSString *draftA,*draftB;
@property(nonatomic,strong) NSTimer *timer;
@property(nonatomic) BOOL loading;
@end
@implementation WPController
- (void)viewDidLoad {
    [super viewDidLoad];self.title=@"WiFiPilot";self.navigationController.navigationBar.prefersLargeTitles=YES;
    self.tableView.rowHeight=UITableViewAutomaticDimension;self.tableView.estimatedRowHeight=64;
    self.navigationItem.rightBarButtonItem=[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemRefresh target:self action:@selector(refresh)];
    self.state=@{};[self refresh];
}
- (void)viewDidAppear:(BOOL)animated {[super viewDidAppear:animated];if(!self.timer)self.timer=[NSTimer scheduledTimerWithTimeInterval:3 target:self selector:@selector(refresh) userInfo:nil repeats:YES];}
- (void)viewDidDisappear:(BOOL)animated {[super viewDidDisappear:animated];[self.timer invalidate];self.timer=nil;}
- (void)refresh {if(UIApplication.sharedApplication.applicationState==UIApplicationStateBackground)return;[self request:@{@"action":@"status"} completion:nil];}
- (void)request:(NSDictionary *)command completion:(void (^)(BOOL))completion {
    if(self.loading){if(completion)completion(NO);return;}self.loading=YES;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY,0),^{
        NSDictionary *result=WPRequest(command);
        dispatch_async(dispatch_get_main_queue(),^{
            self.loading=NO;self.state=result?:@{@"available":@NO,@"note":@"service_unavailable",@"radio":@"service_unavailable"};
            BOOL success=result&&!result[@"error"];
            if(completion)completion(success);
            [self.tableView reloadData];
            if(result[@"error"])[self alert:Explain(result[@"error"])];
            else if(!result&&![command[@"action"] isEqual:@"status"])[self alert:Explain(@"service_unavailable")];
        });
    });
}
- (void)alert:(NSString *)message {if(self.presentedViewController)return;UIAlertController *alert=[UIAlertController alertControllerWithTitle:@"WiFiPilot" message:message preferredStyle:UIAlertControllerStyleAlert];[alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];[self presentViewController:alert animated:YES completion:nil];}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {(void)tableView;return 5;}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {(void)tableView;return section==0?2:(section==1?3:(section==2?3:(section==3?1:1)));}
- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {(void)tableView;return @[T(@"Состояние · экспериментальная версия",@"Status · experimental"),T(@"Две сохранённые сети",@"Two saved networks"),T(@"Ручная проверка",@"Manual tests"),T(@"Автопереключение",@"Automatic switching"),T(@"Важно",@"Important")][section];}
- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    (void)tableView;
    if(section==1)return T(@"Выберите вашу сеть с 5G и сеть без приписки. Сначала сохраните обе через Настройки iOS. Название не даёт приоритета — сравнивается сигнал.",@"Choose your 5G and non-5G SSIDs, saved in iOS Settings first. Signal decides, not the network name.");
    if(section==2)return T(@"Проверяйте по очереди и дождитесь «Подключение подтверждено». Сигналы — результат последнего сканирования, не проверка интернета.",@"Test each network and wait for confirmation. Signals are from the last scan, not an internet-quality test.");
    if(section==3)return T(@"По умолчанию выключено, также после рестарта службы. Два подтверждения преимущества за ≥5 с, пауза ≥30 с, максимум 12 попыток/час. Ошибка, переход на постороннюю сеть, энергосбережение или режим модема выключают автоматику.",@"Off by default and after service restarts. Two qualifying scans over ≥5 s, ≥30 s cooldown, at most 12 attempts/hour. Errors, leaving the selected pair, Low Power Mode or hotspot disable automation.");
    return nil;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)path {
    (void)tableView;UITableViewCell *cell=[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    cell.textLabel.font=[UIFont preferredFontForTextStyle:UIFontTextStyleBody];cell.textLabel.adjustsFontForContentSizeCategory=YES;cell.textLabel.numberOfLines=0;
    cell.detailTextLabel.font=[UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline];cell.detailTextLabel.adjustsFontForContentSizeCategory=YES;cell.detailTextLabel.numberOfLines=0;cell.selectionStyle=UITableViewCellSelectionStyleNone;
    NSInteger s=path.section,r=path.row;
    if(s==0&&r==0){NSString *current=self.state[@"current"];cell.textLabel.text=current.length?current:T(@"Не подключено / нет доступа",@"Disconnected / no access");cell.detailTextLabel.text=Explain(self.state[@"note"]);cell.imageView.image=[UIImage systemImageNamed:@"wifi"];}
    if(s==0&&r==1){cell.textLabel.text=T(@"Диагностика частного API",@"Private API diagnostics");cell.detailTextLabel.text=[NSString stringWithFormat:@"%@\n%@",[self.state[@"available"] boolValue]?T(@"Функции найдены; работа проверяется на устройстве.",@"Symbols found; operation requires device testing."):T(@"Недоступно. Автоматика не работает.",@"Unavailable. No automation."),Explain(self.state[@"radio"])];}
    if(s==1){
        if(r<2){NSString *name=r==0?(self.draftA?:self.state[@"a"]):(self.draftB?:self.state[@"b"]);cell.textLabel.text=[NSString stringWithFormat:@"%@ %ld",T(@"Сеть",@"Network"),(long)r+1];cell.detailTextLabel.text=name.length?name:T(@"Нажмите, чтобы выбрать",@"Tap to choose");cell.accessoryType=UITableViewCellAccessoryDisclosureIndicator;cell.selectionStyle=UITableViewCellSelectionStyleDefault;}
        else{cell.textLabel.text=T(@"Сохранить пару",@"Save pair");cell.textLabel.textColor=UIColor.systemBlueColor;cell.selectionStyle=UITableViewCellSelectionStyleDefault;}
    }
    if(s==2){cell.textLabel.text=r<2?[NSString stringWithFormat:@"%@ %ld",T(@"Проверить сеть",@"Test network"),(long)r+1]:T(@"Обновить сигналы",@"Scan signals");cell.textLabel.textColor=UIColor.systemBlueColor;cell.selectionStyle=UITableViewCellSelectionStyleDefault;
        if(r<2){NSString *key=r==0?@"a":@"b",*name=self.state[key];BOOL tested=[self.state[r==0?@"testedA":@"testedB"] boolValue];NSNumber *signal=self.state[@"signals"][name?:@""];cell.detailTextLabel.text=[NSString stringWithFormat:@"%@ · %@%@",name.length?name:@"—",tested?T(@"проверено",@"verified"):T(@"не проверено",@"not tested"),signal?[NSString stringWithFormat:@" · %@ dBm",signal]:@""];}
    }
    if(s==3){cell.textLabel.text=T(@"Умное переключение",@"Smart switching");UISwitch *toggle=[UISwitch new];toggle.on=[self.state[@"enabled"] boolValue];toggle.enabled=!self.loading;toggle.accessibilityLabel=cell.textLabel.text;[toggle addTarget:self action:@selector(toggle:) forControlEvents:UIControlEventValueChanged];cell.accessoryView=toggle;}
    if(s==4){cell.textLabel.text=T(@"Быстрее — не значит бесшовно. Одна сеть за раз.",@"Faster, not seamless. One network at a time.");cell.detailTextLabel.text=T(@"Смена SSID может прервать звонок, игру или загрузку. Это RSSI-прототип для rootless iOS 16; нет гарантии совместимости с конкретной прошивкой или улучшения интернета. Приложение можно закрыть — включённая автоматика выполняется службой. До ручной проверки обеих сетей включить её нельзя.",@"Changing SSID can interrupt calls, games and downloads. This is an RSSI prototype for rootless iOS 16, without device-compatibility or internet-quality guarantees. Once enabled, the service runs even with the app closed. Both networks must pass manual tests first.");}
    return cell;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)path {
    [tableView deselectRowAtIndexPath:path animated:YES];if(self.loading)return;
    if(path.section==1&&path.row<2){[self pick:path.row];return;}
    if(path.section==1&&path.row==2){NSString *a=self.draftA?:self.state[@"a"]?:@"",*b=self.draftB?:self.state[@"b"]?:@"";[self request:@{@"action":@"configure",@"a":a,@"b":b} completion:^(BOOL ok){if(ok){self.draftA=nil;self.draftB=nil;}}];return;}
    if(path.section==2&&path.row==2){[self request:@{@"action":@"scan"} completion:nil];return;}
    if(path.section==2&&path.row<2){NSInteger slot=path.row;[self confirm:T(@"Подключиться к выбранной сети? Текущие соединения могут оборваться. Автоматика будет выключена.",@"Connect to this network? Active connections may be interrupted. Automation will be turned off.") action:^{[self request:@{@"action":@"join",@"slot":@(slot)} completion:nil];}];}
}
- (void)pick:(NSInteger)slot {
    NSArray *known=self.state[@"known"];if(!known.count){[self alert:T(@"Сохранённые сети недоступны. Добавьте их в Настройках iOS и проверьте диагностику.",@"Saved networks unavailable. Add them in iOS Settings and check diagnostics.")];return;}
    UIAlertController *sheet=[UIAlertController alertControllerWithTitle:T(@"Сохранённая сеть",@"Saved network") message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    for(NSString *name in known)[sheet addAction:[UIAlertAction actionWithTitle:name style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action){if(slot==0)self.draftA=name;else self.draftB=name;[self.tableView reloadData];}]];
    [sheet addAction:[UIAlertAction actionWithTitle:T(@"Отмена",@"Cancel") style:UIAlertActionStyleCancel handler:nil]];[self presentViewController:sheet animated:YES completion:nil];
}
- (void)confirm:(NSString *)message action:(void (^)(void))action {
    UIAlertController *alert=[UIAlertController alertControllerWithTitle:@"WiFiPilot" message:message preferredStyle:UIAlertControllerStyleAlert];[alert addAction:[UIAlertAction actionWithTitle:T(@"Отмена",@"Cancel") style:UIAlertActionStyleCancel handler:nil]];[alert addAction:[UIAlertAction actionWithTitle:T(@"Пр��должить",@"Continue") style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *selected){action();}]];[self presentViewController:alert animated:YES completion:nil];
}
- (void)toggle:(UISwitch *)toggle {
    BOOL enable=toggle.on;toggle.on=[self.state[@"enabled"] boolValue];
    if(!enable){[self request:@{@"action":@"pause"} completion:nil];return;}
    [self confirm:T(@"Включить экспериментальное переключение? Смена сети может прерывать соединения. Сначала проверьте обе сети вручную. При ухудшении сигнала сканирование учащается примерно до 5 секунд; при хорошем сигнале — 15 секунд. Это может увеличить расход батареи.",@"Enable experimental switching? Network changes can interrupt connections. Manually verify both networks first. Scans accelerate to about 5 seconds when signal worsens; good signal uses about 15 seconds. This can increase battery usage.") action:^{[self request:@{@"action":@"enable"} completion:nil];}];
}
@end

@interface WPApp : UIResponder <UIApplicationDelegate>
@property(nonatomic,strong) UIWindow *window;
@end
@implementation WPApp
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)options {
    (void)application;(void)options;self.window=[[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];WPController *controller=[[WPController alloc] initWithStyle:UITableViewStyleInsetGrouped];self.window.rootViewController=[[UINavigationController alloc] initWithRootViewController:controller];[self.window makeKeyAndVisible];return YES;
}
@end
int main(int argc,char **argv){@autoreleasepool{return UIApplicationMain(argc,argv,nil,NSStringFromClass(WPApp.class));}}
