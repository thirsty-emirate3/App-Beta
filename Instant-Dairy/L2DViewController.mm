#import "L2DViewController.h"

@implementation L2DViewController

- (void)viewDidLoad {
    [super viewDidLoad];

    // ここで Live2D CubismFramework の初期化を書く（必要に応じて）
    // 例: CubismFramework::StartUp(...) や CubismFramework::Initialize()
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];

    // 描画開始などの処理を記述（例：MetalViewで開始）
}

@end
