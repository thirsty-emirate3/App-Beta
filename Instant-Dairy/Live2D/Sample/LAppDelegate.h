#pragma once

class LAppDelegate {
public:
    static LAppDelegate* GetInstance();
    static void ReleaseInstance();

    void Initialize(void* mtkViewPtr); // Metal対応
    void Render();
    
private:
    LAppDelegate();
    ~LAppDelegate();

    static LAppDelegate* s_instance;
};
