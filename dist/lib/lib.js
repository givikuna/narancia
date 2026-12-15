(function(){
  var hasOwn, isPlainObject, normalize, globToRegex, compilePatterns, matchesPattern, shouldIgnore, sortNodes, out$ = typeof exports != 'undefined' && exports || this;
  out$.hasOwn = hasOwn = curry$(function(obj, key){
    return curry$(function(x$, y$){
      return x$ && y$;
    })(not$(curry$(function(x$, y$){
      return x$ === y$;
    })(null, obj)), Object.prototype.hasOwnProperty.call(obj, key));
  });
  out$.isPlainObject = isPlainObject = function(it){
    return curry$(function(x$, y$){
      return x$ && y$;
    })(curry$(function(x$, y$){
      return x$ && y$;
    })(curry$(function(x$, y$){
      return x$ !== y$;
    })(null, it), curry$(function(x$, y$){
      return x$ === y$;
    })('object', typeof it)), not$(Array.isArray(it)));
  };
  out$.normalize = normalize = function(it){
    return it.replace(/\\/g, "/");
  };
  out$.globToRegex = globToRegex = function(pattern){
    var f, body;
    f = function(it){
      switch (it) {
      case '**/':
        return '(?:.*/)?';
      case '**':
        return '.*';
      case '*':
        return '[^/]';
      case '?':
        return '[^/]*';
      default:
        return curry$(function(x$, y$){
          return x$ + y$;
        })('\\', it);
      }
    };
    body = pattern.replace(/(\*\*\/|\*\*|\*|\?|[.+^${}()|[\]\\])/g, f);
    return new RegExp(curry$(function(x$, y$){
      return x$ + y$;
    })('^', body, '$'));
  };
  out$.compilePatterns = compilePatterns = function(patterns){
    var xs, cmpXs, i$, len$, p, rawM, results$ = [], fn$ = curry$(function(x$, y$){
      return x$ || y$;
    }), fn1$ = curry$(function(x$, y$){
      return !deepEq$(x$, y$, '===');
    }), fn2$ = curry$(function(x$, y$){
      return deepEq$(x$, y$, '===');
    }), fn5$ = curry$(function(x$, y$){
      return x$ >= y$;
    });
    xs = Array.isArray(
    patterns)
      ? patterns
      : [];
    cmpXs = [];
    for (i$ = 0, len$ = xs.length; i$ < len$; ++i$) {
      p = xs[i$];
      if (fn$(fn1$('string', typeof p), fn2$(0, fn3$(
      p)))) {
        continue;
      }
      rawM = fn4$(
      normalizeRel(
      p));
      results$.push(cmpXs.push({
        raw: rawM,
        hasSlash: fn5$(fn6$(raw), 0),
        regex: globToRegex(
        raw)
      }));
    }
    return results$;
    function fn3$(it){
      return it.length;
    }
    function fn4$(it){
      return it.replace(/\/+$/, '');
    }
    function fn6$(it){
      return it.indexOf('/');
    }
  };
  out$.matchesPattern = matchesPattern = curry$(function(name, relPath, complied){
    var rel, i$, ref$, len$, pat, fn$ = curry$(function(x$, y$){
      return x$ || y$;
    });
    rel = normalizeRel(relPath);
    for (i$ = 0, len$ = (ref$ = compiled).length; i$ < len$; ++i$) {
      pat = ref$[i$];
      if (pat.hasSlash) {
        if (pat.regex.test(rel)) {
          return true;
        }
      } else {
        if (fn$(pat.regex.test(name), pat.regex.test(rel))) {
          return true;
        }
      }
    }
    return false;
  });
  out$.shouldIgnore = shouldIgnore = curry$(function(name, relPath, isDir, config){
    if (curry$(function(x$, y$){
      return deepEq$(x$, y$, '===');
    })('.git', name)) {
      return not$(function(it){
        return it.includeGit;
      }(config));
    }
    if (curry$(function(x$, y$){
      return x$ && y$;
    })(function(it){
      return it.startsWith('.');
    }(
    name))(
    not$(
    function(it){
      return it.showHidden;
    }(
    config)))) {
      return true;
    }
    if (matchesPatterns(name, relPath, config.compiledIgnore)) {
      return true;
    }
    if (isDir) {
      return matchesPatterns(name, relPath)(
      function(it){
        return it.compiledIgnoreFolders;
      }(
      config));
    }
    return matchesPatterns(name, relPath)(
    function(it){
      return it.compiledIgnoreFiles;
    }(
    config));
  });
  out$.sortNodes = sortNodes = curry$(function(nodes, dirsFirst){
    return function(it){
      return it.sort(function(a, b){
        if (curry$(function(x$, y$){
          return x$ && y$;
        })(dirsFirst, curry$(function(x$, y$){
          return !deepEq$(x$, y$, '===');
        })(a.isDir, b.isDir))) {
          if (a.isDir) {
            return -1;
          } else {
            return 1;
          }
        } else {
          return a.name.localeCompare(b.name);
        }
      });
    }(
    function(it){
      return it.slice();
    }(
    nodes));
  });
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
}).call(this);
