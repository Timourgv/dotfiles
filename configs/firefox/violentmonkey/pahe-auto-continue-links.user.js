// ==UserScript==
// @name               Pahe - Auto continue links
// @namespace          https://greasyfork.org/users/821661
// @version            1.35.4
// @description        Auto-continues shortlinks (pahe and similar hosts): clicks continue/download buttons, speeds up timers, and stores reached destinations on Cloudflare Worker for instant next-time access.
// @author             hdyzen
//
// From: Shortlinks
// @match              https://tpi.li/*
// @match              https://oii.la/*
// @match              https://srnky.com/*
// @match              https://clksz.com/*
// @match              https://aii.sh/*
//
// @match              https://financeehelp.com/*
// @match              https://cloudhostt.com/*
// @match              https://mortgageln.com/*
// @match              https://linegee.net/*
// @match              https://financeguidz.com/*
// @match              https://techbixby.com/*
// @match              https://loanbixby.com/*
//
// @match              https://intercelestial.com/*
// @match              https://pahe.plus/*
// @match              https://pahe.ink/*
//
// @match              https://ouo.io/*
// @match              https://ouo.press/*
//
// @match              https://aradmag.online/*
// @match              https://cloud.unblockedgames.world/*
// @match              https://fc-lc.xyz/*
// @match              https://jobzhub.store/*
// @match              https://oii.io/*
// @match              https://aknewz.xyz/*
// @match              https://toolskitpro.net/*
// @match              https://uiil.ink/*
// @match              https://coinclix.co/*
// @match              https://geekgrove.net/*
// @match              https://www.google.com/url?*
// @match              https://toolkit.inshorturl.com/*
// @match              https://mahitimanch.in/*
// @match              https://inshorturl.in/*
// @match              https://blog.adlink.click/*
// @match              https://bit.ly/*
// @match              https://adfoc.us/*
// @match              https://speedy-links.com/*
// @match              https://nerventualken.com/captcha?urid=*
// @match              https://linkvertise.com/*
// @match              https://app.khaddavi.net/*
// @match              https://sfl.gl/*
// @match              https://link4m.net/*
// @match              https://f95zone.to/*
// @match              https://online-fix.me/*
// @match              https://link.snipcash.com/*
// @match              https://fdsite.lat/*
// @match              https://topshare.in/*
// @match              https://psarips.is/*
// @match              https://get-to.link/*
// @match              https://no-bots-allowed.org/*
// @match              https://fileroy.com/*
// @match              https://en.thenaukriadda.in/*
// @match              https://filesyard.com/*
// @match              https://www.keeplinks.org/*
// @match              https://flycutlink.com/*
// @match              https://pixq.online/*
// @match              https://xdue.online/*
// @match              https://www.sub2get.com/*
// @match              https://www.uploadedpremiumlink.net/*
// 
// @match              https://mtc1.thehiddenatlas.in/*
// @match              https://mtc1.questain.com/*
// 
// @match              https://shortxlinks.com/*
// @match              https://mtc1.higgsdominorpapk.com/*
// @match              https://mtc1.jobyojna.com/*
// 
// @match              https://echo.cararabic.com/*
// @match              https://prime.poetryinurdu.pk/*
// @match              https://esladvice.com/*
// @match              https://noble.resultlogin.com.bd/*
// @match              https://noble.ogrenciyardim.net/*
// @match              https://biosjourney.com/*
// @match              https://echo.infotipsnet.com/*
// 
// @match              https://shortlink.click/*
// @match              https://imagec.at/*
// 
// @match              https://linkjust.com/*
// @match              https://primepropertynow.com/*
// 
// @match              https://blog.linksflys.com/*
// @match              https://jobs.jobsady.com/*
// 
// @match              https://shrinkme.click/*
// @match              https://themezon.net/*
// @match              https://themepluginblog.com/*
// 
// @match              https://alpharede.com/*
// @match              https://forumdinheiro.com/*
// @match              https://guis2.com/*
// @match              https://horoscopeonday.com/*
// 
// @match              https://en.mrproblogger.com/*
// @match              https://horrorpay.online/*
// @match              https://icutlink.com/*
// 
// @match              https://astrorede.com/*
// @match              https://app.lovemodz.space/*
// 
// @match              https://premium.hairmova.com/*
// @match              https://product.hairmova.com/*
// @match              https://business.hairmova.com/*
// 
// @match              https://gplinks.co/*
// @match              https://skrresults.com/*
// 
// @match              https://boost.ink/*
// @match              https://bst.gg/*
// @match              https://rekonise.com/*
// 
// @match              https://exeygo.com/*
// @match              https://exe-links.com/*
// @match              https://exe-urls.com/*
// @match              https://exego.app/*
// @match              https://exnion.com/*
// 
// @match              https://cuttty.com/*
// @match              https://cety.app/*
// @match              https://cutlink.net/*
// @match              https://cutnet.net/*
// @match              https://cuttlinks.com/*
// 
// @match              https://lnbz.la/*
// @match              https://lnbzi.com/*
// @match              https://avnsgames.com/*
// 
// @match              https://invest.datapendidikan.com/*
// @match              https://crm.urlwebsite.com/*
// @match              https://go.fakta.id/*
// @match              https://safelinkearn.com/*
// @match              https://www.mirrored.to/*
// 
// @match              https://xut.io/*
// @match              https://textfrog.com/*
// @match              https://eduify.app/*
// @match              https://gamescrate.app/*
// 
// From: Hosts
// @match              https://www.filecrypt.cc/*
// @match              https://filecrypt.cc/*
// @match              https://usersdrive.com/*
// @match              https://nitroflare.com/*
// @match              https://megaup.net/*
// @match              https://download.megaup.net/*
// @match              https://ddownload.com/*
// @match              https://fileserve.com/*
// @match              https://katfile.co/*
// @match              https://vexfile.com/*
// @match              https://filespayouts.com/*
// @match              https://modsfire.com/*
// @match              https://www.file-upload.org/*
// @match              https://upfilesgo.com/*
// @match              https://safefileku.com/*
// @match              https://uploadrar.com/*
// @match              https://uploady.io/*
// @match              https://apkadmin.com/*
// @match              https://www.up-4ever.net/*
// @match              https://zdrive.to/*
// @match              https://cloudfam.io/*
// @match              https://www.nexusmods.com/*
// @match              https://rapidgator.net/*
// @match              https://down.mdiaload.com/*
// @match              https://fuckingfast.co/*
// @match              https://anon.to/*
// @match              https://devuploads.com/*
// @match              https://datavaults.co/*
// @match              https://filestore.me/*
// @match              https://datanodes.to/*
// @match              https://filekeeper.net/*
// @match              https://dailyuploads.net/*
// 
// @run-at             document-start
// @icon               https://www.google.com/s2/favicons?domain=pahe.ink
// 
// @grant              GM_xmlhttpRequest
// @grant              GM_getValue
// @grant              GM_setValue
// @grant              GM_deleteValue
// @grant              GM_addValueChangeListener
// @grant              GM_removeValueChangeListener
// @grant              GM_registerMenuCommand
// @grant              GM_openInTab
// @grant              GM_info
// @grant              unsafeWindow
// @grant              window.close
// 
// @connect            shortlinks.zencore.fun
// @connect            intercelestial.com
// @connect            tpi.li
// @connect            oii.la
// @connect            srnky.com
// @connect            clksz.com
// @connect            aii.sh
//
// @copyright          2024-2026 hdyzen (andradeatdev) — https://github.com/andradeatdev/auto-continue-shortlinks/
// @license            GPL-3.0
// @homepageURL        https://github.com/andradeatdev/auto-continue-shortlinks/
// @downloadURL https://update.greasyfork.org/scripts/593212/Pahe%20-%20Auto%20continue%20links.user.js
// @updateURL https://update.greasyfork.org/scripts/593212/Pahe%20-%20Auto%20continue%20links.meta.js
// ==/UserScript==

// Copyright (C) 2026 hdyzen (andradeatdev). This script is free software:
// you may copy, modify and redistribute it only under the GNU General Public
// License v3. Source and this notice must be kept intact (GPL-3.0, §4–§5).

const win = typeof unsafeWindow === "undefined" ? globalThis : unsafeWindow;

// ===== L0 — base: safe, handle, matcher, ctx, storage, config, net =====

const safe = {
    run(fn, spec = {}) {
        const { onError = console.error } = spec;
        const fail = (error) => { onError(error); };

        try {
            const result = fn();
            return typeof result?.then === "function" ? result.then(undefined, fail) : result;
        } catch (error) {
            fail(error);
        }
    },

    url(value, base = location.href) {
        if (typeof value !== "string" || !value) return;
        return this.run(() => {
            const url = new URL(value, base);
            return url.protocol === "https:" || url.protocol === "http:" ? url.href : undefined;
        }, { onError: () => { } });
    },

    sleep(ms) {
        return new Promise(resolve => setTimeout(resolve, ms));
    },
};

const handle = {
    make(input = {}) {
        const { stop = () => { }, done = Promise.resolve(), applied = true } = input;
        let isStopped = false;

        return {
            done,
            applied,
            stop() {
                if (isStopped) return;
                isStopped = true;
                safe.run(stop);
            },
        };
    },

    join(handles) {
        return handle.make({
            done: Promise.all(handles.map(h => h.done)),
            applied: handles.every(item => item.applied),
            stop: () => { for (const item of handles) item.stop(); },
        });
    },
};

const ctx = {
    store: new Map(),

    of(name, init) {
        if (!this.store.has(name)) this.store.set(name, init ?? {});
        return this.store.get(name);
    },
};

const matcher = {
    value(actual, expected, { exact = false } = {}) {
        if (typeof expected === "function") return Boolean(expected(actual));

        if (typeof actual === "string" && expected instanceof RegExp) {
            expected.lastIndex = 0;
            return expected.test(actual);
        }

        if (!exact && typeof actual === "string" && typeof expected === "string") {
            return Boolean(expected) && actual.includes(expected);
        }

        return actual === expected;
    },

    text(actual, expected) {
        if (this.nil(expected)) return true;

        if (typeof expected === "object" && !(expected instanceof RegExp)) {
            const { includes, excludes } = expected;
            if (includes && !matcher.value(actual, includes)) return false;
            if (excludes && matcher.value(actual, excludes)) return false;
            return true;
        }

        return matcher.value(actual, expected);
    },

    attrs(node, attrs) {
        if (this.nil(attrs)) return true;
        return Object.entries(attrs).every(([name, expected]) => {
            if (expected === true) return node.hasAttribute(name);
            if (expected === false) return !node.hasAttribute(name);
            return matcher.value(node.getAttribute(name), expected);
        });
    },

    props(node, props) {
        if (this.nil(props)) return true;
        return Object.entries(props).every(([key, expected]) => matcher.value(node[key], expected));
    },

    css(node, css) {
        if (this.nil(css)) return true;
        const style = getComputedStyle(node);
        return Object.entries(css).every(([key, value]) => style[key] === value);
    },

    is(node, selector) {
        return typeof node?.matches === "function" && node.matches(selector);
    },

    visibility(node, visible) {
        if (this.nil(visible)) return true;
        return node.checkVisibility({ visibilityProperty: true, opacityProperty: true }) === visible;
    },

    node(node, options) {
        if (this.nil(options)) return true;
        if (typeof options === "string") return this.is(node, options);
        const { is, not, attrs, props, text, visible, css, when } = options;

        const checks = [
            [!this.nil(is), () => !this.is(node, is)],
            [!this.nil(not), () => this.is(node, not)],
            [!this.nil(attrs), () => !this.attrs(node, attrs)],
            [!this.nil(props), () => !this.props(node, props)],
            [!this.nil(text), () => !this.text(node.textContent, text)],
            [typeof visible === "boolean", () => !this.visibility(node, visible)],
            [!this.nil(css), () => !this.css(node, css)],
            [!this.nil(when), () => !when(node)],
        ];

        return checks.every(([enabled, test]) => !enabled || !test());
    },

    source(fn) {
        return typeof fn === "function" ? fn.toString() : "";
    },

    listener({ type, target, text } = {}) {
        return (self, name, handler) =>
            (matcher.nil(type) || matcher.value(name, type, { exact: true }))
            && matcher.node(self, target)
            && (matcher.nil(text) || matcher.text(matcher.source(handler), text));
    },

    nil(value) {
        return value === null || value === undefined;
    },
};

const storage = {
    set(key, value) {
        GM_setValue(key, value);
    },

    get(key, defaultValue) {
        return GM_getValue(key, defaultValue);
    },

    local() {
        return this.scope("@local", location.hostname);
    },

    global() {
        return this.scope("@global");
    },

    scope(ns, bucket) {
        const full = key => bucket === undefined ? `${ns}|${key}` : `${ns}|${bucket}|${key}`;

        const scope = {
            get(key, defaultValue) {
                const value = storage.get(full(key));
                return value ?? defaultValue;
            },

            set(key, value) {
                storage.set(full(key), value);
            },

            remove(key) {
                GM_deleteValue(full(key));
            },

            merge(key, value) {
                scope.set(key, { ...scope.get(key, {}), ...value });
            },

            watch(key, callback) {
                const id = GM_addValueChangeListener(full(key), (_name, before, after, remote) => {
                    if (JSON.stringify(before) === JSON.stringify(after)) return;
                    callback(after, before, remote);
                });

                return handle.make({
                    stop: () => {
                        if (typeof GM_removeValueChangeListener === "function") GM_removeValueChangeListener(id);
                    },
                });
            },
        };

        return scope;
    },

    migrate() {
        for (const ns of ["@local", "@global"]) {
            const root = this.get(ns);
            if (!root) continue;

            const copy = (prefix, values = {}) => {
                const entries = Object.entries(values);
                for (const [key, value] of entries) {
                    const name = `${prefix}|${key}`;
                    if (!this.get(name)) this.set(name, value);
                }
            };

            if (ns === "@global") copy(ns, root);
            else for (const [host, values] of Object.entries(root)) copy(`${ns}|${host}`, values);

            GM_deleteValue(ns);
        }
    },
};

const config = {
    enabled(name) {
        const global = storage.get(name, true);
        const local = storage.local().get(name, true);
        return global && local;
    },

    get cache() {
        return config.enabled("useCache");
    },
    get continue() {
        return config.enabled("useContinue");
    },
    get patcher() {
        return config.enabled("usePatcher");
    },
};

const net = {
    get(url, spec = {}) {
        return this.request(url, spec);
    },

    post(url, body) {
        return this.request(url, { method: "POST", data: body });
    },

    request(url, spec = {}) {
        if (typeof url !== "string") throw new TypeError("[net.request] Missing `url` argument");

        const { method = "GET", headers = {}, data, timeout, overrideMimeType, responseType = "text", anonymous } = spec;

        const fail = (reason) => ({
            ok: false,
            status: 0,
            url,
            error: new Error(`[net.request] ${reason}: ${url}`),
        });

        const { promise, resolve } = Promise.withResolvers();

        GM_xmlhttpRequest({
            method,
            url,
            headers,
            responseType,
            data,
            timeout,
            overrideMimeType,
            anonymous,
            onload: (response) => resolve({
                ok: response.status >= 200 && response.status < 300,
                status: response.status,
                url: response.finalUrl ?? url,
                data: response.response,
                raw: response,
            }),
            onerror: (failure) => resolve(fail(failure?.error || "falha de rede")),
            ontimeout: () => resolve(fail("timeout")),
            onabort: () => resolve(fail("abortado")),
        });

        return promise;
    },

    json(method, url, body) {
        return this.request(url, {
            method,
            data: body && JSON.stringify(body),
            headers: { "Content-Type": "application/json" },
            responseType: "json",
        });
    },
};

// ===== L1 — engine: observer, proxy, events, hook, shadow, frame =====

const observer = {
    OPTIONS: { childList: true, subtree: true, attributes: true, characterData: true },
    callbacks: new Set(),
    observer: new MutationObserver((mutations) => { for (const callback of observer.callbacks) safe.run(() => callback(mutations)); }),
    running: false,
    pending: new Set(),
    attached: new WeakSet(),

    observe() {
        if (this.running) return;
        this.running = true;
        this.observer.observe(document.documentElement, this.OPTIONS);

        for (const root of this.pending) this.observer.observe(root, this.OPTIONS);
        this.pending.clear();
    },

    attach(root) {
        if (this.attached.has(root)) return;
        this.attached.add(root);

        if (!this.running) {
            this.pending.add(root);
            return;
        }

        this.observer.observe(root, this.OPTIONS);
    },

    change(callback) {
        this.observe();
        this.callbacks.add(callback);
        return handle.make({ stop: () => this.callbacks.delete(callback) });
    },
};

const proxy = {
    swap(owner, property, install) {
        const own = Object.getOwnPropertyDescriptor(owner, property);
        if (own && !own.configurable) return;

        install(own);

        return () => {
            if (own) Object.defineProperty(owner, property, own);
            else delete owner[property];
        };
    },

    wrap(owner, property, traps, label) {
        const target = owner[property];

        if (typeof target !== "function") {
            console.warn(`[hook.${label}] '${property}' is not a function`);
            return handle.make({ applied: false });
        }

        const proto = target.prototype;
        const isConstructor = Boolean(proto && proto.constructor === target);
        const ctorDesc = isConstructor ? Object.getOwnPropertyDescriptor(proto, "constructor") : undefined;

        const undo = proxy.swap(owner, property, (own) => {
            const wrapped = new Proxy(target, traps);
            proxy.conceal(wrapped, target);

            if (isConstructor) {
                Object.defineProperty(proto, "constructor", {
                    value: wrapped,
                    writable: true,
                    configurable: true,
                    enumerable: false,
                });
            }

            if (own && "value" in own) Object.defineProperty(owner, property, { ...own, value: wrapped });
            else owner[property] = wrapped;
        });

        if (!undo) {
            console.warn(`[hook.${label}] '${property}' is not configurable`);
            return handle.make({ applied: false });
        }

        return handle.make({
            stop: () => {
                undo();

                if (!isConstructor) return;
                if (ctorDesc) Object.defineProperty(proto, "constructor", ctorDesc);
                else delete proto.constructor;
            },
        });
    },

    conceal(fake, original) {
        const bag = ctx.of("conceal");

        bag.originals ??= new WeakMap();
        bag.originals.set(fake, bag.originals.get(original) ?? original);

        if (bag.patched) return;
        bag.patched = true;

        const proto = win.Function.prototype;
        const native = win.Function.prototype.toString;

        const toString = function () {
            return native.call(bag.originals.get(this) ?? this);
        };

        Object.defineProperties(toString, {
            name: { value: "toString", configurable: true },
            length: { value: 0, configurable: true },
        });

        bag.originals.set(toString, native);

        proxy.swap(proto, "toString", (own) => Object.defineProperty(proto, "toString", {
            configurable: true,
            enumerable: own?.enumerable ?? true,
            get: () => toString,
            set: () => { },
        }));
    },
};

const events = {
    MOUSE: new Set(["click", "dblclick", "auxclick", "contextmenu"]),

    classOf(name) {
        if (name.startsWith("pointer")) return win.PointerEvent;
        if (name === "beforeinput") return win.InputEvent;
        if (name.startsWith("key")) return win.KeyboardEvent;
        if (name.startsWith("mouse") || this.MOUSE.has(name)) return win.MouseEvent;
        return win.Event;
    },

    make(name, init) {
        const EventClass = this.classOf(name);
        return new EventClass(name, init);
    },
};

const hook = {
    apply(owner, property, fn) {
        return proxy.wrap(owner, property, {
            apply: (target, self, args) => fn({
                target, self, args,
                call: (next = args) => Reflect.apply(target, self, next),
            }),
        }, "apply");
    },

    construct(owner, property, fn) {
        return proxy.wrap(owner, property, {
            construct: (target, args, self) => fn({
                target, args, self,
                call: (next = args) => Reflect.construct(target, next, self),
            }),
        }, "construct");
    },

    define(owner, property, input) {
        const orig = hook.base(owner, property);
        const { get, set } = input;
        const isConstant = "value" in input;
        const isCustom = isConstant || Boolean(get);

        const undo = proxy.swap(owner, property, () => Object.defineProperty(owner, property, {
            configurable: true,
            enumerable: orig.desc?.enumerable ?? true,
            get() {
                if (!isCustom) return orig.get(this);
                if (isConstant) return input.value;

                return get.call(this, () => orig.get(this), this);
            },
            set(value) {
                if (!set) { orig.set(this, value); return; }

                const setter = (...out) => orig.set(this, out.length > 0 ? out[0] : value);
                set.call(this, value, setter, this);
            },
        }));

        if (!undo) {
            console.warn(`[hook.define] '${property}' is not configurable`);
            return handle.make({ applied: false });
        }

        return handle.make({ stop: undo });
    },

    getter(owner, property, fn) {
        return hook.define(owner, property, { get: (getter, self) => fn(getter, self) });
    },

    setter(owner, property, fn) {
        return hook.define(owner, property, { set: (value, setter, self) => fn(value, setter, self) });
    },

    constant(owner, property, value) {
        return hook.define(owner, property, { value });
    },

    trap(owner, chain, value) {
        const [property, ...rest] = chain.split(".");
        if (!property) return handle.make({ applied: false });

        if (rest.length === 0) return hook.constant(owner, property, value);

        const current = owner[property];
        if (current && typeof current === "object") return hook.trap(current, rest.join("."), value);

        let stored = current;
        const nested = new Set();
        const next = hook.define(owner, property, {
            get: () => stored,
            set: (incoming, setter) => {
                stored = incoming;
                if (incoming && typeof incoming === "object") {
                    setter(incoming);
                    nested.add(hook.trap(incoming, rest.join("."), value));
                } else {
                    setter(incoming);
                }
            },
        });

        return handle.make({
            applied: next.applied,
            stop: () => {
                next.stop();
                for (const item of nested) item.stop();
            },
        });
    },

    base(owner, property) {
        let desc;
        for (let o = owner; o && !desc; o = Object.getPrototypeOf(o)) {
            desc = Object.getOwnPropertyDescriptor(o, property);
        }

        const store = new WeakMap();

        return {
            desc,
            get(self) {
                if (desc?.get) return desc.get.call(self);
                return store.has(self) ? store.get(self) : desc?.value;
            },
            set(self, value) {
                if (desc?.set) desc.set.call(self, value);
                else if (!desc?.get) store.set(self, value);
            },
        };
    },

    fetch(input = {}) {
        const { url = "", value = {} } = input;
        const isMatch = (target) => matcher.text(String(target?.url ?? target), url);

        return proxy.wrap(win, "fetch", {
            apply: (target, self, args) => {
                const [requested] = args;
                return isMatch(requested) ? Promise.resolve(new Response(value)) : Reflect.apply(target, self, args);
            },
        }, "fetch");
    },

    listener(input = {}) {
        const matches = matcher.listener(input);

        return hook.apply(win.EventTarget.prototype, "addEventListener", ({ self, args, call }) => {
            const [name, handler] = args;
            if (!matches(self, name, handler)) return call();
        });
    },

    fire(input = {}) {
        const matches = matcher.listener(input);
        const init = { bubbles: true, cancelable: true, composed: true, view: win, ...input.event };

        return hook.apply(win.EventTarget.prototype, "addEventListener", ({ self, args, call }) => {
            const [name, handler] = args;
            const result = call();

            if (matches(self, name, handler)) {
                queueMicrotask(() => safe.run(() => self.dispatchEvent(events.make(name, init))));
            }

            return result;
        });
    },

    haste(input = {}) {
        const { factor = 0.005, text, ms, when } = input;

        const speed = 1 / (factor || 0.001);
        const realDate = win.Date.now.bind(win.Date);
        const realPerf = win.performance.now.bind(win.performance);

        let isChecking = false;
        const isFast = () => {
            if (!when) return true;
            if (isChecking) return false;

            isChecking = true;
            const result = safe.run(when);
            isChecking = false;

            return Boolean(result);
        };

        const clock = (read) => {
            let realAt = read();
            let virtualAt = realAt;
            let isCurrentFast = false;

            return (nextFast) => {
                const real = read();
                const currentSpeed = isCurrentFast ? speed : 1;

                if (nextFast !== isCurrentFast) {
                    virtualAt += (real - realAt) * currentSpeed;
                    realAt = real;
                    isCurrentFast = nextFast;
                }

                return virtualAt + (real - realAt) * currentSpeed;
            };
        };

        const dateNow = clock(realDate);
        const perfNow = clock(realPerf);

        const shouldScale = (fn, delay) =>
            typeof delay === "number" &&
            (ms === undefined || ms === delay) &&
            matcher.text(String(fn), text);

        const scale = ({ args, call }) => {
            if (shouldScale(args[0], args[1]) && isFast()) args[1] *= factor;
            return call();
        };

        return handle.join([
            hook.apply(win, "setTimeout", scale),
            hook.apply(win, "setInterval", scale),
            hook.apply(win.Date, "now", () => dateNow(isFast())),
            hook.apply(win.performance, "now", () => perfNow(isFast())),
            proxy.wrap(win, "Date", {
                construct: (target, args, newTarget) =>
                    Reflect.construct(target, args.length > 0 ? args : [dateNow(isFast())], newTarget),
                apply: target => new target(dateNow(isFast())).toString(),
            }, "haste"),
        ]);
    },

    mask(target, spec = {}) {
        const { styles, match } = spec;
        const bag = ctx.of("mask", { map: new Map() });

        bag.map.set(target, { styles, match });

        bag.watcher ??= hook.apply(win, "getComputedStyle", ({ args, call }) => {
            const result = call();
            const [node] = args;

            if (!node?.matches) return result;

            const found = bag.map.entries()
                .find(([selector, conf]) => matcher.node(node, { ...conf.match, is: selector }))?.[1];

            if (!found) return result;

            return new Proxy(result, {
                get(computed, prop) {
                    if (Object.hasOwn(found.styles ?? {}, prop)) return found.styles[prop];
                    const value = Reflect.get(computed, prop, computed);
                    return typeof value === "function" ? value.bind(computed) : value;
                },
            });
        });

        return handle.make({
            applied: bag.watcher.applied,
            stop: () => {
                bag.map.delete(target);
                if (bag.map.size > 0) return;

                bag.watcher.stop();
                bag.watcher = undefined;
            },
        });
    },
};

const shadow = {
    roots: new WeakMap(),
    watcher: undefined,

    of(host) {
        return host.shadowRoot || this.roots.get(host);
    },

    capture() {
        if (this.watcher) return this.watcher;

        this.watcher = hook.apply(win.Element.prototype, "attachShadow", ({ self, call }) => {
            const root = call();
            this.roots.set(self, root);
            observer.attach(root);
            return root;
        });

        return this.watcher;
    },

    *select(selector, root = document) {
        const pierce = function* (nodes, parts) {
            if (parts.length === 0) {
                yield* nodes;
                return;
            }

            const [part, ...rest] = parts;

            for (const host of nodes) {
                const inner = shadow.of(host);
                if (!inner) continue;

                observer.attach(inner);
                yield* pierce(inner.querySelectorAll(part), rest);
            }
        };

        if (!selector.includes(">>>")) {
            yield* root.querySelectorAll(selector);
            return;
        }

        shadow.capture();

        const [head, ...tail] = selector.split(">>>").map(part => part.trim());
        yield* pierce(root.querySelectorAll(head), tail);
    },
};

const frame = {
    installers: new Set(),
    seen: new WeakSet(),
    watcher: undefined,

    scope(install) {
        safe.run(() => install(win));
        this.installers.add(install);
        return this.capture();
    },

    visit(frameWin) {
        if (!frameWin || frameWin === win) return;

        const realm = frameWin.Function;
        if (this.seen.has(realm)) return;
        this.seen.add(realm);

        for (const install of this.installers) safe.run(() => install(frameWin));
    },

    capture() {
        if (this.watcher) return this.watcher;

        const methods = [
            [win.Node.prototype, "appendChild"],
            [win.Node.prototype, "insertBefore"],
            [win.Node.prototype, "replaceChild"],

            [win.Element.prototype, "append"],
            [win.Element.prototype, "prepend"],
            [win.Element.prototype, "replaceChildren"],
            [win.Element.prototype, "before"],
            [win.Element.prototype, "after"],
            [win.Element.prototype, "replaceWith"],

            [win.Element.prototype, "insertAdjacentElement"],

            [win.Range.prototype, "insertNode"],
        ];

        const instrument = (node) => {
            if (node instanceof HTMLIFrameElement) visitFrame(node);
            if (typeof node.querySelectorAll !== "function") return;
            for (const ifr of node.querySelectorAll("iframe")) visitFrame(ifr);
        };

        const visitFrame = (iframe) => {
            if (!iframe.isConnected) return;
            const frameWin = iframe.contentWindow;
            this.visit(frameWin);
        };

        this.watcher = handle.join(methods.map(([prototype, method]) => hook.apply(prototype, method, ({ args, call }) => {
            const result = call();
            for (const arg of args) if (arg instanceof Node) instrument(arg);
            return result;
        })));

        return this.watcher;
    },
};

// ===== L2 — API: dom, attr, prop, el, captcha, worker, bypass =====

const dom = {
    watch(selector, handler, spec = {}) {
        const { match, limit = Infinity, root = document } = spec;

        const seen = new WeakSet();

        let handled = 0;
        let isStopped = false;
        let isRunning = false;
        let isDirty = false;

        const { promise: done, resolve: settle } = Promise.withResolvers();

        const visit = async (node) => {
            if (seen.has(node)) return;

            const result = await safe.run(() => handler(node));
            if (result?.stop === true) return watcher.stop();
            if (result?.continue === true) return;

            seen.add(node);
            if (++handled >= limit) watcher.stop();
        };

        const sweep = async () => {
            const found = this.select(selector, { match, root });

            for (const node of found) {
                if (isStopped) break;
                await visit(node);
            }
        };

        const run = async () => {
            if (isStopped) return;
            if (isRunning) { isDirty = true; return; }

            isRunning = true;
            await safe.run(sweep);
            isRunning = false;

            if (isDirty) { isDirty = false; run(); }
        };

        const changes = observer.change(run);

        const watcher = handle.make({
            stop: () => {
                isStopped = true;
                changes.stop();
                settle();
            },
            done,
        });

        run();
        return watcher;
    },

    find(selector, spec = {}) {
        const { match, timeout = 0, root } = spec;
        const { promise, resolve, reject } = Promise.withResolvers();

        let timer;
        let stop = () => { };

        if (timeout > 0) {
            timer = setTimeout(() => {
                stop();
                reject(new Error(`Timeout of ${timeout}ms reached waiting for: ${typeof selector === "string" ? selector : "<element>"}`));
            }, timeout);
        }

        const watcher = this.watch(selector, node => {
            clearTimeout(timer);
            resolve(node);
            return { stop: true };
        }, { match, root });

        stop = () => watcher.stop();

        return promise;
    },

    async finds(selectors, spec = {}) {
        const entries = Object.entries(selectors);
        const nodes = await Promise.all(entries.map(([, target]) => this.find(target, spec)));
        return Object.fromEntries(entries.map(([key], i) => [key, nodes[i]]));
    },

    *select(target, spec = {}) {
        const { match, root = document } = spec;
        const nodes = shadow.select(target, root);

        for (const node of nodes) {
            if (node?.isConnected && matcher.node(node, match)) yield node;
        }
    },
};

const attr = {
    async get(target, name, spec = {}) {
        const { match, timeout } = spec;
        const node = await dom.find(target, { match, timeout });
        return node.getAttribute(name);
    },

    set(target, values, spec = {}) {
        const { limit = 1, match } = spec;

        return dom.watch(target, node => {
            for (const [key, value] of Object.entries(values)) node.setAttribute(key, value);
        }, { limit, match });
    },

    remove(target, names, spec = {}) {
        const list = [names].flat();
        const { limit = 1, match } = spec;
        let remaining = limit;

        return dom.watch(target, node => {
            for (const name of list) node.removeAttribute(name);
            return --remaining <= 0 ? { stop: true } : { continue: true };
        }, { match });
    },
};

const prop = {
    async get(target, name, spec = {}) {
        const { match, timeout } = spec;
        const node = await dom.find(target, { match, timeout });
        return node[name];
    },

    set(target, values, spec = {}) {
        const { limit = 1, match } = spec;

        return dom.watch(target, node => {
            for (const [key, value] of Object.entries(values)) node[key] = value;
        }, { limit, match });
    },

    remove(target, names, spec = {}) {
        const list = [names].flat();
        const { limit = 1, match } = spec;

        return dom.watch(target, node => {
            for (const name of list) delete node[name];
        }, { limit, match });
    },
};

const el = {
    click(target, spec = {}) {
        const { wait = 0, scroll = false, times = 1, event, limit = 1, match } = spec;
        const { behavior = "smooth", block = "center", inline = "center" } = scroll === true ? {} : scroll;
        const init = { bubbles: true, cancelable: true, composed: true, view: win, ...event };
        let remaining = limit;

        return this.handle(target, async (node) => {
            if (wait > 0) {
                await safe.sleep(wait);
                if (!node.isConnected || !matcher.node(node, match)) return { continue: true };
            }

            if (scroll !== false) node.scrollIntoView({ behavior, block, inline });
            for (let i = 0; i < times; i++) node.dispatchEvent(new MouseEvent("click", init));

            return --remaining <= 0 ? { stop: true } : { continue: true };
        }, { match });
    },

    scroll(target, spec = {}) {
        const { behavior = "smooth", block = "center", inline = "center", limit = 1, match } = spec;

        return this.handle(target, node => node.scrollIntoView({ behavior, block, inline }), { limit, match });
    },

    remove(target, spec = {}) {
        const { limit, match } = spec;

        return this.handle(target, node => node.remove(), { limit, match });
    },

    stash(target, spec = {}) {
        const { limit = 1, match } = spec;

        return this.handle(target, node => {
            const wrapper = document.createElement("div");

            wrapper.style.cssText = `
                visibility: hidden !important;
                pointer-events: none !important;
                opacity: 0 !important;
            `;

            document.body.append(wrapper);
            wrapper.append(node);
        }, { limit, match });
    },

    hide(target, spec = {}) {
        const { limit, match, root } = spec;
        const { scopes } = ctx.of("hide", { scopes: new WeakSet() });

        return this.handle(target, node => {
            const scope = node.getRootNode?.() ?? document;

            if (!scopes.has(scope)) {
                const sheet = new CSSStyleSheet();
                sheet.replaceSync("[data-acs-hide] { display: none !important; }");
                scope.adoptedStyleSheets = [...scope.adoptedStyleSheets, sheet];
                scopes.add(scope);
            }

            node.dataset.acsHide = "";
        }, { limit, match, root });
    },

    others(target, spec = {}) {
        const { limit, match, root } = spec;
        const { scopes } = ctx.of("hide", { scopes: new WeakSet() });

        return this.handle(":not(html, body, head, script, style, link, meta)", node => {
            const targets = [...dom.select(target, { match, root })];
            if (targets.length === 0) return { continue: true };

            if (targets.some(t => node === t || node.contains(t) || t.contains(node))) {
                return { continue: true };
            }

            const scope = node.getRootNode?.() ?? document;

            if (!scopes.has(scope)) {
                const sheet = new CSSStyleSheet();
                sheet.replaceSync("[data-acs-hide] { display: none !important; }");
                scope.adoptedStyleSheets = [...scope.adoptedStyleSheets, sheet];
                scopes.add(scope);
            }

            node.dataset.acsHide = "";
        }, { limit, match, root });
    },

    follow(target, spec = {}) {
        const { attr: name = "href", limit = 1, match } = spec;

        return this.handle(target, node => {
            const value = safe.url(node.getAttribute(name));
            if (!value || value === location.href) return { continue: true };
            location.assign(value);
        }, { limit, match: { attrs: { [name]: true }, ...match } });
    },

    handle(target, handler, spec = {}) {
        const { match } = spec;

        if (target instanceof Node) {
            if (!matcher.node(target, match)) return handle.make({ applied: false });

            const done = Promise.resolve(safe.run(() => handler(target)));
            return handle.make({ done });
        }

        return dom.watch(target, handler, spec);
    },
};

const captcha = {
    turnstile(selector) {
        return `:has([name="cf-turnstile-response"][value]) ${selector}`;
    },

    hcaptcha(selector) {
        return `:has([data-hcaptcha-response]:not([data-hcaptcha-response=''])) ${selector}`;
    },

    recaptcha(selector) {
        const poll = (node) => {
            if (node.value === "") return setTimeout(() => poll(node), 500);
            node.dataset.recaptchaSolved = "";
        };

        dom.watch("#g-recaptcha-response", (node) => {
            setTimeout(() => poll(node), 500);
            return { stop: true };
        });

        return `:has(#g-recaptcha-response[data-recaptcha-solved]) ${selector}`;
    },
};

const worker = {
    url: "https://shortlinks.zencore.fun",
    links: {
        find(href) {
            return net.json("GET", `${worker.url}/api/check?url=${encodeURIComponent(href)}`);
        },

        save(href, destination) {
            return net.json("POST", `${worker.url}/api/save`, { shortlink: href, destination });
        },
    },
    titles: {
        save(title, links) {
            return net.json("POST", `${worker.url}/api/titles`, { title, links });
        },

        find(titles) {
            return net.json("POST", `${worker.url}/api/titles/lookup`, { titles });
        },
    },
};

const bypass = {
    SLUG_PATTERN: /^\/[A-Za-z0-9_-]{3,}$/,
    GATE_PATTERN: /^\/r\/[^/]+\/.+$/,
    finalDomains: [
        "send.now",
        "1fichier.com",
        "1024tera.com",
        /^(\w+\.)?gdflix\.(\w+)$/,
        /^(\w+\.)?gdlink\.(\w+)$/,
        "mega.nz",
        "vik1ngfile.site",
        "vikingfile.com",
        "vik1ngf1le.online",
        "pahe.plus",
        "filecrypt.cc",
        "www.filecrypt.cc",
        "ouo.io",
        "ouo.press",
        /^rentry.(org|co)$/,
        "bzzhr.to",
        "pixeldrain.com",
        "workupload.com",
        "datanodes.to",
        "gofile.io",
        "mxdrop.click",
        "uploadhaven.com",
        "flycutlink.com",
        "drive.google.com",
        "driveseed.org",
        "www.mediafire.com",
        "hexload.com",
        "fileserve.com",
        "katfile.com",
        "clicknupload.click",
        "ddownload.com",
        "down.fast-down.com",
        "down.mdiaload.com",
        "usersdrive.com",
        "megaup.net",
        "nitroflare.com",
        "modsfire.com",
        "controlc.com",
        "telegra.ph",
        "filedm.com",
        /^(?:www\.)?dropbox.com$/,
        /^(?:new4.)?filepress.lat$/,
        /^(?:www.)?linkbox.fun$/,
        "link-center.net",
        "linkvertise.com",
        "pastebin.com",
        "www.mirrored.to",
        "playmogo.com",
        "mkvdrama.net",
        "fuckingfast.net",
        "uptobox.com",
        "multiup.io",
        "viewcrate.cc",
        "itsfileditchfiles.st",
        "qiwi.gg",
        "www.terabox.app",
        "fastt.gg",
    ],

    run(href, pathname, search, pattern, gate) {
        if (!worker.url || !pattern?.test(pathname + search)) return;

        this.cache(href);
        this.listener(href, gate);
    },

    trusted(hostname) {
        return this.finalDomains.some(domain => matcher.value(hostname, domain, { exact: true }));
    },

    async cache(href) {
        const { data } = await worker.links.find(href);
        if (data?.status !== "ok" || !data.destination) return;

        const url = new URL(data.destination);
        if (url.href === location.href || !this.trusted(url.hostname)) return;

        this.navigate(url.href);
    },

    listener(href, gate) {
        if (typeof navigation === "undefined") return;
        navigation.addEventListener("navigate", (event) => {
            if (event.info === "bypass_link") return;
            if (!event.cancelable || event.downloadRequest || event.hashChange) return;

            const dest = new URL(event.destination.url);
            if (dest.href === href) return;

            if (this.trusted(dest.hostname)) {
                event.preventDefault();
                this.save(href, dest.href);
                return;
            }

            if (this.gate(dest, gate)) {
                event.preventDefault();
                this.follow(href, dest.href);
            }
        });
    },

    gate(dest, pattern) {
        if (!pattern) return false;
        return pattern.test(dest.pathname + dest.search);
    },

    navigate(destination) {
        if (typeof navigation === "undefined") return;
        navigation.navigate(destination, { info: "bypass_link" });
    },

    async follow(href, destination) {
        const result = await net.get(destination, {
            headers: {
                Referer: location.href,
                "Sec-Fetch-Dest": "document",
                "Sec-Fetch-Mode": "navigate",
                "Sec-Fetch-Site": "same-origin",
            },
        });

        const final = new URL(result.url);
        if (!this.trusted(final.hostname)) { this.navigate(destination); return; }
        await this.save(href, final.href);
    },

    async save(href, destination) {
        if (typeof href !== "string" || typeof destination !== "string" || href === destination) {
            return;
        }

        const result = await Promise.race([worker.links.save(href, destination), safe.sleep(5000)]);
        if (result && result.data?.status !== "ok") console.error(result.data ?? result.error);
        this.navigate(destination);
    },

    async title(title, links) {
        const { data } = await worker.titles.save(title, links);
        if (data?.status !== "ok") console.error(data);
    },

    async lookup(titles) {
        const { data } = await worker.titles.find(titles);

        if (data?.status !== "ok") console.error(data);
        if (!data?.results) return [];

        return data?.results || [];
    },
};

// ===== L3 — app: commands, domains =====

const commands = {
    rendered: false,

    get cmds() {
        const toggle = (key) => ({
            name: `Use ${key.slice(3).toLowerCase()} - all domains`,
            value: storage.get(key, true),
            cmds: {
                [key]: { name: "This domain", value: storage.local().get(key, true) },
            },
        });

        return {
            useCache: toggle("useCache"),
            useContinue: toggle("useContinue"),
            usePatcher: toggle("usePatcher"),
            supportHost: {
                name: "Support a new shortlink/host",
                action() {
                    GM_openInTab("https://github.com/andradeatdev/auto-continue-shortlinks/discussions/10");
                },
            },
            reportUrl: {
                name: "Report URL issue",
                action() {
                    const { script, scriptHandler, platform = {}, userAgentData = {} } = GM_info;

                    const browser = platform.browserName && platform.browserVersion
                        ? `${platform.browserName} ${platform.browserVersion}`
                        : userAgentData.brands?.
                            filter(({ brand }) => !/Not.?A.?Brand/i.test(brand))
                            .map(({ brand, version }) => `${brand} ${version}`)
                            .join(", ") || "Unknown browser";

                    const params = new URLSearchParams({
                        template: "site-broken.yml",
                        url: location.href.split("?", 1)[0],
                        version: script.version,
                        env: `${browser} + ${scriptHandler} ${GM_info.version}`,
                    });

                    GM_openInTab(`https://github.com/andradeatdev/auto-continue-shortlinks/issues/new?${params}`);
                },
            },
            version: {
                name: `Version ${GM_info.script.version}`,
                action() {
                    GM_openInTab("https://github.com/andradeatdev/auto-continue-shortlinks/");
                },
            },
        };
    },

    run() {
        if (this.rendered) return;
        this.rendered = true;

        for (const [name, cmd] of Object.entries(this.cmds)) {
            if (cmd.when && !cmd.when()) continue;
            this.register(name, cmd);
        }
    },

    register(name, cmd) {
        if (cmd.action) {
            GM_registerMenuCommand(`▶  ${cmd.name}`, () => cmd.action?.());
            return;
        }

        GM_registerMenuCommand(`[${cmd.value ? "✔" : "✖"}] ${cmd.name}`, () => this.toggle(name, cmd));

        if (!cmd.cmds) return;

        for (const [n, c] of Object.entries(cmd.cmds)) {
            const isLocalEnabled = c.value;
            const domainIcon = isLocalEnabled ? "✔" : "✖";
            const icon = cmd.value ? domainIcon : "–";
            GM_registerMenuCommand(`\u{2003}└ [${icon}] ${c.name} (${name.replace("use", "").toLowerCase()})`, () => this.toggle(n, c, { local: true }));
        }
    },

    toggle(name, input, spec = {}) {
        const { local = false } = spec;

        if (local) {
            const value = storage.local().get(name, input.value);
            storage.local().set(name, !value);
        } else {
            const value = storage.get(name, input.value);
            storage.set(name, !value);
        }

        location.reload();
    },
};

const domains = {
    STAGES: ["cache", "patcher", "continue"],

    run(stage, enabled, handler) {
        const fn = handler[stage];
        if (!fn || !enabled) return;

        safe.run(() => fn.call(handler), { onError: error => console.error(`[${stage}]`, error) });
    },

    add(hosts, ...parts) {
        if (![hosts].flat().includes(location.hostname)) return;

        // Cloudflare page
        if (win._cf_chl_opt) return;

        const handler = this.compose(...parts.filter(Boolean));
        const { href, pathname, search } = location;

        handler.cache ??= () => bypass.run(href, pathname, search, handler.shortlink, handler.gate);

        commands.run();
        this.run("cache", config.cache, handler);
        this.run("patcher", config.patcher, handler);
        this.run("continue", config.continue, handler);
    },

    compose(...parts) {
        const merged = Object.assign({}, ...parts);

        for (const stage of this.STAGES) {
            const fns = parts.map(part => part[stage]).filter(Boolean);
            if (fns.length === 0) continue;

            merged[stage] = function () {
                return Promise.all(fns.map(fn =>
                    safe.run(() => fn.call(this), { onError: error => console.error(`[${stage}]`, error) }),
                ));
            };
        }

        return merged;
    },
};

// ===== sites: generics + domains.add =====

// Drop the migration call after a few releases.
storage.migrate();

const generics = {
    haste: (options) => ({
        patcher() {
            hook.haste({ ...options, when() { return !new Error("get stack").stack.includes("https://challenges.cloudflare.com/turnstile/v0/api.js"); } });
        },
    }),
    visible: {
        patcher() {
            const visibleEvents = new Set(["blur", "focus", "focusout", "afterblur", "pageshow", "pagehide", "visibilitychange"]);

            hook.constant(document, "visibilityState", "visible");
            hook.constant(document, "hidden", false);
            hook.constant(document, "hasFocus", () => true);

            hook.apply(win.EventTarget.prototype, "addEventListener", ({ args: [type], call }) => {
                if (typeof type === "string" && visibleEvents.has(type)) return;
                return call();
            });
        },
    },
    getLink: {
        continue() {
            el.click(".get-link:not(.disabled)");
        },
    },
    pahe: {
        patcher() {
            dom.find("link[href*='120x600-']").then(n => { n.href = "data:text/css,/120x600-x"; });

            hook.apply(win.EventTarget.prototype, "dispatchEvent", ({ args: [event], call }) => {
                if (event.type === "DOMContentLoaded") return;
                return call();
            });

            hook.apply(win.performance, "getEntriesByName", ({ args: [name], call }) => {
                if (typeof name === "string" && /gpt(?:%2E|[.])js/i.test(name)) {
                    return [{ name, entryType: "resource", encodedBodySize: 1, decodedBodySize: 32_768 }];
                }

                return call();
            });

            const mirror = (url, dest) => {
                net.request(url, {
                    headers: {
                        "Referer": `${location.origin}/`,
                        "Sec-Fetch-Dest": dest,
                        "Sec-Fetch-Mode": "no-cors",
                        "Sec-Fetch-Site": "same-origin",
                    },
                });
            };

            document.addEventListener("error", event => {
                const source = event.target;

                if (source instanceof HTMLScriptElement && source.src.includes("pagead/conversion.js")) {
                    mirror(source.src, "script");
                } else if (source instanceof HTMLLinkElement && source.href.includes("120x600")) {
                    mirror(source.href, "style");
                }
            }, { capture: true });

            hook.construct(win, "Image", ({ call }) => {
                const img = call();
                img.addEventListener("error", event => {
                    if (img.src.includes("antiadblockcore.com")) {
                        event.stopImmediatePropagation();
                        img.src = "data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7";
                        return;
                    }

                    if (!img.src.includes("ads/banner")) return;

                    mirror(img.src, "image");
                }, { capture: true });
                return img;
            });

            hook.construct(win, "Promise", ({ args, call }) => {
                const [executor, ...rest] = args;
                if (typeof executor !== "function") return call();

                const wrapper = (resolve, reject) => {
                    const resolveMod = (value) => {
                        if (Array.isArray(value) && value.length === 1 && typeof value[0] === "string") {
                            return resolve([]);
                        }
                        return resolve(value);
                    };
                    return executor(resolveMod, reject);
                };
                return call([wrapper, ...rest]);
            });
        },
    },
    antiAdbCore: {
        patcher() {
            const AD_REGEX = /pagead2.googlesyndication.com|securepubads.g.doubleclick.net|googletagservices.com|s.amazon-adsystem.com|googleadservices.com/;

            hook.apply(win, "fetch", ({ target, args: [url], call }) => {
                if (!(typeof url === "string" && AD_REGEX.test(url))) return call();
                return target("https://jsonplaceholder.typicode.com/users", { mode: "no-cors" });
            });

            hook.apply(win.Node.prototype, "appendChild", ({ args: [node], call }) => {
                if (node.tagName?.includes("-") || node.getHTML?.().includes("adblock")) {
                    node.remove();
                    return;
                }

                if (node.nodeName === "SLOT") {
                    el.hide(":not(slot)", { root: node.getRootNode() });
                    return;
                }

                return call();
            });

            frame.scope(w => hook.apply(w.Element.prototype, "attachShadow", ({ call }) => call()));
        },
    },
    antiDevtool: {
        patcher() {
            hook.apply(win.Object, "defineProperty", ({ args: [target, name, desc], call }) => {
                if (name === "id" && target instanceof win.Element && typeof desc?.get === "function") {
                    return call([target, name, {
                        value: "",
                        writable: true,
                        enumerable: desc.enumerable ?? true,
                        configurable: true,
                    }]);
                }

                return call();
            });

            hook.apply(win.Object.prototype, "__defineGetter__", ({ self, args: [name], call }) => {
                if (name === "id" && self instanceof win.Element) {
                    return win.Object.defineProperty(self, name, {
                        value: "",
                        writable: true,
                        configurable: true,
                    });
                }

                return call();
            });

            hook.getter(win, "outerWidth", (get, self) => {
                return self.innerWidth * self.devicePixelRatio;
            });
            hook.getter(win, "outerHeight", (get, self) => {
                return self.innerHeight * self.devicePixelRatio;
            });

            hook.define(win.Date.prototype, "toString", { set: () => { } });
            hook.define(win.RegExp.prototype, "toString", { set: () => { } });
            hook.define(win.Function.prototype, "toString", { set: () => { } });

            let last;
            hook.apply(win.Date.prototype, "getTime", ({ call }) => {
                const now = call();
                last = last !== undefined && now - last > 100 ? last + 1 : now;
                win.queueMicrotask(() => { last = undefined; });
                return last;
            });

            hook.apply(win.console, "table", ({ args }) => win.console.log(...args));

            hook.constant(win, "eruda");
            hook.constant(win, "_vcOrigConsole");
            hook.apply(win.document, "querySelector", ({ args: [selector], call }) => {
                if (selector === "#__vconsole.vc-toggle") return;
                return call();
            });
        },
    },
};

domains.add(["tpi.li", "oii.la", "srnky.com", "clksz.com", "aii.sh"], generics.antiAdbCore, generics.pahe, generics.visible, {
    shortlink: bypass.SLUG_PATTERN,
    gate: bypass.GATE_PATTERN,
    continue() {
        el.click("button:where(.btn-primary, .btn-success):not([disabled], .disabled)");
    },
    patcher() {
        attr.remove(":is(html, body)[style]", "style", { limit: 10 });
        hook.apply(win.Object, "getOwnPropertyDescriptor", ({ args: [obj, prop], call }) => {
            const desc = call();
            return prop === "isTrusted" && obj instanceof Event ? { ...desc, get: () => true } : desc;
        });
    },
});

domains.add(["financeehelp.com", "cloudhostt.com", "mortgageln.com", "financeguidz.com", "techbixby.com", "loanbixby.com"], generics.haste(), generics.visible, {
    continue() {
        el.click("#startButton:not([style])", { wait: 500 });
        el.click("#getnewlink", { wait: 2500, match: { visible: true } });
    },
    patcher() {
        hook.constant(win, "open", () => { });
        el.hide("h1, h2, h3, h6, p, img, aside, ul, li, ol");
        el.hide("div", { match: { text: "Blocker" } });
    },
});

domains.add(["ouo.io", "ouo.press"], generics.haste(), {
    shortlink: bypass.SLUG_PATTERN,
    cache() {
        if (this.shortlink.test(location.pathname + location.search)) {
            bypass.cache(location.href);
            sessionStorage.setItem("acs-shortlink", location.href);
        }

        navigation.addEventListener("navigate", async event => {
            const token = event.formData?.get("_token");
            if (!token) return;

            event.preventDefault();
            const id = event.destination.url.split("/").at(-1);

            const res = await net.post(`https://ouo.io/xreallcygo/${id}`, new URLSearchParams({ _token: token }));

            const shortlink = sessionStorage.getItem("acs-shortlink");
            const destination = new URL(res.url);

            bypass.save(shortlink, destination.href);
        });
    },
    continue() {
        el.click("#btn-main:not(.disabled)");
        el.click(captcha.turnstile("#invisibleCaptchaShortlink"));
    },
});

domains.add(["exeygo.com", "exe-links.com", "exe-urls.com", "exego.app", "exnion.com"], generics.visible, {
    shortlink: bypass.SLUG_PATTERN,
    gate: /^\/go\/[A-Za-z0-9_-]{3,}$/,
    cache() {
        if (this.shortlink.test(location.pathname + location.search)) {
            bypass.cache(location.href);
            sessionStorage.setItem("acs-shortlink", location.href);
        }

        navigation.addEventListener("navigate", async event => {
            const { formData, destination: { url } } = event;
            const token = formData?.get("_token");
            if (!token || !url.includes("/go/")) return;

            event.preventDefault();

            const res = await net.post(url, formData);

            const shortlink = sessionStorage.getItem("acs-shortlink");
