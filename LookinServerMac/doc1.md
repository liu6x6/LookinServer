这是一个非常务实且高效的路线！LookinServer
  内部已经定义好了非常完善的通信协议和数据模型（如
  LookinDisplayItem），我们完全可以把纯逻辑部分（通信、模型）和 UI
  平台部分（UIKit / AppKit）剥离开来。


  为了实现 Mac 端的支持，我们可以把整个迁移过程分为 4
  个核心阶段。下面我为你梳理出具体的参考映射关系，并且带你实现最关键的第一步：
  视图层级遍历。

  ---


  阶段一：核心数据结构与通信层复用 (Shared 层)
  你可以去 LookinServer/Src/Main/Shared 和
  LookinServer/Src/Main/Server/Connection 目录下看看。
  策略：
   1. LookinDisplayItem, LookinAppInfo, LookinObject 等数据模型是纯
      NSObject，完全跨平台，直接加入 Mac Target 即可。
   2. LKS_ConnectionManager 和 LKS_RequestHandler 负责处理底层的 TCP/Socket
      请求解包。这部分虽然也跨平台，但在 Mac
      本地调试时，通信其实更简单（只需要监听 127.0.0.1 即可）。

  ---


  阶段二：重写视图树生成器 (Hierarchy Maker)
  在 iOS 中，Lookin 靠 LKS_HierarchyDisplayItemsMaker 来递归遍历所有的
  UIWindow 和 UIView 并生成对应的 LookinDisplayItem 节点。


  我们需要在 LookinServerMac 中参考它，写一个
  LKS_MacHierarchyDisplayItemsMaker。
  重点差异：
   * 顶层节点从 UIApplication 变成了 NSApplication。
   * Window 的遍历从 window.subviews 变成了重点关注 window.contentView。
   * 取 frame 时，必须使用我们刚刚写的 lks_getTopLeftFrame 翻转坐标！

  我可以为你生成这个核心类的实现代码：
  
我已经为你生成了核心类 LKS_MacHierarchyMaker。它负责遍历整个 macOS 的 UI
  树，并生成跨平台模型（由于 LookinDisplayItem 目前还在原 Target
  里，我用了伪代码注解出赋值的逻辑）。


  你可以看到：
   1. 它从 [LKS_MacAdapter allWindows] 拿到 NSApplication
      的顶层窗口，并以此为入口向下遍历 contentView。
   2. 遇到所有的 NSView 时，最核心的操作是调用我们之前写的 [view
      lks_getTopLeftFrame] 进行坐标系翻转，然后赋值给跨平台模型。
   3. 它通过递归 subviews 来构建整个子父视图的从属关系。

  ---


  阶段三：适配属性收集器与截图引擎 (Handlers)
  iOS 版本的 Lookin 有大量的 Handler，比如专门读取 frame/color/hidden 的
  LKS_InbuiltAttrModificationHandler。
  我们需要针对 Mac 创建一套专门的 Handler。在这些 Handler
  收集图片属性时，就需要调用我们之前封装在 CALayer+LookinServerMac.m
  里面的跨平台核心代码了（即 lks_macGroupScreenshotWithLowQuality:）。

  ---


  阶段四：适配通信连接层 (Connection)
  为了让 LookinClient 连接上，我们可以写一个简化版的本地端口监听器：
   1. 客户端 LookinClient 增加一个“本地连接调试”模式，固定连接本地
      127.0.0.1:47164 端口。
   2. 在 LookinServerMac 中不需要用 Peertalk 或者复杂的 Bonjour
      发现机制了，直接起一个 GCDAsyncSocket（或更简单的原生 Socket 服务）。
   3. 当 Socket 收到客户端发来的指令包（比如：获取层级、获取图片），就分发给
      LKS_RequestHandler 去调用我们第一步和第二步写好的 HierarchyMaker 以及
      Handler，并把序列化后的数据原路塞回 Socket。


  由于 LookinClient 拿到数据后反序列化成 LookinDisplayItem 是纯逻辑，并且
  LKPreviewView 是基于坐标的绝对 3D 渲染，所以只要你保证 LookinServerMac
  传给它的坐标是翻转后的“左上角坐标”，Client
  端就不需要做什么大的修改，直接就能“奇迹般”地将 Mac App 的层级树渲染在 3D
  画布里！


  这个架构方向你认为如何？如果要正式动手，我建议你把这个 LookinServerMac
  目录作为一个完整的 Target，导入 GCDAsyncSocket，然后把 Lookin 的
  LookinDisplayItem 和数据压缩协议相关代码先引用进来。