// Live2DRenderer.mm
#import "Live2DRenderer.h"
// Cubism Framework のヘッダを C++ としてインクルード
#import "CubismFramework.hpp"
#include "CubismIdManager.hpp"
#import "LAppModel.h"    // サンプルのモデルクラスを参考に必要なクラスを作成
// 必要な名前空間を使用
using namespace Live2D::Cubism::Framework;

@interface Live2DRenderer ()
{
    LAppModel* _model;
    id<MTLDevice> _device;
    // 他に描画用オブジェクトを保持
}
@end

@implementation Live2DRenderer

- (instancetype)initWithDevice:(id<MTLDevice>)device modelDir:(NSString*)modelDirectory
{
    self = [super init];
    if (self) {
        _device = device;
        // CubismFramework を初期化
        Csm::CubismFramework::Initialize();
        // モデルのロード処理 (model3.json を読み込む)
        // LAppModel クラスを用意してモデルをロードする。ここではサンプルの実装を参考にしてください。
        // _model = new LAppModel();
        // _model->LoadAssets([modelDirectory UTF8String], "yourmodel.model3.json");
    }
    return self;
}

- (void)drawInView:(MTKView*)view
{
    // 毎フレーム呼び出される描画処理を記述。
    // _model->Update() と _model->Draw() を呼び出してモデルを描画する。
}

- (void)update:(float)deltaTime mouthValue:(float)mouth
{
    // 時間経過やリップシンク値を使ってモデルのパラメータを更新
    if (_model) {
        // 口パク用パラメータ ID はモデルにより異なる。一般的には "ParamMouthOpenY"。
        _model->GetModel()->SetParameterValue(
            CubismFramework::GetIdManager()->GetId("ParamMouthOpenY"),
            mouth
        );
    }
}

@end
