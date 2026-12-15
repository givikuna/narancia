(function(){
  var fs, path, ref$, shouldIgnore, sortNodes, walkDir, walkFs, out$ = typeof exports != 'undefined' && exports || this;
  fs = require('fs');
  path = require('path');
  ref$ = require('../../../lib/lib'), shouldIgnore = ref$.shouldIgnore, sortNodes = ref$.sortNodes;
  out$.walkDir = walkDir = curry$(function(dirPath, relPrefix, depth, config){
    var entries, e, nodes, i$, len$, entry, name, rel, isDir, full, children, named, node, ref$, fn1$ = curry$(function(x$, y$){
      return x$ < y$;
    }), fn2$ = curry$(function(x$, y$){
      return x$ + y$;
    });
    if (curry$(function(x$, y$){
      return x$ && y$;
    })(curry$(function(x$, y$){
      return x$ !== y$;
    })(null, config.maxDepth), curry$(function(x$, y$){
      return x$ >= y$;
    })(depth, config.maxDepth))) {
      return [];
    }
    entries = null;
    try {
      entries = fs.readdirSync(dirPath, {
        withFileTypes: true
      });
    } catch (e$) {
      e = e$;
      return [];
    }
    nodes = [];
    for (i$ = 0, len$ = entries.length; i$ < len$; ++i$) {
      entry = entries[i$];
      name = fn$(
      entry);
      rel = fn1$(0, relPrefix.length) ? relPrefix + "/" + name : name;
      isDir = entry.isDirectory();
      if (shouldIgnore(name, rel, isDir, config)) {
        continue;
      }
      if (isDir) {
        full = path.join(dirPath, name);
        children = walkDir(full, rel, fn2$(1, depth), config);
        nodes.push((named = {
          name: name,
          isDir: true
        }, node = (ref$ = clone$(named), ref$.children = children, ref$), node));
      } else {
        nodes.push({
          name: name,
          isDir: false
        });
      }
    }
    return sortNodes(nodes, config.dirsFirst);
    function fn$(it){
      return it.name;
    }
  });
  out$.walkFs = walkFs = curry$(function(rootDir, config){
    var rootName, children;
    rootName = curry$(function(x$, y$){
      return x$ !== y$;
    })(null, config.rootName)
      ? config.rootName
      : path.basename(rootDir);
    children = walkDir(rootDir, '', 0, config);
    return curry$(function(v1, v2, v3){
      return {
        name: v1,
        isDir: v2,
        children: v3
      };
    })(rootName, true, children);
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
  function clone$(it){
    function fun(){} fun.prototype = it;
    return new fun;
  }
}).call(this);
