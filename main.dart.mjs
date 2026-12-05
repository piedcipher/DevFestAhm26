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
            AB: x0 => new Uint16Array(x0),
      AC: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      AD: o => {
        if (o === null || o === undefined) return 0;
        if (typeof(o) === 'string') return 1;
        return 2;
      },
      AE: (x0,x1) => x0.matchMedia(x1),
      AF: x0 => x0.pointerType,
      AG: (d, digits) => d.toFixed(digits),
      AH: x0 => x0.arrayBuffer(),
      AI: (x0,x1) => { x0.disabled = x1 },
      AJ: x0 => x0.duration,
      B: s => printToConsole(s),
      BB: x0 => new Int32Array(x0),
      BC: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      BD: x0 => x0.tabIndex,
      BE: x0 => x0.matches,
      BF: x0 => x0.pointerId,
      BG: x0 => x0.maxHeight,
      BH: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      BI: (x0,x1) => { x0.scrollLeft = x1 },
      BJ: (x0,x1) => x0.decode(x1),
      C: Function.prototype.call.bind(Number.prototype.toString),
      CB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI32ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      CC: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      CD: (x0,x1) => x0.contains(x1),
      CE: f => f.dartFunction,
      CF: x0 => x0.getCoalescedEvents(),
      CG: x0 => x0.maxWidth,
      CH: x0 => x0.status,
      CI: (x0,x1) => { x0.spellcheck = x1 },
      CJ: (x0,x1) => ({frameIndex: x0,completeFramesOnly: x1}),
      D: Function.prototype.call.bind(BigInt.prototype.toString),
      DB: x0 => new Uint32Array(x0),
      DC: (x0,x1) => x0.querySelector(x1),
      DD: x0 => x0.activeElement,
      DE: o => typeof o === 'function' && o[jsWrappedDartFunctionSymbol] === true,
      DF: s => s.trimLeft(),
      DG: x0 => x0.minHeight,
      DH: (x0,x1) => x0.fetch(x1),
      DI: (x0,x1) => { x0.disabled = x1 },
      DJ: x0 => x0.image,
      E: (exn) => {
        let stackString = exn.toString();
        let frames = stackString.split('\n');
        let drop = 4;
        if (frames[0].startsWith('Error')) {
            drop += 1;
        }
        return frames.slice(drop).join('\n');
      },
      EB: x0 => new Float32Array(x0),
      EC: (x0,x1) => x0.item(x1),
      ED: x0 => x0.parentNode,
      EE: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      EF: s => s.toUpperCase(),
      EG: x0 => x0.minWidth,
      EH: x0 => x0.content,
      EI: (a, i) => a.splice(i, 1),
      EJ: x0 => x0.close(),
      F: o => String(o),
      FB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmF32ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      FC: x0 => x0.length,
      FD: x0 => x0.tagName,
      FE: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      FF: (x0,x1) => x0.test(x1),
      FG: (x0,x1) => x0.removeProperty(x1),
      FH: x0 => x0.document,
      FI: a => a.pop(),
      FJ: x0 => new window.ImageDecoder(x0),
      G: () => new Error().stack,
      GB: x0 => new Float64Array(x0),
      GC: (x0,x1) => x0.querySelectorAll(x1),
      GD: x0 => x0.target,
      GE: (p, s, f) => p.then(s, (e) => f(e, e === undefined)),
      GF: (x0,x1) => x0[x1],
      GG: (x0,x1) => x0.add(x1),
      GH: () => typeof dartUseDateNowForTicks !== "undefined",
      GI: x0 => new WeakRef(x0),
      GJ: (x0,x1,x2,x3) => ({type: x0,data: x1,premultiplyAlpha: x2,colorSpaceConversion: x3}),
      H: s => JSON.stringify(s),
      HB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmF64ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      HC: (x0,x1) => x0.getAttribute(x1),
      HD: x0 => x0.clientY,
      HE: (o, i) => o[i],
      HF: x0 => x0.index,
      HG: x0 => x0.data,
      HH: () => Date.now(),
      HI: x0 => x0.deref(),
      HJ: x0 => x0.name,
      I: Function.prototype.call.bind(Number.prototype.toString),
      IB: x0 => new ArrayBuffer(x0),
      IC: x0 => x0.remove(),
      ID: x0 => x0.clientX,
      IE: o => o.length,
      IF: x0 => x0.flags,
      IG: (x0,x1) => x0.removeAttribute(x1),
      IH: () => 1000 * performance.now(),
      II: () => globalThis.WeakRef,
      IJ: x0 => x0.repetitionCount,
      J: Function.prototype.call.bind(String.prototype.indexOf),
      JB: (x0,x1,x2) => new Uint8Array(x0,x1,x2),
      JC: (x0,x1) => x0.appendChild(x1),
      JD: (x0,x1,x2) => x0.addEventListener(x1,x2),
      JE: o => {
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
      JF: (x0,x1) => x0.error(x1),
      JG: (x0,x1) => { x0.value = x1 },
      JH: (x0,x1) => x0.decode(x1),
      JI: (o, offsetInBytes, lengthInBytes) => {
        var dst = new ArrayBuffer(lengthInBytes);
        new Uint8Array(dst).set(new Uint8Array(o, offsetInBytes, lengthInBytes));
        return new DataView(dst);
      },
      JJ: x0 => x0.frameCount,
      K: (s, p, i) => s.lastIndexOf(p, i),
      KB: (x0,x1,x2) => new DataView(x0,x1,x2),
      KC: (x0,x1) => x0.append(x1),
      KD: (x0,x1,x2) => x0.setAttribute(x1,x2),
      KE: (x0,x1,x2,x3) => x0.register(x1,x2,x3),
      KF: () => globalThis.console,
      KG: (x0,x1) => { x0.value = x1 },
      KH: (x0,x1,x2) => x0.slice(x1,x2),
      KI: (a, s, e) => a.slice(s, e),
      KJ: x0 => x0.selectedTrack,
      L: (exn) => {
        if (exn instanceof Error) {
          return exn.stack;
        } else {
          return null;
        }
      },
      LB: (o, p) => o[p],
      LC: (x0,x1,x2,x3) => x0.setProperty(x1,x2,x3),
      LD: (x0,x1) => x0.closest(x1),
      LE: () => globalThis.window.FinalizationRegistry,
      LF: s => s.trimRight(),
      LG: x0 => x0.value,
      LH: x0 => new Uint8Array(x0),
      LI: x0 => x0.pop(),
      LJ: x0 => x0.completed,
      M: o => o === undefined,
      MB: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      MC: x0 => x0.style,
      MD: (ms, c) =>
      setTimeout(() => dartInstance.exports.$invokeCallback(c),ms),
      ME: x0 => new window.FinalizationRegistry(x0),
      MF: x0 => x0.blur(),
      MG: x0 => x0.selectionDirection,
      MH: (x0,x1) => x0.adoptText(x1),
      MI: () => new AbortController(),
      MJ: x0 => x0.ready,
      N: (c) =>
      queueMicrotask(() => dartInstance.exports.$invokeCallback(c)),
      NB: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      NC: x0 => x0.debugShowSemanticsNodes,
      ND: (handle) => clearTimeout(handle),
      NE: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      NF: (x0,x1) => x0.setPointerCapture(x1),
      NG: x0 => x0.selectionStart,
      NH: x0 => x0.first(),
      NI: (x0,x1) => globalThis.fetch(x0,x1),
      NJ: x0 => x0.tracks,
      O: (x0,x1) => x0.didCreateEngineInitializer(x1),
      OB: o => o.byteOffset,
      OC: o => o,
      OD: x0 => x0.maxTouchPoints,
      OE: (x0,x1) => x0.unregister(x1),
      OF: x0 => x0.button,
      OG: x0 => x0.selectionEnd,
      OH: x0 => x0.next(),
      OI: (x0,x1,x2,x3,x4,x5) => ({method: x0,headers: x1,body: x2,credentials: x3,redirect: x4,signal: x5}),
      OJ: () => globalThis.window.ImageDecoder,
      P: (x0,x1) => ({initializeEngine: x0,autoStart: x1}),
      PB: o => o.buffer,
      PC: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'boolean') return 1;
        return 2;
      },
      PD: x0 => x0.platform,
      PE: x0 => x0.preventDefault(),
      PF: (x0,x1) => x0.prepend(x1),
      PG: x0 => x0.value,
      PH: x0 => x0.current(),
      PI: (x0,x1) => x0.get(x1),
      PJ: x0 => x0.hostElement,
      Q: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      QB: Function.prototype.call.bind(DataView.prototype.getUint8),
      QC: (x0,x1) => x0.warn(x1),
      QD: s => new Date(s * 1000).getTimezoneOffset() * 60,
      QE: x0 => x0.parent,
      QF: x0 => x0.parentElement,
      QG: x0 => x0.selectionDirection,
      QH: (x0,x1) => new Intl.v8BreakIterator(x0,x1),
      QI: (x0,x1) => x0.forEach(x1),
      QJ: x0 => x0.location,
      R: (wasmFunction,f) => finalizeWrapper(f, function() { return wasmFunction(f,arguments.length) }),
      RB: (b, o) => new DataView(b, o),
      RC: x0 => x0.console,
      RD: Date.now,
      RE: x0 => x0.timeStamp,
      RF: x0 => x0.innerHeight,
      RG: x0 => x0.selectionStart,
      RH: x0 => x0.v8BreakIterator,
      RI: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1,x2) { return wasmFunction(f,arguments.length,x0,x1,x2) }),
      RJ: (x0,x1) => x0.getModifierState(x1),
      S: x0 => new Promise(x0),
      SB: (b, o, l) => new DataView(b, o, l),
      SC: () => globalThis.window,
      SD: (x0,x1) => x0.contains(x1),
      SE: (x0,x1) => x0.hasAttribute(x1),
      SF: x0 => x0.innerWidth,
      SG: x0 => x0.selectionEnd,
      SH: () => globalThis.Intl,
      SI: x0 => x0.name,
      SJ: x0 => x0.metaKey,
      T: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      TB: Function.prototype.call.bind(DataView.prototype.getFloat64),
      TC: (o, c) => o instanceof c,
      TD: (decoder, codeUnits) => decoder.decode(codeUnits),
      TE: x0 => x0.type,
      TF: x0 => x0.height,
      TG: (x0,x1) => { x0.name = x1 },
      TH: (x0,x1) => x0.segment(x1),
      TI: x0 => x0.statusText,
      TJ: x0 => x0.altKey,
      U: (x0,x1,x2) => x0.call(x1,x2),
      UB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      UC: (x0,x1) => x0.exec(x1),
      UD: () => new TextDecoder("utf-8", {fatal: true}),
      UE: (x0,x1) => x0.getModifierState(x1),
      UF: x0 => x0.width,
      UG: (x0,x1) => { x0.placeholder = x1 },
      UH: x0 => x0.index,
      UI: x0 => x0.url,
      UJ: x0 => x0.ctrlKey,
      V: (constructor, args) => {
        const factoryFunction = constructor.bind.apply(
            constructor, [null, ...args]);
        return new factoryFunction();
      },
      VB: Function.prototype.call.bind(DataView.prototype.setFloat64),
      VC: x0 => x0.length,
      VD: () => new TextDecoder("utf-8", {fatal: false}),
      VE: x0 => x0.buttons,
      VF: x0 => x0.clientHeight,
      VG: (x0,x1) => { x0.autocomplete = x1 },
      VH: x0 => x0.next(),
      VI: x0 => x0.status,
      VJ: x0 => x0.isComposing,
      W: x0 => new Array(x0),
      WB: (t, s) => t.set(s),
      WC: (x0,x1) => { x0.lastIndex = x1 },
      WD: (helper, jsTypedArray, jsOffset, wasmArray, wasmArrayOffset, length) => {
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
      WE: x0 => x0.ctrlKey,
      WF: x0 => x0.clientWidth,
      WG: (x0,x1) => { x0.type = x1 },
      WH: x0 => x0.value,
      WI: x0 => x0.cancel(),
      WJ: x0 => x0.code,
      X: o => [o],
      XB: Function.prototype.call.bind(DataView.prototype.setFloat32),
      XC: (s, m) => {
        try {
          return new RegExp(s, m);
        } catch (e) {
          return String(e);
        }
      },
      XD: (s) => +s,
      XE: x0 => x0.getBoundingClientRect(),
      XF: x0 => x0.isConnected,
      XG: (x0,x1) => { x0.name = x1 },
      XH: x0 => x0.done,
      XI: x0 => x0.getReader(),
      XJ: x0 => x0.repeat,
      Y: (o0, o1) => [o0, o1],
      YB: Function.prototype.call.bind(DataView.prototype.getFloat32),
      YC: (string, times) => string.repeat(times),
      YD: s => {
        if (!/^\s*[+-]?(?:Infinity|NaN|(?:\.\d+|\d+(?:\.\d*)?)(?:[eE][+-]?\d+)?)\s*$/.test(s)) {
          return NaN;
        }
        return parseFloat(s);
      },
      YE: x0 => x0.y,
      YF: x0 => x0.head,
      YG: (x0,x1) => { x0.placeholder = x1 },
      YH: (o, m, a) => o[m].apply(o, a),
      YI: x0 => x0.read(),
      YJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      Z: (o0, o1, o2) => [o0, o1, o2],
      ZB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      ZC: o => o instanceof RegExp,
      ZD: s => s.trim(),
      ZE: x0 => x0.x,
      ZF: (x0,x1) => { x0.content = x1 },
      ZG: (x0,x1) => { x0.tabIndex = x1 },
      ZH: x0 => x0.iterator,
      ZI: x0 => x0.value,
      ZJ: x0 => x0.userAgent,
      a: (o0, o1, o2, o3) => [o0, o1, o2, o3],
      aB: Function.prototype.call.bind(DataView.prototype.getUint32),
      aC: x0 => x0.dotAll,
      aD: x0 => x0.classList,
      aE: x0 => x0.top,
      aF: (x0,x1) => { x0.name = x1 },
      aG: (x0,x1) => { x0.scrollTop = x1 },
      aH: () => globalThis.Symbol,
      aI: x0 => x0.done,
      aJ: x0 => x0.navigator,
      b: (x0,x1,x2) => { x0[x1] = x2 },
      bB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      bC: x0 => x0.unicode,
      bD: x0 => x0.relatedTarget,
      bE: x0 => x0.left,
      bF: (x0,x1) => x0.removeChild(x1),
      bG: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      bH: (x0,x1) => new Intl.Segmenter(x0,x1),
      bI: x0 => x0.body,
      bJ: (x0,x1,x2,x3) => x0.open(x1,x2,x3),
      c: o => o,
      cB: Function.prototype.call.bind(DataView.prototype.getInt32),
      cC: x0 => x0.ignoreCase,
      cD: x0 => x0.hasFocus(),
      cE: x0 => x0.scrollTop,
      cF: x0 => x0.firstChild,
      cG: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      cH: x0 => x0.Segmenter,
      cI: x0 => x0.headers,
      cJ: () => globalThis.window,
      d: (o, p) => o[p],
      dB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      dC: x0 => x0.multiline,
      dD: x0 => x0.shiftKey,
      dE: x0 => x0.offsetTop,
      dF: x0 => x0.viewConstraints,
      dG: s => {
        if (/[[\]{}()*+?.\\^$|]/.test(s)) {
            s = s.replace(/[[\]{}()*+?.\\^$|]/g, '\\$&');
        }
        return s;
      },
      dH: x0 => x0.buffer,
      dI: x0 => x0.signal,
      dJ: (x0,x1) => x0.getItem(x1),
      e: () => globalThis,
      eB: Function.prototype.call.bind(DataView.prototype.getUint16),
      eC: (string, token) => string.split(token),
      eD: x0 => x0.body,
      eE: x0 => x0.scrollLeft,
      eF: x0 => x0.hostElement,
      eG: x0 => x0.keyCode,
      eH: x0 => x0.wasmMemory,
      eI: (x0,x1) => x0.debug(x1),
      eJ: x0 => x0.localStorage,
      f: (x0,x1) => ({addView: x0,removeView: x1}),
      fB: o => o instanceof Uint16Array,
      fC: (a, i) => a[i],
      fD: x0 => x0.visibilityState,
      fE: x0 => x0.offsetLeft,
      fF: x0 => ({runApp: x0}),
      fG: (x0,x1) => x0.scrollIntoView(x1),
      fH: () => globalThis.window._flutter_skwasmInstance,
      fI: (x0,x1,x2,x3,x4,x5,x6,x7,x8,x9) => x0.drawImage(x1,x2,x3,x4,x5,x6,x7,x8,x9),
      fJ: (x0,x1) => x0.key(x1),
      g: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      gB: Function.prototype.call.bind(DataView.prototype.getInt16),
      gC: a => a.length,
      gD: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      gE: x0 => x0.offsetParent,
      gF: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      gG: x0 => x0.multiViewEnabled,
      gH: () => new TextDecoder(),
      gI: (x0,x1) => x0.getContext(x1),
      gJ: x0 => x0.length,
      h: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      hB: o => o instanceof Int16Array,
      hC: o => o instanceof Array,
      hD: x0 => x0.disconnect(),
      hE: x0 => x0.offsetY,
      hF: Function.prototype.call.bind(DataView.prototype.getBigInt64),
      hG: (x0,x1) => x0.replaceWith(x1),
      hH: (map, o, v) => map.set(o, v),
      hI: (x0,x1) => { x0.height = x1 },
      hJ: (x0,x1,x2) => x0.setItem(x1,x2),
      i: (l, r) => l === r,
      iB: o => o instanceof Uint8ClampedArray,
      iC: x0 => x0.userAgent,
      iD: x0 => new Intl.Locale(x0),
      iE: x0 => x0.offsetX,
      iF: (o, start, length) => new BigInt64Array(o.buffer, o.byteOffset + start, length),
      iG: (x0,x1) => { x0.className = x1 },
      iH: (map, o) => map.get(o),
      iI: (x0,x1) => { x0.width = x1 },
      iJ: x0 => x0.extraAssets,
      j: x0 => x0.random(),
      jB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      jC: x0 => x0.navigator,
      jD: x0 => x0.region,
      jE: (o, p, r) => o.replaceAll(p, () => r),
      jF: (x0,x1,x2,x3) => x0.pushState(x1,x2,x3),
      jG: (x0,x1) => { x0.action = x1 },
      jH: () => new WeakMap(),
      jI: (x0,x1) => x0.transferFromImageBitmap(x1),
      jJ: x0 => x0.fontManifest,
      k: o => o,
      kB: Function.prototype.call.bind(DataView.prototype.setInt32),
      kC: Object.is,
      kD: x0 => x0.script,
      kE: x0 => x0.deltaMode,
      kF: x0 => x0.history,
      kG: (x0,x1) => { x0.method = x1 },
      kH: x0 => x0.debugSkipFontRetryDelay,
      kI: x0 => x0.height,
      kJ: x0 => x0.assetManifest,
      l: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'number') return 1;
        return 2;
      },
      lB: Function.prototype.call.bind(DataView.prototype.setUint32),
      lC: Function.prototype.call.bind(String.prototype.toLowerCase),
      lD: x0 => x0.language,
      lE: x0 => x0.deltaY,
      lF: x0 => x0.search,
      lG: (x0,x1) => { x0.noValidate = x1 },
      lH: (x0,x1,x2) => x0.set(x1,x2),
      lI: x0 => x0.width,
      lJ: x0 => x0.buildConfig,
      m: () => globalThis.Math,
      mB: Function.prototype.call.bind(DataView.prototype.setInt16),
      mC: x0 => x0.vendor,
      mD: x0 => x0.languages,
      mE: x0 => x0.deltaX,
      mF: x0 => x0.location,
      mG: x0 => x0.click(),
      mH: x0 => x0.fontFallbackBaseUrl,
      mI: x0 => x0.rasterEndMilliseconds,
      mJ: x0 => x0.getReader(),
      n: (x0,x1,x2,x3) => x0.addEventListener(x1,x2,x3),
      nB: Function.prototype.call.bind(DataView.prototype.setUint16),
      nC: (x0,x1) => x0.createTextNode(x1),
      nD: (x0,x1) => x0.observe(x1),
      nE: x0 => x0.wheelDeltaY,
      nF: x0 => x0.pathname,
      nG: (x0,x1) => x0.getElementsByClassName(x1),
      nH: x0 => x0.language,
      nI: x0 => x0.rasterStartMilliseconds,
      nJ: x0 => x0.value,
      o: b => !!b,
      oB: Function.prototype.call.bind(DataView.prototype.setUint8),
      oC: (x0,x1) => { x0.id = x1 },
      oD: x0 => new ResizeObserver(x0),
      oE: x0 => x0.wheelDeltaX,
      oF: (x0,x1,x2,x3) => x0.replaceState(x1,x2,x3),
      oG: (x0,x1) => x0.dispatchEvent(x1),
      oH: (handle) => clearInterval(handle),
      oI: x0 => x0.imageBitmaps,
      oJ: x0 => x0.done,
      p: () => globalThis.document,
      pB: Function.prototype.call.bind(DataView.prototype.setInt8),
      pC: (x0,x1) => { x0.nonce = x1 },
      pD: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      pE: x0 => x0.bottom,
      pF: o => Object.keys(o),
      pG: (x0,x1) => x0.createEvent(x1),
      pH: (ms, c) =>
      setInterval(() => dartInstance.exports.$invokeCallback(c), ms),
      pI: x0 => x0.canvasKitMaximumSurfaces,
      pJ: x0 => x0.read(),
      q: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      qB: Function.prototype.call.bind(DataView.prototype.getInt8),
      qC: x0 => x0.nonce,
      qD: (x0,x1) => x0.getPropertyValue(x1),
      qE: x0 => x0.right,
      qF: o => {
        const proto = Object.getPrototypeOf(o);
        return proto === Object.prototype || proto === null;
      },
      qG: (x0,x1,x2,x3) => x0.initEvent(x1,x2,x3),
      qH: () => Date.now(),
      qI: x0 => x0.close(),
      qJ: x0 => x0.body,
      r: (x0,x1) => x0.focus(x1),
      rB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      rC: () => globalThis.window.flutterConfiguration,
      rD: x0 => globalThis.parseFloat(x0),
      rE: x0 => x0.clientY,
      rF: x0 => x0.state,
      rG: x0 => x0.readText(),
      rH: (x0,x1,x2) => x0.moveBefore(x1,x2),
      rI: (x0,x1,x2,x3,x4,x5) => x0.createImageBitmap(x1,x2,x3,x4,x5),
      rJ: (x0,x1) => new OffscreenCanvas(x0,x1),
      s: () => ({}),
      sB: (helper, jsTypedArray, jsOffset, wasmArray, wasmArrayOffset, length) => {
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
      sC: (x0,x1) => x0.attachShadow(x1),
      sD: (x0,x1) => x0.getComputedStyle(x1),
      sE: x0 => x0.clientX,
      sF: x0 => x0.hash,
      sG: x0 => x0.clipboard,
      sH: (x0,x1,x2) => x0.insertBefore(x1,x2),
      sI: (x0,x1) => x0.createImageBitmap(x1),
      sJ: x0 => x0.assetBase,
      t: (o, p, v) => o[p] = v,
      tB: (moduleBytes, length) => {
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
      tC: (x0,x1) => x0.createElement(x1),
      tD: x0 => x0.documentElement,
      tE: x0 => x0.changedTouches,
      tF: x0 => x0.state,
      tG: (x0,x1) => x0.writeText(x1),
      tH: x0 => x0.id,
      tI: x0 => new Blob(x0),
      tJ: x0 => x0.loader,
      u: () => [],
      uB: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      uC: x0 => x0.scale,
      uD: (x0,x1) => x0.get(x1),
      uE: x0 => x0.key,
      uF: (x0,x1) => x0.go(x1),
      uG: x0 => x0.unlock(),
      uH: x0 => x0.offsetHeight,
      uI: x0 => x0.close(),
      uJ: () => globalThis._flutter,
      v: (a, i) => a.push(i),
      vB: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      vC: x0 => x0.visualViewport,
      vD: x0 => x0.computedStyleMap(),
      vE: x0 => x0.identifier,
      vF: (x0,x1) => x0.querySelectorAll(x1),
      vG: (x0,x1) => x0.lock(x1),
      vH: x0 => x0.offsetWidth,
      vI: x0 => x0.naturalHeight,
      w: x0 => new Int8Array(x0),
      wB: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      wC: x0 => x0.devicePixelRatio,
      wD: (o, p) => p in o,
      wE: x0 => x0.touches,
      wF: (x0,x1) => x0.requestAnimationFrame(x1),
      wG: x0 => x0.orientation,
      wH: x0 => x0.stopPropagation(),
      wI: x0 => x0.naturalWidth,
      x: x0 => new Uint8Array(x0),
      xB: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      xC: x0 => x0.height,
      xD: (x0,x1) => { x0.textContent = x1 },
      xE: x0 => x0.pressure,
      xF: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      xG: (x0,x1) => x0.querySelector(x1),
      xH: x0 => x0.disabled,
      xI: (x0,x1) => { x0.src = x1 },
      y: x0 => new Uint8ClampedArray(x0),
      yB: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      yC: x0 => x0.width,
      yD: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      yE: x0 => x0.tiltY,
      yF: x0 => x0.now(),
      yG: (x0,x1) => { x0.title = x1 },
      yH: (x0,x1) => { x0.min = x1 },
      yI: x0 => x0.displayHeight,
      z: x0 => new Int16Array(x0),
      zB: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      zC: x0 => x0.screen,
      zD: x0 => x0.matches,
      zE: x0 => x0.tiltX,
      zF: x0 => x0.performance,
      zG: (x0,x1) => x0.vibrate(x1),
      zH: (x0,x1) => { x0.max = x1 },
      zI: x0 => x0.displayWidth,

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
