(function(){
  var fs, path, ref$, CONFIG_FILE, DEFAULTS, hasOwn, isPlainObject, compilePatterns, flip, CONFIG_KEYS, readConfigFile, readJsonTree, resolveConfig, out$ = typeof exports != 'undefined' && exports || this;
  fs = require('fs');
  path = require('path');
  ref$ = require('../cli/options'), CONFIG_FILE = ref$.CONFIG_FILE, DEFAULTS = ref$.DEFAULTS;
  ref$ = require('../../lib/lib'), hasOwn = ref$.hasOwn, isPlainObject = ref$.isPlainObject, compilePatterns = ref$.compilePatterns;
  flip = require('prelude-ls').flip;
  CONFIG_KEYS = ['file', 'outputFile', 'git', 'includeGit', 'ignoreFolders', 'ignoreFiles', 'ignore', 'maxDepth', 'dirsFirst', 'showHidden', 'rootName'];
  out$.readConfigFile = readConfigFile = function(rootDir){
    var cfgPath, raw, parsed, e;
    cfgPath = path.join(rootDir, CONFIG_FILE);
    if (not$(fs.existsSync(cfgPath))) {
      return null;
    }
    raw = flip(fs.readFileSync)('utf8', cfgPath);
    parsed = null;
    try {
      parsed = JSON.parse(raw);
    } catch (e$) {
      e = e$;
      throw new Error("failed to parse " + cfgPath + ": " + e);
    }
    if (not$(isPlainObject(parsed))) {
      throw new Error(cfgPath + " must contain a JSON object");
    }
    return parsed;
  };
  out$.readJsonTree = readJsonTree = function(source){
    return (function(raw){
      var e;
      try {
        return JSON.parse(raw);
      } catch (e$) {
        e = e$;
        throw new Error("failed to pares JSON tree (" + source + "): " + e.message);
      }
    }.call(this, curry$(function(x$, y$){
      return deepEq$(x$, y$, '===');
    })('-', source)
      ? fs.readFileSync(0, 'utf8')
      : flip(fs.readFileSync)('utf8', path.resolve(source))));
  };
  out$.resolveConfig = resolveConfig = function(cliOpts){
    var cfg, i$, ref$, len$, key, fileCfg;
    cfg = (function(_obj){
      return Object.assign({}, DEFAULTS, _obj);
    }.call(this, {
      ignoreFolders: DEFAULTS.ignoreFolders.slice(),
      ignoreFiles: DEFAULTS.ignoreFiles.slice(),
      ignore: DEFAULTS.ignore.slice()
    }));
    for (i$ = 0, len$ = (ref$ = Object.keys(cliOpts.explicit)).length; i$ < len$; ++i$) {
      key = ref$[i$];
      cfg[key] = cliOpts[key];
    }
    cfg.dir = path.resolve(cfg.dir);
    if (not$(cfg.override)) {
      fileCfg = readConfigFile(cfg.dir);
      if (fileCfg) {
        for (i$ = 0, len$ = (ref$ = CONFIG_KEYS).length; i$ < len$; ++i$) {
          key = ref$[i$];
          if (hasOwn(fileCfg, key)) {
            cfg[key] = fileCfg[key];
          }
        }
      }
    }
    cfg.compiledIgnoreFolders = compilePatterns(cfg.ignoreFolders);
    cfg.compiledIgnoreFiles = compilePatterns(cfg.ignoreFiles);
    cfg.compiledIgnore = compilePatterns(cfg.ignore);
    return cfg;
  };
  function not$(x){ return !x; }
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
}).call(this);
