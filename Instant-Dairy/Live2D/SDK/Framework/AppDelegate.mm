#import "AppDelegate.h"
#import <iostream>
#import "L2DViewController.h" // ← L2DViewController が ViewController 相当ならこれを使う
#import "LAppAllocator.h"
#import "LAppPal.h"
#import "LAppDefine.h"

@interface AppDelegate ()

@property (nonatomic) LAppAllocator cubismAllocator;
@property (nonatomic) Csm::CubismFramework::Option cubismOption;
@property (nonatomic) bool captured;
@property (nonatomic) float mouseX;
@property (nonatomic) float mouseY;
@property (nonatomic) bool isEnd;
@property (nonatomic) Csm::csmInt32 sceneIndex;

@end

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {

    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    L2DViewController *viewController = [[L2DViewController alloc] initWithNibName:nil bundle:nil];
    self.window.rootViewController = viewController;
    [self.window makeKeyAndVisible];

    [self initializeCubism];
    [viewController initializeSprite];

    return YES;
}

- (void)initializeCubism {
    _cubismOption.LogFunction = LAppPal::PrintMessageLn;
    _cubismOption.LoggingLevel = LAppDefine::CubismLoggingLevel;
    _cubismOption.LoadFileFunction = LAppPal::LoadFileAsBytes;
    _cubismOption.ReleaseBytesFunction = LAppPal::ReleaseBytes;

    Csm::CubismFramework::StartUp(&_cubismAllocator, &_cubismOption);
    Csm::CubismFramework::Initialize();

    LAppPal::UpdateTime();
}

@end
