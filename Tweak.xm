#import <UIKit/UIKit.h>

static NSString *const VexTokSuiteName = @"com.vextok.mod";
static NSString *const VexTokHideUIKey = @"hideUI";
static NSString *const VexTokRegionOverrideKey = @"regionOverride";

static dispatch_queue_t VexTokSettingsQueue;

static void VexTokBootstrap(void) {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        VexTokSettingsQueue = dispatch_queue_create("com.vextok.mod.settings", DISPATCH_QUEUE_SERIAL);
        dispatch_queue_set_specific(VexTokSettingsQueue, &VexTokSettingsQueue, &VexTokSettingsQueue, NULL);
    });
}

static void VexTokPerform(dispatch_block_t block) {
    VexTokBootstrap();
    if (dispatch_get_specific(&VexTokSettingsQueue) == &VexTokSettingsQueue) {
        block();
        return;
    }
    dispatch_sync(VexTokSettingsQueue, block);
}

static NSUserDefaults *VexTokDefaults(void) {
    static NSUserDefaults *defaults;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        defaults = [[NSUserDefaults alloc] initWithSuiteName:VexTokSuiteName];
        if (defaults == nil) {
            defaults = NSUserDefaults.standardUserDefaults;
        }
    });
    return defaults;
}

static BOOL VexTokReadHideUI(void) {
    __block BOOL enabled = NO;
    VexTokPerform(^{
        enabled = [VexTokDefaults() boolForKey:VexTokHideUIKey];
    });
    return enabled;
}

static void VexTokWriteHideUI(BOOL enabled) {
    VexTokPerform(^{
        [VexTokDefaults() setBool:enabled forKey:VexTokHideUIKey];
    });
}

static NSString *VexTokReadRegionOverride(void) {
    __block NSString *region = nil;
    VexTokPerform(^{
        NSString *stored = [VexTokDefaults() stringForKey:VexTokRegionOverrideKey];
        region = stored.length > 0 ? [stored copy] : nil;
    });
    return region;
}

static void VexTokWriteRegionOverride(NSString *region) {
    NSString *normalized = [[region stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet] copy];
    VexTokPerform(^{
        if (normalized.length == 0) {
            [VexTokDefaults() removeObjectForKey:VexTokRegionOverrideKey];
        } else {
            [VexTokDefaults() setObject:normalized forKey:VexTokRegionOverrideKey];
        }
    });
}

@interface VexTokSettingsViewController : UIViewController <UITextFieldDelegate>
@property (nonatomic, strong) UISwitch *hideUISwitch;
@property (nonatomic, strong) UITextField *regionField;
@end

@interface VexTok : NSObject
+ (void)presentSettings;
@end

@implementation VexTokSettingsViewController

- (void)viewDidLoad {
    [super viewDidLoad];

    self.view.backgroundColor = [UIColor colorWithRed:0.08 green:0.08 blue:0.09 alpha:1.0];
    self.modalInPresentation = NO;

    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    titleLabel.text = @"VexTok";
    titleLabel.textColor = UIColor.whiteColor;
    titleLabel.font = [UIFont systemFontOfSize:28 weight:UIFontWeightSemibold];

    UILabel *subtitleLabel = [[UILabel alloc] init];
    subtitleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    subtitleLabel.text = @"Настройки сохраняются локально и пока ни на что не влияют.";
    subtitleLabel.textColor = [UIColor colorWithWhite:0.72 alpha:1.0];
    subtitleLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline];
    subtitleLabel.numberOfLines = 0;

    UIButton *closeButton = [UIButton buttonWithType:UIButtonTypeSystem];
    closeButton.translatesAutoresizingMaskIntoConstraints = NO;
    closeButton.tintColor = UIColor.whiteColor;
    [closeButton setTitle:@"Закрыть" forState:UIControlStateNormal];
    closeButton.titleLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    closeButton.accessibilityLabel = @"Закрыть настройки";
    [closeButton addTarget:self action:@selector(vex_close:) forControlEvents:UIControlEventTouchUpInside];
    [closeButton setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];

    UILabel *hideLabel = [[UILabel alloc] init];
    hideLabel.text = @"Скрыть интерфейс";
    hideLabel.textColor = UIColor.whiteColor;
    hideLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
    hideLabel.numberOfLines = 0;

    self.hideUISwitch = [[UISwitch alloc] init];
    self.hideUISwitch.onTintColor = [UIColor colorWithRed:0.36 green:0.55 blue:0.98 alpha:1.0];
    self.hideUISwitch.on = VexTokReadHideUI();
    [self.hideUISwitch addTarget:self action:@selector(vex_hideUIChanged:) forControlEvents:UIControlEventValueChanged];

    UIStackView *hideRow = [[UIStackView alloc] initWithArrangedSubviews:@[hideLabel, self.hideUISwitch]];
    hideRow.translatesAutoresizingMaskIntoConstraints = NO;
    hideRow.axis = UILayoutConstraintAxisHorizontal;
    hideRow.alignment = UIStackViewAlignmentCenter;
    hideRow.spacing = 12.0;

    UILabel *regionLabel = [[UILabel alloc] init];
    regionLabel.translatesAutoresizingMaskIntoConstraints = NO;
    regionLabel.text = @"Регион";
    regionLabel.textColor = UIColor.whiteColor;
    regionLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];

    self.regionField = [[UITextField alloc] init];
    self.regionField.translatesAutoresizingMaskIntoConstraints = NO;
    self.regionField.delegate = self;
    self.regionField.text = VexTokReadRegionOverride();
    self.regionField.textColor = UIColor.whiteColor;
    self.regionField.tintColor = UIColor.whiteColor;
    self.regionField.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.08];
    self.regionField.borderStyle = UITextBorderStyleRoundedRect;
    self.regionField.placeholder = @"US";
    self.regionField.autocapitalizationType = UITextAutocapitalizationTypeAllCharacters;
    self.regionField.autocorrectionType = UITextAutocorrectionTypeNo;
    self.regionField.spellCheckingType = UITextSpellCheckingTypeNo;
    self.regionField.returnKeyType = UIReturnKeyDone;
    self.regionField.clearButtonMode = UITextFieldViewModeWhileEditing;
    self.regionField.accessibilityLabel = @"Код региона";

    UIStackView *content = [[UIStackView alloc] initWithArrangedSubviews:@[subtitleLabel, hideRow, regionLabel, self.regionField]];
    content.translatesAutoresizingMaskIntoConstraints = NO;
    content.axis = UILayoutConstraintAxisVertical;
    content.alignment = UIStackViewAlignmentFill;
    content.spacing = 16.0;

    [self.view addSubview:titleLabel];
    [self.view addSubview:closeButton];
    [self.view addSubview:content];

    UILayoutGuide *safeArea = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [titleLabel.topAnchor constraintEqualToAnchor:safeArea.topAnchor constant:12.0],
        [titleLabel.leadingAnchor constraintEqualToAnchor:safeArea.leadingAnchor constant:20.0],
        [titleLabel.trailingAnchor constraintLessThanOrEqualToAnchor:closeButton.leadingAnchor constant:-12.0],

        [closeButton.centerYAnchor constraintEqualToAnchor:titleLabel.centerYAnchor],
        [closeButton.trailingAnchor constraintEqualToAnchor:safeArea.trailingAnchor constant:-16.0],

        [content.topAnchor constraintEqualToAnchor:titleLabel.bottomAnchor constant:20.0],
        [content.leadingAnchor constraintEqualToAnchor:safeArea.leadingAnchor constant:20.0],
        [content.trailingAnchor constraintEqualToAnchor:safeArea.trailingAnchor constant:-20.0],
        [content.bottomAnchor constraintLessThanOrEqualToAnchor:safeArea.bottomAnchor constant:-20.0],

        [self.regionField.heightAnchor constraintGreaterThanOrEqualToConstant:44.0]
    ]];

    UISwipeGestureRecognizer *swipeDown = [[UISwipeGestureRecognizer alloc] initWithTarget:self action:@selector(vex_close:)];
    swipeDown.direction = UISwipeGestureRecognizerDirectionDown;
    [self.view addGestureRecognizer:swipeDown];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    if (self.regionField != nil) {
        [self vex_commitRegion];
    }
}

- (void)vex_hideUIChanged:(UISwitch *)sender {
    VexTokWriteHideUI(sender.isOn);
}

- (void)vex_commitRegion {
    VexTokWriteRegionOverride(self.regionField.text);
}

- (void)vex_close:(id)sender {
    (void)sender;
    [self.view endEditing:YES];
    [self vex_commitRegion];
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    [self vex_commitRegion];
    return YES;
}

@end

static UIWindow *VexTokForegroundWindow(void) {
    UIApplication *application = UIApplication.sharedApplication;
    if (application == nil) {
        return nil;
    }

    for (UIScene *scene in application.connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) {
            continue;
        }

        UIWindowScene *windowScene = (UIWindowScene *)scene;
        if (windowScene.activationState != UISceneActivationStateForegroundActive) {
            continue;
        }

        for (UIWindow *window in windowScene.windows) {
            if (window.isKeyWindow && !window.hidden && window.rootViewController != nil) {
                return window;
            }
        }
    }

    return nil;
}

@implementation VexTok

+ (void)presentSettings {
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self presentSettings];
        });
        return;
    }

    UIWindow *window = VexTokForegroundWindow();
    UIViewController *presenter = window.rootViewController;
    if (presenter == nil) {
        return;
    }

    while (presenter.presentedViewController != nil && !presenter.presentedViewController.isBeingDismissed) {
        presenter = presenter.presentedViewController;
    }

    if ([presenter isKindOfClass:[VexTokSettingsViewController class]]) {
        return;
    }
    if ([presenter isKindOfClass:[UINavigationController class]]) {
        UIViewController *top = ((UINavigationController *)presenter).topViewController;
        if ([top isKindOfClass:[VexTokSettingsViewController class]]) {
            return;
        }
    }

    VexTokSettingsViewController *settings = [[VexTokSettingsViewController alloc] init];
    UINavigationController *navigation = [[UINavigationController alloc] initWithRootViewController:settings];
    navigation.navigationBarHidden = YES;
    navigation.modalPresentationStyle = UIModalPresentationPageSheet;
    navigation.overrideUserInterfaceStyle = UIUserInterfaceStyleDark;

    UISheetPresentationController *sheet = navigation.sheetPresentationController;
    if (sheet != nil) {
        sheet.detents = @[
            [UISheetPresentationControllerDetent mediumDetent],
            [UISheetPresentationControllerDetent largeDetent]
        ];
        sheet.prefersGrabberVisible = YES;
        sheet.preferredCornerRadius = 18.0;
    }

    [presenter presentViewController:navigation animated:YES completion:nil];
}

@end

%ctor {
    VexTokBootstrap();
    (void)[VexTok class];
}
