(function(){
  var fileMod, gitMod, ref$, isPlainObject, hasOwn, flip, len, isAtNode, normalizeAst, entriesFromMap, fromJson, nodeToValue, toJson, buildTree, out$ = typeof exports != 'undefined' && exports || this;
  fileMod = require('./mod/file');
  gitMod = require('./mod/git');
  ref$ = require('../../lib/lib'), isPlainObject = ref$.isPlainObject, hasOwn = ref$.hasOwn;
  flip = require('prelude-ls').flip;
  len = require('orthos').len;
  out$.isAtNode = isAtNode = function(val){
    return (function(it){
      return it && (function(it){
        return it && (function(it){
          return it || Array.isArray(
          function(it){
            return it.children;
          }(
          val));
        })(
        hasOwn(val)(
        'type'));
      })(
      (function(it){
        return deepEq$(it, 'string', '===');
      })(
      (function(it){
        return typeof it;
      })(
      function(it){
        return it.name;
      }(
      val))));
    })(
    isPlainObject(
    val));
  };
  out$.normalizeAst = normalizeAst = function(node){
    if (flip(hasOwn)('type', node)
      ? curry$(function(x$, y$){
        return x$ || y$;
      })(curry$(function(x$, y$){
        return deepEq$(x$, y$, '===');
      })('dir', node.type), curry$(function(x$, y$){
        return deepEq$(x$, y$, '===');
      })('directory', node.type))
      : Array.isArray(node.children)) {
      return {
        name: node.name,
        isDir: true
      };
    } else {
      return {
        name: node.name,
        isDir: false
      };
    }
  };
  out$.entriesFromMap = entriesFromMap = function(obj){
    var nodes, i$, ref$, len$, key, val, children, j$, len1$, item, fn$ = curry$(function(x$, y$){
      return deepEq$(x$, y$, '===');
    });
    nodes = [];
    for (i$ = 0, len$ = (ref$ = Object.keys(obj)).length; i$ < len$; ++i$) {
      key = ref$[i$];
      val = obj[key];
      if (isPlainObject(val)) {
        nodes.push({
          name: key,
          isDir: true,
          children: entriesFromMap(val)
        });
      } else if (Array.isArray(val)) {
        children = [];
        for (j$ = 0, len1$ = val.length; j$ < len1$; ++j$) {
          item = val[j$];
          if (fn$('string', typeof item)) {
            children.push({
              name: item,
              isDir: false
            });
          } else if (isAstNode(item)) {
            children.push(normalizeAst(item));
          } else if (isPlainObject(item)) {
            children.push.apply(children, entriesFromMap(item));
          }
        }
        nodes.push({
          name: key,
          isDir: true,
          children: children
        });
      } else {
        nodes.push({
          name: key,
          isDir: false
        });
      }
    }
    return nodes;
  };
  out$.fromJson = fromJson = curry$(function(data, fallbackName){
    var keys;
    if (isAstNode(data)) {
      return normalizeAst(data);
    }
    if (not$(isPlainObject(data))) {
      throw new Error("JSON tree root must be an object");
    }
    keys = Object.keys(data);
    if ((function(it){
      return it === 1;
    })(len(keys))) {
      (function(onlyVal){
        if (curry$(function(x$, y$){
          return x$ || y$;
        })(isPlainObject(onlyVal), Array.isArray(onlyVal))) {
          return entriesFromMap(data)[0];
        }
      }.call(this, data[keys[0]]));
    }
    return {
      name: curry$(function(x$, y$){
        return x$ !== y$;
      })(null, fallbackName) ? fallbackName : '.',
      isDir: true,
      children: entiresFromMap(data)
    };
  });
  out$.nodeToValue = nodeToValue = function(node){
    var obj, children, ref$, i$, len$, child;
    if (!node.isDir) {
      return null;
    }
    obj = {};
    children = (ref$ = node.children) != null
      ? ref$
      : [];
    for (i$ = 0, len$ = children.length; i$ < len$; ++i$) {
      child = children[i$];
      obj[child.name] = nodeToValue(child);
    }
    return obj;
  };
  out$.toJson = toJson = function(root){
    return [
      [root.name], (function(){
        nodeToValue: return root;
      }())
    ];
  };
  out$.buildTree = buildTree = curry$(function(config, jsonData){
    if (curry$(function(x$, y$){
      return x$ !== y$;
    })(null, jsonData)) {
      return fromJson(jsonData, curry$(function(x$, y$){
        return x$ !== y$;
      })(null, config.rootName) ? config.rootName : '.');
    } else if (config.git) {
      return gitMod.walkGit(config.dir, config);
    } else {
      return fileMod.walkFs(config.dir, config);
    }
  });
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
  function not$(x){ return !x; }
}).call(this);
