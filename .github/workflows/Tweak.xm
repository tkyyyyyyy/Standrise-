// Tweak.xm · iOS arm64 · StandRise · меню (вшито) + ESP + aim + overlay-hide + жест
#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>
#import <QuartzCore/QuartzCore.h>
#import <Foundation/Foundation.h>
#import <mach-o/dyld.h>
#import <dlfcn.h>
#import <string.h>
#import <math.h>
#import <objc/runtime.h>

#pragma mark - HTML (вшито)

static NSString *const kHTML =
@"<!doctype html><html><head><meta charset='utf-8'>"
"<meta name='viewport' content='width=device-width,initial-scale=1'>"
"<style>"
":root{--bg:#090a0f;--panel:#11131b;--panel2:#171a24;--line:#282c38;--text:#f2f3f7;--muted:#858b9b;--accent:#d63846;--accent2:#8f1e2a;}"
"*{box-sizing:border-box;-webkit-tap-highlight-color:transparent}body{margin:0;min-height:100vh;display:grid;place-items:center;padding:24px;color:var(--text);font:14px/1.4 Inter,Segoe UI,Arial,sans-serif;background:#0b0c10;}"
".window{width:min(650px,100%);min-height:500px;display:grid;grid-template-columns:165px 1fr;overflow:hidden;border:1px solid #34313c;border-radius:17px;background:#111319;box-shadow:0 12px 40px #0008;position:relative;}"
".window.closed{display:none}"
".close-btn{position:absolute;top:12px;right:12px;z-index:10;width:26px;height:26px;border-radius:8px;border:1px solid #34313c;background:#1c1f29;color:#9da2b1;cursor:pointer;display:grid;place-items:center;font-size:15px;line-height:1;}"
".sidebar{padding:22px 14px;background:#14161d;border-right:1px solid var(--line);display:flex;flex-direction:column;}"
".brand{display:flex;align-items:center;gap:11px;padding:2px 8px 25px}"
".logo{width:39px;height:39px;border-radius:11px;display:grid;place-items:center;background:var(--accent);font-weight:900;font-size:15px;}"
".brand-name{display:flex;align-items:baseline;gap:5px;font-weight:900;letter-spacing:-.7px;font-size:19px;white-space:nowrap}"
".brand-im{color:#f4f4f6}.brand-god{color:#e34a58;font-style:italic;font-weight:800}"
".nav{display:flex;flex-direction:column;gap:7px}"
".tab{border:1px solid transparent;background:transparent;color:#9da2b1;border-radius:9px;padding:12px;text-align:left;display:flex;align-items:center;gap:12px;cursor:pointer;font:600 13px inherit;}"
".tab.active{color:#fff;background:var(--accent2);border-color:var(--accent);}"
".tab .ico{width:17px;text-align:center;font-size:15px}"
".main{padding:22px 22px 24px;min-width:0}"
".topbar{display:flex;justify-content:space-between;align-items:center;padding-bottom:18px;border-bottom:1px solid var(--line)}"
"h1{font-size:25px;margin:0;letter-spacing:-.7px}"
".content{padding-top:21px}"
".card{background:#181b23;border:1px solid #292d39;border-radius:11px;padding:15px 16px;margin-bottom:11px}"
".row{display:flex;align-items:center;justify-content:space-between;gap:16px}"
".row + .row{margin-top:15px}"
".name{font-weight:650;font-size:13px}"
".hint{font-size:11px;color:var(--muted);margin-top:3px}"
".switch{width:34px;height:19px;border-radius:20px;background:#353947;position:relative;cursor:pointer;flex:none;transition:.2s}"
".switch:after{content:'';position:absolute;width:13px;height:13px;top:3px;left:3px;border-radius:50%;background:#aab0bd;transition:.2s}"
".switch.on{background:var(--accent2)}.switch.on:after{left:18px;background:white}"
".control{margin-top:17px}"
".control-top{display:flex;justify-content:space-between;color:#c7cad3;font-size:12px;margin-bottom:9px}"
".value{color:var(--accent);font-variant-numeric:tabular-nums}"
"input[type=range]{width:100%;accent-color:var(--accent);height:4px}"
".select-wrap{display:flex;gap:8px}"
".choice{flex:1;padding:9px 10px;border:1px solid #303442;border-radius:8px;background:#10131b;color:#9ca2b1;cursor:pointer;font-size:12px;font-weight:650}"
".choice.selected{color:white;border-color:#a93643;background:#54202a66}"
".color-row{display:flex;align-items:center;justify-content:space-between;gap:12px;padding:11px 0;border-bottom:1px solid #272b36}"
".color-row:last-child{border-bottom:0;padding-bottom:0}"
".palette-wrap{display:flex;align-items:center;gap:6px;flex-wrap:wrap;justify-content:flex-end;max-width:210px}"
".swatch{width:19px;height:19px;border-radius:50%;border:2px solid #303541;padding:0;cursor:pointer;box-shadow:0 0 0 1px #555b69;flex:none}"
".swatch.active{outline:2px solid #f1f2f5;outline-offset:2px}"
".color-preview{width:19px;height:19px;border-radius:6px;border:1px solid #ffffff55;flex:none}"
".hidden{display:none}"
"@media(max-width:600px){body{padding:10px}.window{width:min(560px,100%);grid-template-columns:68px 1fr;min-height:570px}.brand{justify-content:center;padding:2px 0 22px}.brand-copy,.tab-label{display:none}.tab{justify-content:center;padding:12px 5px}.main{padding:20px 15px}h1{font-size:20px}}"
"</style></head><body>"
"<div class='window' id='menu-window'>"
"<button class='close-btn' id='close-btn'>✕</button>"
"<aside class='sidebar'><div class='brand'><div class='logo'>iG</div>"
"<div class='brand-copy'><div class='brand-name'><span class='brand-im'>iMpala</span><span class='brand-god'>god</span></div></div></div>"
"<nav class='nav'>"
"<button class='tab active' data-tab='trigger'><span class='ico'>⌁</span><span class='tab-label'>Trigger</span></button>"
"<button class='tab' data-tab='esp'><span class='ico'>◉</span><span class='tab-label'>ESP</span></button>"
"<button class='tab' data-tab='misc'><span class='ico'>⚙</span><span class='tab-label'>Misc</span></button>"
"</nav></aside>"
"<main class='main'><header class='topbar'><div><h1 id='page-title'>Trigger</h1></div></header>"
"<section class='content' id='trigger-panel'>"
"<div class='card'>"
"<div class='row'><div><div class='name'>Trigger Bot</div></div><div class='switch on' role='switch'></div></div>"
"<div class='control'><div class='control-top'><span>Target bone</span></div>"
"<div class='select-wrap'><button class='choice selected'>Head</button><button class='choice'>Body</button></div></div>"
"<div class='control'><div class='control-top'><span>FOV</span><span class='value' data-value='fov'>45</span></div>"
"<input type='range' min='1' max='180' value='45' data-range='fov'></div>"
"<div class='control'><div class='control-top'><span>Smoothness</span><span class='value' data-value='smooth'>35%</span></div>"
"<input type='range' min='0' max='100' value='35' data-range='smooth' data-suffix='%'></div></div>"
"<div class='card'><div class='row'><div><div class='name'>Visible Check</div></div><div class='switch' role='switch'></div></div></div>"
"</section>"
"<section class='content hidden' id='esp-panel'>"
"<div class='card'>"
"<div class='row'><div><div class='name'>Box</div></div><div class='switch on' role='switch'></div></div>"
"<div class='color-row'><div><div class='name'>Box color</div></div><div class='palette-wrap' data-palette='box'>"
"<button class='swatch active' style='background:#ef4655' data-color='#ef4655'></button>"
"<button class='swatch' style='background:#35d07f' data-color='#35d07f'></button>"
"<button class='swatch' style='background:#438cff' data-color='#438cff'></button>"
"<button class='swatch' style='background:#f2c94c' data-color='#f2c94c'></button>"
"<span class='color-preview' style='background:#ef4655'></span></div></div></div>"
"<div class='card'>"
"<div class='row'><div><div class='name'>Skeleton</div></div><div class='switch on' role='switch'></div></div>"
"<div class='color-row'><div><div class='name'>Skeleton color</div></div><div class='palette-wrap' data-palette='skeleton'>"
"<button class='swatch active' style='background:#e7e9ef' data-color='#e7e9ef'></button>"
"<button class='swatch' style='background:#35d07f' data-color='#35d07f'></button>"
"<button class='swatch' style='background:#438cff' data-color='#438cff'></button>"
"<span class='color-preview' style='background:#e7e9ef'></span></div></div></div>"
"<div class='card'>"
"<div class='row'><div><div class='name'>Line</div></div><div class='switch' role='switch'></div></div>"
"<div class='color-row'><div><div class='name'>Line color</div></div><div class='palette-wrap' data-palette='line'>"
"<button class='swatch active' style='background:#54a8ff' data-color='#54a8ff'></button>"
"<button class='swatch' style='background:#35d07f' data-color='#35d07f'></button>"
"<span class='color-preview' style='background:#54a8ff'></span></div></div></div>"
"</section>"
"<section class='content hidden' id='misc-panel'>"
"<div class='card'><div class='row'><div><div class='name'>Overlay</div></div>"
"<div class='switch' id='overlay-switch' role='switch'></div></div></div></section>"
"</main></div>"
"<script>"
"const tabs=[...document.querySelectorAll('.tab')];"
"tabs.forEach(tab=>tab.addEventListener('click',()=>{"
"tabs.forEach(t=>t.classList.toggle('active',t===tab));"
"document.querySelectorAll('.content').forEach(p=>p.classList.add('hidden'));"
"document.getElementById(tab.dataset.tab+'-panel').classList.remove('hidden');"
"document.getElementById('page-title').textContent=tab.dataset.tab==='esp'?'ESP':tab.dataset.tab==='misc'?'Misc':'Trigger';"
"}));"
"document.querySelectorAll('.switch').forEach(sw=>{sw.addEventListener('click',()=>sw.classList.toggle('on'));});"
"document.querySelectorAll('.choice').forEach(btn=>btn.addEventListener('click',()=>{btn.parentElement.querySelectorAll('.choice').forEach(b=>b.classList.toggle('selected',b===btn));}));"
"document.querySelectorAll('.palette-wrap').forEach(pal=>{const prev=pal.querySelector('.color-preview');const sw=[...pal.querySelectorAll('.swatch')];sw.forEach(s=>s.addEventListener('click',()=>{prev.style.background=s.dataset.color;prev.setAttribute('style','background:'+s.dataset.color);sw.forEach(x=>x.classList.toggle('active',x===s));}));});"
"document.querySelectorAll('[data-range]').forEach(r=>{const o=document.querySelector('[data-value=\"'+r.dataset.range+'\"]');const u=()=>o.textContent=r.value+(r.dataset.suffix||'');r.addEventListener('input',u);u();});"
"document.getElementById('close-btn').addEventListener('click',()=>{window.__toggle();});"
"function colorHex(n){const p=document.querySelector('[data-palette=\"'+n+'\"] .color-preview');const st=p?.getAttribute('style')||'';const m=st.match(/#([0-9a-fA-F]{6})/);return m?m[1]:'ffffff';}"
"function boolOf(n){for(const r of document.querySelectorAll('.row')){if(r.querySelector('.name')?.textContent.trim()===n)return r.querySelector('.switch')?.classList.contains('on')||false;}return false;}"
"function choiceName(){const b=document.querySelector('.select-wrap .choice.selected');return b?b.textContent.trim():'Head';}"
"function pushConfig(){const c={triggerBot:boolOf('Trigger Bot'),targetBone:choiceName()==='Body'?1:0,fov:+(document.querySelector('[data-range=\"fov\"]')?.value||45),smooth:+(document.querySelector('[data-range=\"smooth\"]')?.value||35),visibleCheck:boolOf('Visible Check'),box:boolOf('Box'),skeleton:boolOf('Skeleton'),line:boolOf('Line'),colorBox:colorHex('box'),colorSkeleton:colorHex('skeleton'),colorLine:colorHex('line'),overlay:document.querySelector('#overlay-switch')?.classList.contains('on')||false};if(window.webkit?.messageHandlers?.cf)window.webkit.messageHandlers.cf.postMessage(c);}"
"document.querySelectorAll('input,.switch,.choice,.swatch').forEach(el=>{el.addEventListener('click',()=>setTimeout(pushConfig,0));el.addEventListener('input',()=>setTimeout(pushConfig,0));});"
"pushConfig();"
"window.__toggle=function(){const w=document.getElementById('menu-window');if(w)w.classList.toggle('closed');};"
"</script></body></html>";

#pragma mark - Config

typedef struct {
    bool triggerBot; int targetBone; int fov; int smooth; bool visibleCheck;
    bool box, skeleton, line;
    uint32_t colorBox, colorSkeleton, colorLine;
    bool hideFromRecording;
} CFConfig;

static CFConfig g_cfg = {
    .triggerBot=false,.targetBone=0,.fov=45,.smooth=35,.visibleCheck=false,
    .box=true,.skeleton=true,.line=false,
    .colorBox=0xef4655,.colorSkeleton=0xe7e9ef,.colorLine=0x54a8ff,
    .hideFromRecording=false
};

static UIColor *colorHex(uint32_t h) {
    return [UIColor colorWithRed:((h>>16)&255)/255.0 green:((h>>8)&255)/255.0 blue:(h&255)/255.0 alpha:1];
}

#pragma mark - il2cpp API

typedef void* (*fn_domain_get)(void);
typedef void* (*fn_class_from_name)(void*, const char*, const char*);
typedef void* (*fn_method_from_name)(void*, const char*, int);
typedef void* (*fn_runtime_invoke)(void*, void*, void**, void**);
typedef void* (*fn_object_new)(void*);
typedef void  (*fn_field_get_value)(void*, void*, void*);
typedef void* (*fn_class_get_field_from_name)(void*, const char*);

static fn_domain_get p_domain_get;
static fn_class_from_name p_class_from_name;
static fn_method_from_name p_method_from_name;
static fn_runtime_invoke p_runtime_invoke;
static fn_object_new p_object_new;
static fn_field_get_value p_field_get_value;
static fn_class_get_field_from_name p_class_get_field_from_name;

static void load_il2cpp(void) {
    void *u = RTLD_DEFAULT;
    p_domain_get = dlsym(u, "il2cpp_domain_get");
    p_class_from_name = dlsym(u, "il2cpp_class_from_name");
    p_method_from_name = dlsym(u, "il2cpp_class_get_method_from_name");
    p_runtime_invoke = dlsym(u, "il2cpp_runtime_invoke");
    p_object_new = dlsym(u, "il2cpp_object_new");
    p_field_get_value = dlsym(u, "il2cpp_field_get_value");
    p_class_get_field_from_name = dlsym(u, "il2cpp_class_get_field_from_name");
}

static void* cls(const char *ns, const char *n) {
    return p_class_from_name ? p_class_from_name(p_domain_get(), ns, n) : NULL;
}
static void* mth(void *c, const char *n, int argc) {
    return p_method_from_name ? p_method_from_name(c, n, argc) : NULL;
}
static void* invoke(void *m, void *o, void **p) {
    return (m && p_runtime_invoke) ? p_runtime_invoke(m, o, p, NULL) : NULL;
}

#pragma mark - Vector3 / Transform

typedef struct { float x, y, z; } Vector3;

static Vector3 tf_pos(void *t) {
    Vector3 r = {0,0,0};
    if (!t) return r;
    void *c = cls("UnityEngine", "Transform");
    void *m = mth(c, "get_position", 0);
    void *v = invoke(m, t, NULL);
    if (v) r = *(Vector3*)v;
    return r;
}
static Vector3 w2s(void *cam, Vector3 w) {
    Vector3 r = {0,0,0};
    if (!cam) return r;
    void *c = cls("UnityEngine", "Camera");
    void *m = mth(c, "WorldToScreenPoint", 1);
    void *args[1] = { &w };
    void *v = invoke(m, cam, args);
    if (v) r = *(Vector3*)v;
    return r;
}

#pragma mark - Game

static void* player_manager(void) {
    void *pm = cls("Axlebolt.Standoff.Player", "PlayerManager");
    if (!pm) return NULL;
    void *lm = mth(pm, "get_HGGHFBCAGEEGBDH", 0);
    return lm ? invoke(lm, NULL, NULL) : NULL;
}
static void* local_player(void) {
    void *pm = player_manager();
    if (!pm) return NULL;
    void *pc = cls("Axlebolt.Standoff.Player", "PlayerManager");
    void *m = mth(pc, "get_HEHGCFGHADFHHGH", 0);
    return m ? invoke(m, pm, NULL) : NULL;
}
static void* camera_obj(void) {
    void *mc = cls("Axlebolt.Standoff.Player", "PlayerMainCamera");
    if (!mc) return NULL;
    void *sm = mth(mc, "get_HGGHFBCAGEEGBDH", 0);
    void *cam = sm ? invoke(sm, NULL, NULL) : NULL;
    if (!cam) return NULL;
    void *gm = mth(mc, "get_CBCAFCBCCBHHBHB", 0);
    return gm ? invoke(gm, cam, NULL) : NULL;
}

static void iterate_players(void (^cb)(void *player)) {
    void *pm = player_manager();
    if (!pm) return;
    void *pc = cls("Axlebolt.Standoff.Player", "PlayerManager");
    void *getList = mth(pc, "get_CEADFCHEGGGDHC", 0);
    if (!getList) return;
    void *set = invoke(getList, pm, NULL);
    if (!set) return;
    void *setCls = *(void**)set;
    void *getEnum = mth(setCls, "GetEnumerator", 0);
    void *en = invoke(getEnum, set, NULL);
    if (!en) return;
    void *enCls = *(void**)en;
    void *moveNext = mth(enCls, "MoveNext", 0);
    void *getCur = mth(enCls, "get_Current", 0);
    while (moveNext && invoke(moveNext, en, NULL)) {
        void *cur = getCur ? invoke(getCur, en, NULL) : NULL;
        if (cur) cb(cur);
    }
}

#pragma mark - BipedMap

static const uintptr_t kBoneOff[19] = {
    0x18,0x20,0x28,0x30,0x38,0x40,0x48,0x50,
    0x58,0x60,0x68,0x70,0x78,0x80,0x88,0x90,
    0x98,0xA0,0xA8
};
static const int kPairs[18][2] = {
    {0,1},{1,2},{2,3},{3,12},{3,4},{3,8},
    {4,5},{5,6},{6,7},{8,9},{9,10},{10,11},
    {12,13},{13,14},{14,15},{12,16},{16,17},{17,18}
};
static void* biped(void *p) {
    return p ? *(void**)((char*)p + 0x30) : NULL;
}

#pragma mark - Overlays

static UIWindow *g_drawWin, *g_menuWin;
static CAShapeLayer *g_boxLayer, *g_skelLayer, *g_lineLayer;
static WKWebView *g_web;
static CADisplayLink *g_link;

static void hide_rec(UIWindow *w, BOOL hide) {
    if (!w) return;
    SEL s = NSSelectorFromString(@"setSecureTextEntry:");
    if ([w.layer respondsToSelector:s])
        ((void(*)(id,SEL,BOOL))objc_msgSend)(w.layer, s, hide);
}
static void apply_rec_hide(void) {
    hide_rec(g_drawWin, g_cfg.hideFromRecording);
    hide_rec(g_menuWin, g_cfg.hideFromRecording);
}

@interface CFBridge : NSObject <WKScriptMessageHandler> @end
@implementation CFBridge
- (void)userContentController:(WKUserContentController*)ucc didReceiveScriptMessage:(WKScriptMessage*)msg {
    if (![msg.name isEqualToString:@"cf"]) return;
    NSDictionary *d = msg.body;
    if (![d isKindOfClass:NSDictionary.class]) return;
    g_cfg.triggerBot = [d[@"triggerBot"] boolValue];
    g_cfg.targetBone = [d[@"targetBone"] intValue];
    g_cfg.fov = [d[@"fov"] intValue];
    g_cfg.smooth = [d[@"smooth"] intValue];
    g_cfg.visibleCheck = [d[@"visibleCheck"] boolValue];
    g_cfg.box = [d[@"box"] boolValue];
    g_cfg.skeleton = [d[@"skeleton"] boolValue];
    g_cfg.line = [d[@"line"] boolValue];
    g_cfg.colorBox = (uint32_t)strtoul([d[@"colorBox"] UTF8String],NULL,16);
    g_cfg.colorSkeleton = (uint32_t)strtoul([d[@"colorSkeleton"] UTF8String],NULL,16);
    g_cfg.colorLine = (uint32_t)strtoul([d[@"colorLine"] UTF8String],NULL,16);
    g_cfg.hideFromRecording = [d[@"overlay"] boolValue];
    apply_rec_hide();
}
@end

static void toggle_menu(void) {
    if (g_web) [g_web evaluateJavaScript:@"window.__toggle&&window.__toggle();" completionHandler:nil];
}

@interface CFMenuHelper : NSObject @end
@implementation CFMenuHelper
+ (void)onTap3x2:(UITapGestureRecognizer*)g {
    if (g.state != UIGestureRecognizerStateEnded) return;
    CGPoint p = [g locationInView:g.view];
    CGRect b = g.view.bounds;
    if (fabs(p.x - CGRectGetMidX(b)) > b.size.width*0.25) return;
    if (fabs(p.y - CGRectGetMidY(b)) > b.size.height*0.25) return;
    toggle_menu();
}
@end

static void install_gesture(UIWindow *w) {
    static UITapGestureRecognizer *t;
    if (t || !w) return;
    t = [[UITapGestureRecognizer alloc] initWithTarget:[CFMenuHelper class] action:@selector(onTap3x2:)];
    t.numberOfTouchesRequired = 3;
    t.numberOfTapsRequired = 2;
    t.cancelsTouchesInView = NO;
    t.delaysTouchesBegan = NO;
    [w addGestureRecognizer:t];
}

static void create_draw(void) {
    g_drawWin = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    g_drawWin.windowLevel = UIWindowLevelAlert + 0;
    g_drawWin.backgroundColor = UIColor.clearColor;
    g_drawWin.userInteractionEnabled = NO;
    g_drawWin.rootViewController = [UIViewController new];
    g_drawWin.rootViewController.view.backgroundColor = UIColor.clearColor;

    g_boxLayer = [CAShapeLayer layer]; g_boxLayer.frame = g_drawWin.bounds;
    g_boxLayer.fillColor = UIColor.clearColor.CGColor; g_boxLayer.lineWidth = 1.5;
    g_skelLayer = [CAShapeLayer layer]; g_skelLayer.frame = g_drawWin.bounds;
    g_skelLayer.fillColor = UIColor.clearColor.CGColor; g_skelLayer.lineWidth = 1.2;
    g_lineLayer = [CAShapeLayer layer]; g_lineLayer.frame = g_drawWin.bounds;
    g_lineLayer.fillColor = UIColor.clearColor.CGColor; g_lineLayer.lineWidth = 1.2;

    [g_drawWin.rootViewController.view.layer addSublayer:g_boxLayer];
    [g_drawWin.rootViewController.view.layer addSublayer:g_skelLayer];
    [g_drawWin.rootViewController.view.layer addSublayer:g_lineLayer];
    [g_drawWin makeKeyAndVisible];
}

static void create_menu(void) {
    g_menuWin = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    g_menuWin.windowLevel = UIWindowLevelAlert + 1;
    g_menuWin.backgroundColor = UIColor.clearColor;
    g_menuWin.userInteractionEnabled = YES;
    g_menuWin.rootViewController = [UIViewController new];
    g_menuWin.rootViewController.view.backgroundColor = UIColor.clearColor;

    WKWebViewConfiguration *wc = [WKWebViewConfiguration new];
    WKUserContentController *ucc = [WKUserContentController new];
    [ucc addScriptMessageHandler:[CFBridge new] name:@"cf"];
    wc.userContentController = ucc;

    g_web = [[WKWebView alloc] initWithFrame:UIScreen.mainScreen.bounds configuration:wc];
    g_web.backgroundColor = UIColor.clearColor;
    g_web.opaque = NO;
    g_web.scrollView.scrollEnabled = NO;
    g_web.userInteractionEnabled = YES;

    [g_web loadHTMLString:kHTML baseURL:nil];
    [g_menuWin.rootViewController.view addSubview:g_web];
    [g_menuWin makeKeyAndVisible];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 500*NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
        [g_web evaluateJavaScript:@"window.__toggle&&window.__toggle();" completionHandler:nil];
    });
}

#pragma mark - Aim

static void tf_look_at(void *tf, Vector3 world) {
    if (!tf) return;
    void *c = cls("UnityEngine", "Transform");
    void *m = mth(c, "LookAt", 1);
    if (!m) return;
    void *args[1] = { &world };
    invoke(m, tf, args);
}
static void* camera_transform(void *cam) {
    if (!cam) return NULL;
    void *cc = cls("UnityEngine", "Camera");
    void *m = mth(cc, "get_transform", 0);
    return m ? invoke(m, cam, NULL) : NULL;
}
static float angle_between(Vector3 a, Vector3 b) {
    float dot = a.x*b.x + a.y*b.y + a.z*b.z;
    float ma = sqrtf(a.x*a.x+a.y*a.y+a.z*a.z);
    float mb = sqrtf(b.x*b.x+b.y*b.y+b.z*b.z);
    if (ma < 1e-4f || mb < 1e-4f) return 180.0f;
    float c = dot/(ma*mb);
    if (c > 1.0f) c = 1.0f;
    if (c < -1.0f) c = -1.0f;
    return acosf(c) * 180.0f / (float)M_PI;
}

static void run_aim(void) {
    if (!g_cfg.triggerBot) return;
    void *cam = camera_obj();
    if (!cam) return;
    void *camTf = camera_transform(cam);
    if (!camTf) return;

    Vector3 camPos = tf_pos(camTf);
    void *c = cls("UnityEngine", "Transform");
    void *mfwd = mth(c, "get_forward", 0);
    Vector3 fwd = {0,0,0};
    if (mfwd) {
        void *v = invoke(mfwd, camTf, NULL);
        if (v) fwd = *(Vector3*)v;
    }

    void *local = local_player();
    int localTeam = -1;
    if (local) localTeam = (int)((uint8_t*)local)[0x59];

    float bestAngle = (float)g_cfg.fov;
    void *bestPlayer = NULL;
    Vector3 bestPos = {0,0,0};

    iterate_players(^(void *player) {
        if (player == local) return;
        int team = (int)((uint8_t*)player)[0x59];
        if (localTeam >= 0 && team == localTeam) return;

        void *b = biped(player);
        if (!b) return;
        uintptr_t off = g_cfg.targetBone ? 0x28 : 0x18;
        void *tf = *(void**)((char*)b + off);
        Vector3 wp = tf_pos(tf);
        Vector3 dir = { wp.x - camPos.x, wp.y - camPos.y, wp.z - camPos.z };
        float ang = angle_between(fwd, dir);
        if (ang < bestAngle) { bestAngle = ang; bestPlayer = player; bestPos = wp; }
    });

    if (!bestPlayer) return;

    static Vector3 last = {0,0,0};
    static BOOL hasLast = NO;
    if (!hasLast) { last = bestPos; hasLast = YES; }
    float t = 1.0f - (g_cfg.smooth / 100.0f);
    if (t < 0.05f) t = 0.05f;

    Vector3 aim = {
        last.x + (bestPos.x - last.x) * t,
        last.y + (bestPos.y - last.y) * t,
        last.z + (bestPos.z - last.z) * t
    };
    last = aim;
    tf_look_at(camTf, aim);
}

#pragma mark - ESP

static void draw_tick(void) {
    if (!g_boxLayer) return;
    run_aim();

    UIBezierPath *pBox  = [UIBezierPath bezierPath];
    UIBezierPath *pSkel = [UIBezierPath bezierPath];
    UIBezierPath *pLine = [UIBezierPath bezierPath];

    if (g_cfg.box || g_cfg.skeleton || g_cfg.line) {
        void *cam = camera_obj();
        if (cam) {
            void *local = local_player();
            int localTeam = -1;
            if (local) localTeam = (int)((uint8_t*)local)[0x59];
            CGFloat H = UIScreen.mainScreen.bounds.size.height;
            CGFloat W = UIScreen.mainScreen.bounds.size.width;

            iterate_players(^(void *player) {
                if (player == local) return;
                int team = (int)((uint8_t*)player)[0x59];
                if (localTeam >= 0 && team == localTeam) return;
                void *b = biped(player);
                if (!b) return;
                CGPoint pts[19]; BOOL ok[19];
                for (int i = 0; i < 19; i++) {
                    void *tf = *(void**)((char*)b + kBoneOff[i]);
                    Vector3 wp = tf_pos(tf);
                    Vector3 sp = w2s(cam, wp);
                    pts[i] = CGPointMake(sp.x, H - sp.y);
                    ok[i] = (sp.z > 0.01f);
                }
                if (g_cfg.skeleton) {
                    for (int i = 0; i < 18; i++) {
                        int a = kPairs[i][0], bb = kPairs[i][1];
                        if (!ok[a] || !ok[bb]) continue;
                        [pSkel moveToPoint:pts[a]];
                        [pSkel addLineToPoint:pts[bb]];
                    }
                }
                if (g_cfg.box) {
                    float minx=1e9f, maxx=-1e9f, miny=1e9f, maxy=-1e9f;
                    for (int i = 0; i < 19; i++) {
                        if (!ok[i]) continue;
                        if (pts[i].x<minx) minx=pts[i].x;
                        if (pts[i].x>maxx) maxx=pts[i].x;
                        if (pts[i].y<miny) miny=pts[i].y;
                        if (pts[i].y>maxy) maxy=pts[i].y;
                    }
                    if (maxx>minx && maxy>miny) {
                        [pBox moveToPoint:CGPointMake(minx,miny)];
                        [pBox addLineToPoint:CGPointMake(maxx,miny)];
                        [pBox addLineToPoint:CGPointMake(maxx,maxy)];
                        [pBox addLineToPoint:CGPointMake(minx,maxy)];
                        [pBox closePath];
                    }
                }
                if (g_cfg.line && ok[0]) {
                    [pLine moveToPoint:CGPointMake(W/2,H)];
                    [pLine addLineToPoint:pts[0]];
                }
            });
        }
    }

    g_boxLayer.path  = pBox.CGPath;
    g_skelLayer.path = pSkel.CGPath;
    g_lineLayer.path = pLine.CGPath;
    g_boxLayer.strokeColor  = colorHex(g_cfg.colorBox).CGColor;
    g_skelLayer.strokeColor = colorHex(g_cfg.colorSkeleton).CGColor;
    g_lineLayer.strokeColor = colorHex(g_cfg.colorLine).CGColor;
}

static void start_loop(void) {
    g_link = [CADisplayLink displayLinkWithTarget:[NSBlockOperation blockOperationWithBlock:^{ draw_tick(); }]
                                         selector:@selector(main)];
    [g_link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
    g_link.preferredFramesPerSecond = 30;
}

#pragma mark - Entry

__attribute__((constructor))
static void cf_init(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 5*NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        load_il2cpp();
        UIWindow *gameWin = UIApplication.sharedApplication.windows.firstObject;
        install_gesture(gameWin);
        create_draw();
        create_menu();
        apply_rec_hide();
        start_loop();
    });
}
