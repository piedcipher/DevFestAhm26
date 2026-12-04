// Compiles a dart2wasm-generated main module from `source` which can then
// be instantiated via the `instantiate` method.
//
// `source` needs to be a `Response` object (or promise thereof) e.g. created
// via the `fetch()` JS API.
export async function compileStreaming(source) {
  const builtins = {builtins: ['js-string'], importedStringConstants: ''};
  return new CompiledApp(
      await _compileStreaming(source, builtins), builtins);
}

// Compiles a dart2wasm-generated wasm module from `bytes` which is then
// instantiable via the `instantiate` method.
export async function compile(bytes) {
  const builtins = {builtins: ['js-string'], importedStringConstants: ''};
  return new CompiledApp(await WebAssembly.compile(bytes, builtins), builtins);
}

let _isCompileStreamingSupported;
async function _compileStreaming(source, builtins) {
  _isCompileStreamingSupported ??= WebAssembly.compileStreaming(
    new Response(
      new Uint8Array([0,97,115,109,1,0,0,0,1,4,1,96,0,0,2,23,1,14,119,97,115,109,58,106,115,45,115,116,114,105,110,103,4,99,97,115,116,0,0]),
      {headers: {'Content-Type': 'application/wasm'}},
    ),
    builtins,
  ).then(() => false, (e) => e instanceof WebAssembly.CompileError);
  if (await _isCompileStreamingSupported) {
    return WebAssembly.compileStreaming(source, builtins);
  }
  return WebAssembly.compile(await (await source).arrayBuffer(), builtins);
}

class CompiledApp {
  constructor(module, builtins) {
    this.module = module;
    this.builtins = builtins;
  }

  // The second argument is an options object containing:
  // `loadDeferredModules` is a JS function that takes an array of module names
  //   matching wasm files produced by the dart2wasm compiler. It also takes a
  //   callback that should be invoked for each loaded module with 2 arguments:
  //   (1) the module name, (2) the loaded module in a format supported by
  //   `WebAssembly.compile` or `WebAssembly.compileStreaming`. The callback
  //   returns a Promise that resolves to `{module, instance}` (the compiled
  //   `WebAssembly.Module` and instantiated `WebAssembly.Instance`) when the
  //   module is instantiated.
  //   loadDeferredModules should return a Promise that resolves when all the
  //   modules have been loaded and the callback promises have resolved.
  // `loadDeferredId` is a JS function that takes load ID produced by the
  //   compiler when the `use-load-ids` option is passed. Each load ID maps to
  //   one or more wasm files as specified in the emitted JSON file. It also
  //   takes a callback that should be invoked for each loaded module with 2
  //   arguments: (1) the module name, (2) the loaded module in a format
  //   supported by `WebAssembly.compile` or `WebAssembly.compileStreaming`.
  //   The callback returns a Promise that resolves to `{module, instance}`
  //   (the compiled `WebAssembly.Module` and instantiated
  //   `WebAssembly.Instance`) when the module is instantiated.
  //   loadDeferredId should return a Promise that resolves when all the
  //   modules have been loaded and the callback promises have resolved.
  async instantiate(additionalImports, {loadDeferredModules, loadDeferredId} = {}) {
    let dartInstance;

    // Prints to the console
    function printToConsole(value) {
      if (typeof dartPrint == "function") {
        dartPrint(value);
        return;
      }
      if (typeof console == "object" && typeof console.log != "undefined") {
        console.log(value);
        return;
      }
      if (typeof print == "function") {
        print(value);
        return;
      }

      throw "Unable to print message: " + value;
    }

    // A special symbol attached to functions that wrap Dart functions.
    const jsWrappedDartFunctionSymbol = Symbol("JSWrappedDartFunction");

    function finalizeWrapper(dartFunction, wrapped) {
      wrapped.dartFunction = dartFunction;
      wrapped[jsWrappedDartFunctionSymbol] = true;
      return wrapped;
    }

    // Imports
    const dart2wasm = {
            AB: (decoder, codeUnits) => decoder.decode(codeUnits),
      AC: Function.prototype.call.bind(DataView.prototype.setFloat64),
      AD: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      AE: x0 => x0.vendor,
      AF: x0 => x0.isConnected,
      AG: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      AH: x0 => x0.viewConstraints,
      AI: (x0,x1) => { x0.scrollLeft = x1 },
      AJ: x0 => x0.altKey,
      B: s => printToConsole(s),
      BB: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      BC: (t, s) => t.set(s),
      BD: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      BE: (x0,x1) => x0.createTextNode(x1),
      BF: x0 => x0.click(),
      BG: x0 => x0.matches,
      BH: x0 => x0.hostElement,
      BI: (x0,x1) => { x0.spellcheck = x1 },
      BJ: x0 => x0.ctrlKey,
      C: Function.prototype.call.bind(Number.prototype.toString),
      CB: () => new TextDecoder("utf-8", {fatal: true}),
      CC: Function.prototype.call.bind(DataView.prototype.setFloat32),
      CD: x0 => x0.state,
      CE: (x0,x1) => { x0.nonce = x1 },
      CF: (x0,x1) => x0.getElementsByClassName(x1),
      CG: (x0,x1) => x0.matchMedia(x1),
      CH: x0 => ({runApp: x0}),
      CI: (x0,x1) => { x0.disabled = x1 },
      CJ: x0 => x0.isComposing,
      D: Function.prototype.call.bind(BigInt.prototype.toString),
      DB: () => new TextDecoder("utf-8", {fatal: false}),
      DC: Function.prototype.call.bind(DataView.prototype.getFloat32),
      DD: (x0,x1,x2) => x0.addEventListener(x1,x2),
      DE: x0 => x0.nonce,
      DF: (x0,x1) => x0.contains(x1),
      DG: x0 => x0.matches,
      DH: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      DI: (a, i) => a.splice(i, 1),
      DJ: x0 => x0.code,
      E: (exn) => {
        let stackString = exn.toString();
        let frames = stackString.split('\n');
        let drop = 4;
        if (frames[0].startsWith('Error')) {
            drop += 1;
        }
        return frames.slice(drop).join('\n');
      },
      EB: s => s.trimLeft(),
      EC: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      ED: (x0,x1) => x0.go(x1),
      EE: () => globalThis.window.flutterConfiguration,
      EF: (s) => +s,
      EG: x0 => x0.timeStamp,
      EH: Function.prototype.call.bind(DataView.prototype.getBigInt64),
      EI: a => a.pop(),
      EJ: x0 => x0.repeat,
      F: o => String(o),
      FB: (l, r) => l === r,
      FC: Function.prototype.call.bind(DataView.prototype.getUint32),
      FD: (x0,x1) => x0.append(x1),
      FE: (x0,x1) => x0.attachShadow(x1),
      FF: x0 => x0.target,
      FG: (x0,x1) => x0.hasAttribute(x1),
      FH: (o, start, length) => new BigInt64Array(o.buffer, o.byteOffset + start, length),
      FI: x0 => new WeakRef(x0),
      FJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      G: () => new Error().stack,
      GB: s => s.toUpperCase(),
      GC: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      GD: (x0,x1) => { x0.textContent = x1 },
      GE: x0 => x0.preventDefault(),
      GF: (x0,x1) => x0.dispatchEvent(x1),
      GG: x0 => x0.type,
      GH: () => typeof dartUseDateNowForTicks !== "undefined",
      GI: x0 => x0.deref(),
      GJ: x0 => x0.userAgent,
      H: s => JSON.stringify(s),
      HB: Object.is,
      HC: Function.prototype.call.bind(DataView.prototype.getInt32),
      HD: (ms, c) =>
      setTimeout(() => dartInstance.exports.$invokeCallback(c),ms),
      HE: (x0,x1) => x0.contains(x1),
      HF: (x0,x1) => x0.createEvent(x1),
      HG: (x0,x1) => x0.getModifierState(x1),
      HH: () => Date.now(),
      HI: () => globalThis.WeakRef,
      HJ: x0 => x0.navigator,
      I: Function.prototype.call.bind(Number.prototype.toString),
      IB: (x0,x1) => x0.test(x1),
      IC: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      ID: x0 => x0.parentElement,
      IE: (x0,x1) => x0.focus(x1),
      IF: (x0,x1,x2,x3) => x0.initEvent(x1,x2,x3),
      IG: x0 => x0.buttons,
      IH: () => 1000 * performance.now(),
      II: (o, offsetInBytes, lengthInBytes) => {
        var dst = new ArrayBuffer(lengthInBytes);
        new Uint8Array(dst).set(new Uint8Array(o, offsetInBytes, lengthInBytes));
        return new DataView(dst);
      },
      IJ: (x0,x1,x2,x3) => x0.open(x1,x2,x3),
      J: Function.prototype.call.bind(String.prototype.indexOf),
      JB: (helper, jsTypedArray, jsOffset, wasmArray, wasmArrayOffset, length) => {
        if (length <= 24) {
          const buffer = helper.buffer;
          for (let i = 0; i < length; i++) {
            buffer[i] = jsTypedArray[jsOffset + i];
          }
          helper.toArray(wasmArray, wasmArrayOffset, length);
          return;
        }
        for (let i = 0; i < length; i += 65536) {
          const start = jsOffset + i;
          const n = Math.min(length - i, 65536);
          // Avoid allocating a view when copying a whole (small) array.
          const whole = start === 0 && n === jsTypedArray.length;
          helper.buffer.set(
            whole ? jsTypedArray : jsTypedArray.subarray(start, start + n),
          );
          helper.toArray(wasmArray, wasmArrayOffset + i, n);
        }
      },
      JC: Function.prototype.call.bind(DataView.prototype.getUint16),
      JD: (x0,x1) => x0.querySelectorAll(x1),
      JE: (x0,x1) => x0.closest(x1),
      JF: x0 => x0.readText(),
      JG: x0 => x0.ctrlKey,
      JH: (x0,x1) => x0.decode(x1),
      JI: (a, s, e) => a.slice(s, e),
      JJ: () => globalThis.window,
      K: (s, p, i) => s.lastIndexOf(p, i),
      KB: (moduleBytes, length) => {
        const getByte = dartInstance.exports.$wasmI8ArrayGet;
        const bytes = Uint8Array.from(
          { length },
          (_, i) => getByte(moduleBytes, i),
        );
        const { memory, toArray, fromArray } = new WebAssembly.Instance(
          new WebAssembly.Module(bytes),
        ).exports;
        return { buffer: new Uint8Array(memory.buffer), toArray, fromArray };
      },
      KC: o => o instanceof Uint16Array,
      KD: x0 => x0.length,
      KE: (x0,x1) => x0.getAttribute(x1),
      KF: x0 => x0.clipboard,
      KG: x0 => x0.getBoundingClientRect(),
      KH: (x0,x1,x2) => x0.slice(x1,x2),
      KI: x0 => x0.pop(),
      KJ: (x0,x1) => x0.getItem(x1),
      L: (exn) => {
        if (exn instanceof Error) {
          return exn.stack;
        } else {
          return null;
        }
      },
      LB: Function.prototype.call.bind(String.prototype.toLowerCase),
      LC: Function.prototype.call.bind(DataView.prototype.getInt16),
      LD: (x0,x1) => x0.item(x1),
      LE: x0 => x0.activeElement,
      LF: (x0,x1) => x0.writeText(x1),
      LG: x0 => x0.y,
      LH: x0 => new Uint8Array(x0),
      LI: (x0,x1) => x0.debug(x1),
      LJ: x0 => x0.localStorage,
      M: o => o === undefined,
      MB: (o, p, r) => o.replaceAll(p, () => r),
      MC: o => o instanceof Int16Array,
      MD: x0 => x0.userAgent,
      ME: (x0,x1) => x0.add(x1),
      MF: x0 => x0.unlock(),
      MG: x0 => x0.x,
      MH: (x0,x1) => x0.adoptText(x1),
      MI: (x0,x1,x2,x3,x4,x5,x6,x7,x8,x9) => x0.drawImage(x1,x2,x3,x4,x5,x6,x7,x8,x9),
      MJ: (x0,x1) => x0.key(x1),
      N: (c) =>
      queueMicrotask(() => dartInstance.exports.$invokeCallback(c)),
      NB: (x0,x1) => x0[x1],
      NC: o => o instanceof Uint8ClampedArray,
      ND: x0 => x0.maxTouchPoints,
      NE: x0 => x0.classList,
      NF: (x0,x1) => x0.lock(x1),
      NG: x0 => x0.top,
      NH: x0 => x0.first(),
      NI: (x0,x1) => x0.getContext(x1),
      NJ: x0 => x0.length,
      O: (x0,x1) => x0.didCreateEngineInitializer(x1),
      OB: x0 => x0.index,
      OC: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      OD: x0 => x0.platform,
      OE: x0 => x0.data,
      OF: x0 => x0.orientation,
      OG: x0 => x0.left,
      OH: x0 => x0.next(),
      OI: (x0,x1) => { x0.height = x1 },
      OJ: (x0,x1,x2) => x0.setItem(x1,x2),
      P: (x0,x1) => ({initializeEngine: x0,autoStart: x1}),
      PB: x0 => x0.flags,
      PC: Function.prototype.call.bind(DataView.prototype.setInt32),
      PD: x0 => x0.navigator,
      PE: x0 => x0.scrollTop,
      PF: (x0,x1) => x0.querySelector(x1),
      PG: x0 => x0.offsetTop,
      PH: x0 => x0.current(),
      PI: (x0,x1) => { x0.width = x1 },
      PJ: x0 => x0.extraAssets,
      Q: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      QB: s => s.trim(),
      QC: Function.prototype.call.bind(DataView.prototype.setUint32),
      QD: s => new Date(s * 1000).getTimezoneOffset() * 60,
      QE: (handle) => clearTimeout(handle),
      QF: (x0,x1) => { x0.content = x1 },
      QG: x0 => x0.scrollLeft,
      QH: (x0,x1) => new Intl.v8BreakIterator(x0,x1),
      QI: (x0,x1) => x0.transferFromImageBitmap(x1),
      QJ: x0 => x0.fontManifest,
      R: (wasmFunction,f) => finalizeWrapper(f, function() { return wasmFunction(f,arguments.length) }),
      RB: x0 => x0.random(),
      RC: Function.prototype.call.bind(DataView.prototype.setInt16),
      RD: Date.now,
      RE: (x0,x1) => x0.removeAttribute(x1),
      RF: x0 => x0.head,
      RG: x0 => x0.offsetLeft,
      RH: x0 => x0.v8BreakIterator,
      RI: x0 => x0.height,
      RJ: x0 => x0.assetManifest,
      S: x0 => new Promise(x0),
      SB: () => globalThis.Math,
      SC: Function.prototype.call.bind(DataView.prototype.setUint16),
      SD: (x0,x1,x2) => x0.setAttribute(x1,x2),
      SE: (x0,x1) => { x0.value = x1 },
      SF: (x0,x1) => { x0.name = x1 },
      SG: x0 => x0.offsetParent,
      SH: () => globalThis.Intl,
      SI: x0 => x0.width,
      SJ: x0 => x0.buildConfig,
      T: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      TB: (x0,x1) => x0.error(x1),
      TC: Function.prototype.call.bind(DataView.prototype.setUint8),
      TD: (x0,x1,x2,x3) => x0.setProperty(x1,x2,x3),
      TE: (x0,x1) => { x0.value = x1 },
      TF: (x0,x1) => { x0.title = x1 },
      TG: x0 => x0.offsetY,
      TH: (x0,x1) => x0.segment(x1),
      TI: x0 => x0.rasterEndMilliseconds,
      TJ: x0 => x0.getReader(),
      U: (x0,x1,x2) => x0.call(x1,x2),
      UB: () => globalThis.console,
      UC: Function.prototype.call.bind(DataView.prototype.setInt8),
      UD: x0 => x0.style,
      UE: x0 => x0.value,
      UF: () => globalThis.document,
      UG: x0 => x0.offsetX,
      UH: x0 => x0.index,
      UI: x0 => x0.rasterStartMilliseconds,
      UJ: x0 => x0.value,
      V: (constructor, args) => {
        const factoryFunction = constructor.bind.apply(
            constructor, [null, ...args]);
        return new factoryFunction();
      },
      VB: s => s.trimRight(),
      VC: Function.prototype.call.bind(DataView.prototype.getInt8),
      VD: (x0,x1) => x0.createElement(x1),
      VE: x0 => x0.selectionDirection,
      VF: (x0,x1) => x0.vibrate(x1),
      VG: x0 => x0.deltaMode,
      VH: x0 => x0.next(),
      VI: x0 => x0.imageBitmaps,
      VJ: x0 => x0.done,
      W: x0 => new Array(x0),
      WB: (x0,x1,x2,x3) => x0.pushState(x1,x2,x3),
      WC: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      WD: x0 => x0.body,
      WE: x0 => x0.selectionStart,
      WF: (o, p) => p in o,
      WG: x0 => x0.deltaY,
      WH: x0 => x0.value,
      WI: x0 => x0.canvasKitMaximumSurfaces,
      WJ: x0 => x0.read(),
      X: o => [o],
      XB: () => ({}),
      XC: (helper, jsTypedArray, jsOffset, wasmArray, wasmArrayOffset, length) => {
        if (length <= 24) {
          helper.fromArray(wasmArray, wasmArrayOffset, length);
          const buffer = helper.buffer;
          for (let i = 0; i < length; i++) {
            jsTypedArray[jsOffset + i] = buffer[i];
          }
          return;
        }
        for (let i = 0; i < length; i += 65536) {
          const n = Math.min(length - i, 65536);
          helper.fromArray(wasmArray, wasmArrayOffset + i, n);
          jsTypedArray.set(helper.buffer.subarray(0, n), jsOffset + i);
        }
      },
      XD: x0 => x0.remove(),
      XE: x0 => x0.selectionEnd,
      XF: x0 => x0.arrayBuffer(),
      XG: x0 => x0.deltaX,
      XH: x0 => x0.done,
      XI: x0 => x0.close(),
      XJ: x0 => x0.body,
      Y: (o0, o1) => [o0, o1],
      YB: (o, p, v) => o[p] = v,
      YC: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      YD: (x0,x1) => x0.getPropertyValue(x1),
      YE: x0 => x0.value,
      YF: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      YG: x0 => x0.wheelDeltaY,
      YH: (o, m, a) => o[m].apply(o, a),
      YI: (x0,x1,x2,x3,x4,x5) => x0.createImageBitmap(x1,x2,x3,x4,x5),
      YJ: (x0,x1) => new OffscreenCanvas(x0,x1),
      Z: (o0, o1, o2) => [o0, o1, o2],
      ZB: () => [],
      ZC: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      ZD: (x0,x1) => x0.warn(x1),
      ZE: x0 => x0.selectionDirection,
      ZF: x0 => x0.status,
      ZG: x0 => x0.wheelDeltaX,
      ZH: x0 => x0.iterator,
      ZI: (x0,x1) => x0.createImageBitmap(x1),
      ZJ: x0 => x0.assetBase,
      a: (o0, o1, o2, o3) => [o0, o1, o2, o3],
      aB: (a, i) => a.push(i),
      aC: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      aD: x0 => x0.console,
      aE: x0 => x0.selectionStart,
      aF: (x0,x1) => x0.fetch(x1),
      aG: x0 => x0.bottom,
      aH: () => globalThis.Symbol,
      aI: x0 => new Blob(x0),
      aJ: x0 => x0.loader,
      b: (x0,x1,x2) => { x0[x1] = x2 },
      bB: x0 => new Int8Array(x0),
      bC: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      bD: (x0,x1) => { x0.id = x1 },
      bE: x0 => x0.selectionEnd,
      bF: x0 => x0.content,
      bG: x0 => x0.right,
      bH: (x0,x1) => new Intl.Segmenter(x0,x1),
      bI: x0 => x0.close(),
      bJ: () => globalThis._flutter,
      c: o => o,
      cB: x0 => new Uint8Array(x0),
      cC: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      cD: (x0,x1) => x0.requestAnimationFrame(x1),
      cE: (x0,x1) => { x0.name = x1 },
      cF: x0 => x0.document,
      cG: x0 => x0.clientY,
      cH: x0 => x0.Segmenter,
      cI: x0 => x0.naturalHeight,
      d: (o, p) => o[p],
      dB: x0 => new Uint8ClampedArray(x0),
      dC: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      dD: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      dE: (x0,x1) => { x0.placeholder = x1 },
      dF: (x0,x1,x2,x3) => x0.register(x1,x2,x3),
      dG: x0 => x0.clientX,
      dH: x0 => x0.buffer,
      dI: x0 => x0.naturalWidth,
      e: () => globalThis,
      eB: x0 => new Int16Array(x0),
      eC: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      eD: x0 => x0.now(),
      eE: (x0,x1) => { x0.autocomplete = x1 },
      eF: (x0,x1,x2,x3) => x0.addEventListener(x1,x2,x3),
      eG: x0 => x0.changedTouches,
      eH: x0 => x0.wasmMemory,
      eI: (x0,x1) => { x0.src = x1 },
      f: (x0,x1) => ({addView: x0,removeView: x1}),
      fB: x0 => new Uint16Array(x0),
      fC: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      fD: x0 => x0.performance,
      fE: (x0,x1) => { x0.type = x1 },
      fF: (x0,x1) => x0.querySelector(x1),
      fG: x0 => x0.key,
      fH: () => globalThis.window._flutter_skwasmInstance,
      fI: x0 => x0.displayHeight,
      g: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      gB: x0 => new Int32Array(x0),
      gC: b => !!b,
      gD: (x0,x1) => x0.unregister(x1),
      gE: (x0,x1) => { x0.name = x1 },
      gF: (x0,x1) => x0.querySelectorAll(x1),
      gG: x0 => x0.identifier,
      gH: () => new TextDecoder(),
      gI: x0 => x0.displayWidth,
      h: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      hB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI32ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      hC: x0 => x0.history,
      hD: () => globalThis.window.FinalizationRegistry,
      hE: (x0,x1) => { x0.placeholder = x1 },
      hF: x0 => x0.tabIndex,
      hG: x0 => x0.touches,
      hH: (map, o, v) => map.set(o, v),
      hI: x0 => x0.duration,
      i: (x0,x1) => x0.exec(x1),
      iB: x0 => new Uint32Array(x0),
      iC: () => globalThis.window,
      iD: x0 => new window.FinalizationRegistry(x0),
      iE: (x0,x1) => { x0.tabIndex = x1 },
      iF: x0 => x0.parentNode,
      iG: x0 => x0.pressure,
      iH: (map, o) => map.get(o),
      iI: (x0,x1) => x0.decode(x1),
      j: x0 => x0.length,
      jB: x0 => new Float32Array(x0),
      jC: x0 => x0.search,
      jD: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      jE: (x0,x1) => { x0.scrollTop = x1 },
      jF: x0 => x0.clientY,
      jG: x0 => x0.tiltY,
      jH: () => new WeakMap(),
      jI: (x0,x1) => ({frameIndex: x0,completeFramesOnly: x1}),
      k: o => o,
      kB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmF32ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      kC: o => {
        if (o === null || o === undefined) return 0;
        if (typeof(o) === 'string') return 1;
        return 2;
      },
      kD: x0 => x0.scale,
      kE: x0 => x0.tagName,
      kF: x0 => x0.clientX,
      kG: x0 => x0.tiltX,
      kH: x0 => x0.debugSkipFontRetryDelay,
      kI: x0 => x0.image,
      l: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'number') return 1;
        return 2;
      },
      lB: x0 => new Float64Array(x0),
      lC: x0 => x0.location,
      lD: x0 => x0.visualViewport,
      lE: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      lF: x0 => x0.shiftKey,
      lG: x0 => x0.pointerType,
      lH: (x0,x1,x2) => x0.set(x1,x2),
      lI: x0 => x0.close(),
      m: (x0,x1) => { x0.lastIndex = x1 },
      mB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmF64ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      mC: x0 => x0.pathname,
      mD: x0 => x0.devicePixelRatio,
      mE: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      mF: x0 => x0.disconnect(),
      mG: x0 => x0.pointerId,
      mH: x0 => x0.fontFallbackBaseUrl,
      mI: x0 => new window.ImageDecoder(x0),
      n: (s, m) => {
        try {
          return new RegExp(s, m);
        } catch (e) {
          return String(e);
        }
      },
      nB: x0 => new ArrayBuffer(x0),
      nC: (x0,x1,x2,x3) => x0.replaceState(x1,x2,x3),
      nD: (d, digits) => d.toFixed(digits),
      nE: x0 => x0.visibilityState,
      nF: x0 => new Intl.Locale(x0),
      nG: x0 => x0.getCoalescedEvents(),
      nH: x0 => x0.language,
      nI: (x0,x1,x2,x3) => ({type: x0,data: x1,premultiplyAlpha: x2,colorSpaceConversion: x3}),
      o: o => o instanceof RegExp,
      oB: (x0,x1,x2) => new Uint8Array(x0,x1,x2),
      oC: o => Object.keys(o),
      oD: x0 => x0.maxHeight,
      oE: x0 => x0.hasFocus(),
      oF: x0 => x0.region,
      oG: x0 => x0.blur(),
      oH: (handle) => clearInterval(handle),
      oI: x0 => x0.name,
      p: o => o,
      pB: (x0,x1,x2) => new DataView(x0,x1,x2),
      pC: f => f.dartFunction,
      pD: x0 => x0.maxWidth,
      pE: x0 => x0.relatedTarget,
      pF: x0 => x0.script,
      pG: (x0,x1) => x0.setPointerCapture(x1),
      pH: (ms, c) =>
      setInterval(() => dartInstance.exports.$invokeCallback(c), ms),
      pI: x0 => x0.repetitionCount,
      q: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'boolean') return 1;
        return 2;
      },
      qB: (o, p) => o[p],
      qC: o => typeof o === 'function' && o[jsWrappedDartFunctionSymbol] === true,
      qD: x0 => x0.minHeight,
      qE: s => {
        if (/[[\]{}()*+?.\\^$|]/.test(s)) {
            s = s.replace(/[[\]{}()*+?.\\^$|]/g, '\\$&');
        }
        return s;
      },
      qF: x0 => x0.language,
      qG: x0 => x0.button,
      qH: () => Date.now(),
      qI: x0 => x0.frameCount,
      r: x0 => x0.dotAll,
      rB: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      rC: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      rD: x0 => x0.minWidth,
      rE: x0 => x0.keyCode,
      rF: x0 => x0.languages,
      rG: (x0,x1) => x0.prepend(x1),
      rH: (x0,x1,x2) => x0.insertBefore(x1,x2),
      rI: x0 => x0.selectedTrack,
      s: x0 => x0.unicode,
      sB: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      sC: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      sD: x0 => x0.height,
      sE: (x0,x1) => x0.scrollIntoView(x1),
      sF: (x0,x1) => x0.observe(x1),
      sG: x0 => x0.innerHeight,
      sH: x0 => x0.id,
      sI: x0 => x0.completed,
      t: x0 => x0.ignoreCase,
      tB: o => o.byteOffset,
      tC: (p, s, f) => p.then(s, (e) => f(e, e === undefined)),
      tD: x0 => x0.width,
      tE: x0 => x0.multiViewEnabled,
      tF: x0 => new ResizeObserver(x0),
      tG: x0 => x0.height,
      tH: x0 => x0.offsetHeight,
      tI: x0 => x0.ready,
      u: x0 => x0.multiline,
      uB: o => o.buffer,
      uC: (o, i) => o[i],
      uD: x0 => x0.screen,
      uE: x0 => x0.parent,
      uF: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      uG: x0 => x0.width,
      uH: x0 => x0.offsetWidth,
      uI: x0 => x0.tracks,
      v: (string, token) => string.split(token),
      vB: (b, o) => new DataView(b, o),
      vC: o => o.length,
      vD: s => {
        if (!/^\s*[+-]?(?:Infinity|NaN|(?:\.\d+|\d+(?:\.\d*)?)(?:[eE][+-]?\d+)?)\s*$/.test(s)) {
          return NaN;
        }
        return parseFloat(s);
      },
      vE: (x0,x1) => x0.replaceWith(x1),
      vF: x0 => globalThis.parseFloat(x0),
      vG: x0 => x0.clientHeight,
      vH: x0 => x0.stopPropagation(),
      vI: () => globalThis.window.ImageDecoder,
      w: (a, i) => a[i],
      wB: (b, o, l) => new DataView(b, o, l),
      wC: o => {
        const proto = Object.getPrototypeOf(o);
        return proto === Object.prototype || proto === null;
      },
      wD: (x0,x1) => x0.removeProperty(x1),
      wE: (x0,x1) => { x0.className = x1 },
      wF: (x0,x1) => x0.getComputedStyle(x1),
      wG: x0 => x0.clientWidth,
      wH: x0 => x0.disabled,
      wI: x0 => x0.hostElement,
      x: a => a.length,
      xB: Function.prototype.call.bind(DataView.prototype.getUint8),
      xC: o => {
        if (o === undefined) return 1;
        var type = typeof o;
        if (type === 'boolean') return 2;
        if (type === 'number') return 3;
        if (type === 'string') return 4;
        if (o instanceof Array) return 5;
        if (ArrayBuffer.isView(o)) {
          if (o instanceof Int8Array) return 6;
          if (o instanceof Uint8Array) return 7;
          if (o instanceof Uint8ClampedArray) return 8;
          if (o instanceof Int16Array) return 9;
          if (o instanceof Uint16Array) return 10;
          if (o instanceof Int32Array) return 11;
          if (o instanceof Uint32Array) return 12;
          if (o instanceof Float32Array) return 13;
          if (o instanceof Float64Array) return 14;
          if (o instanceof DataView) return 15;
        }
        if (o instanceof ArrayBuffer) return 16;
        // Feature check for `SharedArrayBuffer` before doing a type-check.
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
            return 17;
        }
        if (o instanceof Promise) return 18;
        return 19;
      },
      xD: (x0,x1) => x0.appendChild(x1),
      xE: (x0,x1) => { x0.action = x1 },
      xF: x0 => x0.documentElement,
      xG: x0 => x0.innerWidth,
      xH: (x0,x1) => { x0.min = x1 },
      xI: x0 => x0.location,
      y: o => o instanceof Array,
      yB: Function.prototype.call.bind(DataView.prototype.getFloat64),
      yC: x0 => x0.state,
      yD: x0 => x0.debugShowSemanticsNodes,
      yE: (x0,x1) => { x0.method = x1 },
      yF: (x0,x1) => x0.get(x1),
      yG: (x0,x1) => x0.removeChild(x1),
      yH: (x0,x1) => { x0.max = x1 },
      yI: (x0,x1) => x0.getModifierState(x1),
      z: (string, times) => string.repeat(times),
      zB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      zC: x0 => x0.hash,
      zD: (o, c) => o instanceof c,
      zE: (x0,x1) => { x0.noValidate = x1 },
      zF: x0 => x0.computedStyleMap(),
      zG: x0 => x0.firstChild,
      zH: (x0,x1) => { x0.disabled = x1 },
      zI: x0 => x0.metaKey,

    };

    const baseImports = {
      _: dart2wasm,
      Math: Math,
      Date: Date,
      Object: Object,
      Array: Array,
      Reflect: Reflect,
      WebAssembly: {
        JSTag: WebAssembly.JSTag,
      },
      "": new Proxy({}, { get(_, prop) { return prop; } }),

    };

    

    dartInstance = await WebAssembly.instantiate(this.module, {
      ...baseImports,
      ...additionalImports,
      
    });

    return new InstantiatedApp(this, dartInstance);
  }
}

class InstantiatedApp {
  constructor(compiledApp, instantiatedModule) {
    this.compiledApp = compiledApp;
    this.instantiatedModule = instantiatedModule;
  }

  // Call the main function with the given arguments.
  invokeMain(...args) {
    this.instantiatedModule.exports.$invokeMain(args);
  }
}
