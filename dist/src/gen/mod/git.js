(function(){
  var fs, path, cp, fileMod, ref$, shouldIgnore, sortNodes, filter, head, flip, tail, len, runGit, isGitRepo, listTracked, insertTrackedPath, mapToNodes, walkGit, out$ = typeof exports != 'undefined' && exports || this;
  fs = require('fs');
  path = require('path');
  cp = require('child_process');
  fileMod = require('./file');
  ref$ = require('../../../lib/lib'), shouldIgnore = ref$.shouldIgnore, sortNodes = ref$.sortNodes;
  ref$ = require('prelude-ls'), filter = ref$.filter, head = ref$.head, flip = ref$.flip, tail = ref$.tail;
  len = require('orthos').len;
  out$.runGit = runGit = curry$(function(args, cwd){
    return curry$(cp.execFileSync)('git', args)(
    {
      cwd: cwd,
      encoding: 'utf8',
      stdio: ['ignore', 'pipe', 'pipe'],
      maxBuffer: curry$(function(x$, y$){
        return x$ * y$;
      })(64, 1024, 1024)
    });
  });
  out$.isGitRepo = isGitRepo = function(rootDir){
    var e;
    try {
      return (function(out){
        return curry$(function(x$, y$){
          return deepEq$(x$, y$, '===');
        })('true', out.trim());
      }.call(this, runGit(['rev-parse', '--is-inside-work-tree'], rootDir)));
    } catch (e$) {
      e = e$;
      return false;
    }
  };
  out$.listTracked = listTracked = function(rootDir){
    return filter(function(it){
      return (function(it){
        return it > 0;
      })(
      len(
      it));
    })(
    function(it){
      return it.split('\0');
    }(
    runGit(['ls-files', '-z'])(
    rootDir)));
  };
  out$.insertTrackedPath = insertTrackedPath = curry$(function(rootMap, relPath, config){
    var walk;
    walk = curry$(function(cursor, parts, prefix, depth){
      var part, rest, isDir, nextPrefix;
      if (curry$(function(x$, y$){
        return x$ === y$;
      })(0, len(parts))) {
        return;
      }
      part = head(parts);
      rest = tail(parts);
      isDir = compose$(len, (function(it){
        return it > 0;
      }))(rest);
      nextPrefix = prefix ? prefix + "/" + part : part;
      if (shouldIgnore(part, nextPrefix, isDir, config)) {
        return;
      }
      if (curry$(function(x$, y$){
        return x$ && y$;
      })(config.maxDepth !== null, depth >= config.maxDepth)) {
        return;
      }
      if (not$(isDir)) {
        cursor[part] = {
          isDir: false
        };
        return;
      }
      if (not$(cursor[part])) {
        cursor[part] = {
          isDir: true,
          children: {}
        };
      }
      return walk(cursor[part].children, rest, nextPrefix, curry$(function(x$, y$){
        return x$ + y$;
      })(1, depth));
    });
    return walk(rootMap, relPath.split('/'), '', 0);
  });
  out$.mapToNodes = mapToNodes = curry$(function(dirMap, dirsFirst){
    var nodes, i$, ref$, len$, name, entry;
    nodes = [];
    for (i$ = 0, len$ = (ref$ = Object.keys(dirMap)).length; i$ < len$; ++i$) {
      name = ref$[i$];
      entry = dirMap[name];
      if (entry.isDir) {
        nodes.push({
          name: name,
          isDir: true,
          children: mapToNodes(entry.children, dirsFirst)
        });
      } else {
        nodes.push({
          name: name,
          isDir: false
        });
      }
    }
    return sortNodes(nodes, dirsFirst);
  });
  out$.walkGit = walkGit = curry$(function(rootDir, config){
    var rootName, rootMap, i$, ref$, len$, relPath, children, gitPath, stat, gitChildren;
    if (not$(isGitRepo(rootDir))) {
      throw new Error("not a git repository: " + rootDir);
    }
    rootName = config.rootName !== null
      ? config.rootName
      : path.basename(rootDir);
    rootMap = {};
    for (i$ = 0, len$ = (ref$ = listTracked(rootDir)).length; i$ < len$; ++i$) {
      relPath = ref$[i$];
      insertTrackedPath(rootMap, relPath, config);
    }
    children = mapToNodes(rootMap, config.dirsFirst);
    if ((function(it){
      return it && (function(it){
        return it || (function(it){
          return it > 0;
        })(
        function(it){
          return it.maxDepth;
        }(
        config));
      })(
      (function(it){
        return it === null;
      })(
      function(it){
        return it.maxDepth;
      }(
      config)));
    })(
    function(it){
      return it.includeGit;
    }(
    config))) {
      gitPath = flip(path.join)('.git', rootDir);
      if (fs.existsSync(gitPath)) {
        stat = fs.statSync(gitPath);
        if (stat.isDirectory()) {
          gitChildren = fileMod.walkDir(gitPath, '.git', 1, config);
          children.push({
            name: '.git',
            isDir: true,
            children: gitChildren
          });
        }
      } else {
        children.push({
          name: '.git',
          isDir: false
        });
      }
      children = sortNodes(children, config.dirsFirst);
    }
    return {
      name: rootName,
      isDir: true,
      children: children
    };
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
  function compose$() {
    var functions = arguments;
    return function() {
      var i, result;
      result = functions[0].apply(this, arguments);
      for (i = 1; i < functions.length; ++i) {
        result = functions[i](result);
      }
      return result;
    };
  }
  function not$(x){ return !x; }
}).call(this);
