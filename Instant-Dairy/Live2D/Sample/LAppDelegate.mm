#include "LAppDelegate.hpp"
#include "LAppLive2DManager.hpp"
#include "CubismFramework.hpp"
#include "CubismRenderer_Metal.hpp"

#include <MetalKit/MetalKit.h>

LAppDelegate* LAppDelegate::s_instance = nullptr;

LAppDelegate::LAppDelegate() {}
LAppDelegate::~LAppDelegate() {}

LAppDelegate* LAppDelegate::GetInstance() {
    if (!s_instance) {
        s_instance = new LAppDelegate();
    }
    return s_instance;
}

void LAppDelegate::ReleaseInstance() {
    delete s_instance;
    s_instance = nullptr;
}

void LAppDelegate::Initialize(void* mtkViewPtr) {
    auto mtkView = (__bridge MTKView*)mtkViewPtr;

    Live2D::Cubism::Framework::CubismFramework::Initialize();

    LAppLive2DManager::GetInstance()->Initialize();

    mtkView.colorPixelFormat = MTLPixelFormatBGRA8Unorm;
    mtkView.delegate = (__bridge id<MTKViewDelegate>)(LAppLive2DManager::GetInstance());
}

void LAppDelegate::Render() {
    // 必要であれば描画コードを追加
}
