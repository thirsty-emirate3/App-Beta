#import "LAppLive2DManagerBridge.h"
#import "LAppLive2DManager.h"


@implementation LAppLive2DManagerBridge

- (void)updateModelWithMouth:(float)mouth {
    LAppLive2DManager* manager = [LAppLive2DManager getInstance];  // ✅ Objective-Cスタイルに修正
    if (manager) {
        LAppModel* model = [manager getModel:0];  // ✅ Objective-Cのメソッド呼び出しに修正
        if (model && model->GetModel()) {
            model->GetModel()->SetParameterValueById("ParamMouthOpenY", mouth); // ✅ Live2D CoreのC++呼び出し
        }
    }
}

@end
