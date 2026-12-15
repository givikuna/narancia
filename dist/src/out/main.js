(function(){
  var fs, path, emit, out$ = typeof exports != 'undefined' && exports || this;
  fs = require('fs');
  path = require('path');
  out$.emit = emit = curry$(function(content, config){
    var payload;
    payload = content.endsWith('\n')
      ? content
      : content + "\n";
    if (config.file) {
      return function(target){
        return curry$(fs.writeFileSync)(target, payload);
      }(path.isAbsolute(config.outputFile)
        ? config.outputFile
        : curry$(path.join(config.dir))(
        function(it){
          return it.outputFile;
        }(
        config)))(
      'utf8');
    } else {
      return process.stdout.write(payload);
    }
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
}).call(this);
