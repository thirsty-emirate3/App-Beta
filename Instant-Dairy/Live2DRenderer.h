#import <Foundation/Foundation.h>
#import <MetalKit/MetalKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface Live2DRenderer : NSObject
- (instancetype)initWithDevice:(id<MTLDevice>)device modelDir:(NSString*)modelDirectory;
- (void)drawInView:(MTKView*)view;
- (void)update:(float)deltaTime mouthValue:(float)mouth;
@end

NS_ASSUME_NONNULL_END
