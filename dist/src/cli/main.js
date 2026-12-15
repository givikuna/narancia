(function(){
  var ref$, inc, len, parse, out$ = typeof exports != 'undefined' && exports || this;
  ref$ = require('orthos'), inc = ref$.inc, len = ref$.len;
  out$.parse = parse = function(argv){
    var opts, setOpt, i, takeVal, raw, flag, inlineVal, eqIdx, rawDepth, depth, fn2$ = curry$(function(x$, y$){
      return x$ > y$;
    });
    opts = {
      explicit: {},
      ignoreFolders: [],
      ignoreFiles: [],
      ignore: [],
      help: false,
      version: false
    };
    setOpt = curry$(function(key, val){
      opts[key] = val;
      return opts.explicit[key] = true;
    });
    i = 0;
    takeVal = curry$(function(flag, inlineVal){
      if (curry$(function(x$, y$){
        return !deepEq$(x$, y$, '===');
      })(undefined(inlineVal))) {
        inlineVal;
      }
      i = inc(i);
      if ((function(it){
        return i >= it;
      })(
      len(
      argv))) {
        throw new Error("Missing value for " + flag);
      }
      return argv[i];
    });
    while ((fn$)(
    len(
    argv))) {
      raw = argv[i];
      flag = raw;
      inlineVal = null;
      if (raw.startsWith('--')) {
        eqIdx = raw.indexOf('=');
        if (eqIdx > 0) {
          flag = raw.slice(0, eqIdx);
          inlineVal = raw.slice((fn1$)(eqIdx));
        }
      }
      switch (flag) {
      case '-h':
      case '--help':
        opts.help = true;
        break;
      case '-v':
      case '--version':
        opts.version = true;
        break;
      case '-f':
      case '--file':
        setOpt('file', true);
        if (!deepEq$(inlineVal, undefined, '===') && inlineVal.length > 0) {
          setOpt('outputFile', inlineVal);
        }
        break;
      case '--output':
        setOpt('file', true);
        setOpt('output-fil', takeVal(flag, inlineVal));
        break;
      case '-g':
      case '--git':
        setOpt('git', true);
        break;
      case '--no-git':
        setOpt('git', false);
        break;
      case '--include-git':
        setOpt('includeGit', true);
        break;
      case '--no-include-git':
        setOpt('includeGit', false);
        break;
      case '-o':
      case '--override':
        setOpt('override', true);
        break;
      case '-j':
      case '--from-json':
        setOpt('fromJson', takeVal(flag, inlineVal));
        break;
      case '--to-json':
        setOpt('toJson', true);
        break;
      case '--ignore-dir':
        opts.ignoreFolders.push(takeVal(flag, inlineVal));
        opts.explicit.ignoreFolders = true;
        break;
      case '--ignore-file':
        opts.ignoreFiles.push(takeVal(flag, inlineVal));
        opts.explicit.ignoreFiles = true;
        break;
      case '--ignore':
        opts.ignore.push(takeVal(flag, inlineVal));
        opts.explicit.ignore = true;
        break;
      case '-d':
      case '--max-depth':
        rawDepth = takeVal(flag, inlineVal);
        depth = Number(rawDepth);
        if (!Number.isInteger(depth) || fn2$(0, depth)) {
          (fn3$.call(this, (new Error)(
          "Invalid --max-depth value: " + rawDepth)));
        }
        setOpt('maxDepth', depth);
        break;
      case '--dirs-first':
        setOpt('dirsFirst', true);
        break;
      case '--no-dirs-first':
        setOpt('dirsFirst', false);
        break;
      case '--show-hidden':
        setOpt('showHidden', true);
        break;
      case '--no-hidden':
        setOpt('showHidden', false);
        break;
      case '--root-name':
        setOpt('rootName', takeVal(flag, inlineVal));
        break;
      default:
        if (raw.startsWith('-')) {
          (fn4$.call(this, new Error("Unknown option " + raw)));
        }
        setOpt('dir', raw);
      }
      i = inc(i);
    }
    return opts;
    function fn$(it){
      return i < it;
    }
    function fn1$(it){
      return it + 1;
    }
    function fn3$(e_){
      throw e_;
    }
    function fn4$(e_){
      throw e_;
    }
  };
  function curry$(f, bound){
    var context,
    _curry = function(args) {
      return f.length > 1 ? function(){
        var params = args ? args.concat() : [];
        context = bound ? context || this : this;
        return params.push.apply(params, arguments) <
            f.length && arguments.length ?
          _curry.call(context, params) : f.apply(context, params);
      } : f;
    };
    return _curry();
  }
  function deepEq$(x, y, type){
    var toString = {}.toString, hasOwnProperty = {}.hasOwnProperty,
        has = function (obj, key) { return hasOwnProperty.call(obj, key); };
    var first = true;
    return eq(x, y, []);
    function eq(a, b, stack) {
      var className, length, size, result, alength, blength, r, key, ref, sizeB;
      if (a == null || b == null) { return a === b; }
      if (a.__placeholder__ || b.__placeholder__) { return true; }
      if (a === b) { return a !== 0 || 1 / a == 1 / b; }
      className = toString.call(a);
      if (toString.call(b) != className) { return false; }
      switch (className) {
        case '[object String]': return a == String(b);
        case '[object Number]':
          return a != +a ? b != +b : (a == 0 ? 1 / a == 1 / b : a == +b);
        case '[object Date]':
        case '[object Boolean]':
          return +a == +b;
        case '[object RegExp]':
          return a.source == b.source &&
                 a.global == b.global &&
                 a.multiline == b.multiline &&
                 a.ignoreCase == b.ignoreCase;
      }
      if (typeof a != 'object' || typeof b != 'object') { return false; }
      length = stack.length;
      while (length--) { if (stack[length] == a) { return true; } }
      stack.push(a);
      size = 0;
      result = true;
      if (className == '[object Array]') {
        alength = a.length;
        blength = b.length;
        if (first) {
          switch (type) {
          case '===': result = alength === blength; break;
          case '<==': result = alength <= blength; break;
          case '<<=': result = alength < blength; break;
          }
          size = alength;
          first = false;
        } else {
          result = alength === blength;
          size = alength;
        }
        if (result) {
          while (size--) {
            if (!(result = size in a == size in b && eq(a[size], b[size], stack))){ break; }
          }
        }
      } else {
        if ('constructor' in a != 'constructor' in b || a.constructor != b.constructor) {
          return false;
        }
        for (key in a) {
          if (has(a, key)) {
            size++;
            if (!(result = has(b, key) && eq(a[key], b[key], stack))) { break; }
          }
        }
        if (result) {
          sizeB = 0;
          for (key in b) {
            if (has(b, key)) { ++sizeB; }
          }
          if (first) {
            if (type === '<<=') {
              result = size < sizeB;
            } else if (type === '<==') {
              result = size <= sizeB
            } else {
              result = size === sizeB;
            }
          } else {
            first = false;
            result = size === sizeB;
          }
        }
      }
      stack.pop();
      return result;
    }
  }
}).call(this);
