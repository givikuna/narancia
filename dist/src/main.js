(function(){
  var cli, jsonMod, gen, out, ref$, VERSION, HELP_TXT, run, out$ = typeof exports != 'undefined' && exports || this;
  cli = require('./cli/main');
  jsonMod = require('./json/main');
  gen = require('./gen/main');
  out = require('./out/main');
  ref$ = require('./cli/options'), VERSION = ref$.VERSION, HELP_TXT = ref$.HELP_TXT;
  out$.run = run = function(argv){
    var cliOpts, config, jsonData, output, err;
    try {
      cliOpts = cli.parse(argv);
      if (cliOpts.help) {
        process.stdout.write(HELP_TXT);
        return;
      }
      if (cliOpts.version) {
        process.stdout.write("narancia " + VERSION + "\n");
        return;
      }
      config = jsonMod.resolveConfig(cliOpts);
      jsonData = curry$(function(x$, y$){
        return x$ !== y$;
      })(null, function(it){
        return it.fromJson;
      }(config)) ? jsonMod.readJsonTree(
      function(it){
        return it.fromJson;
      }(
      config)) : null;
      output = gen.generate(config, jsonData);
      return out.emit(output, config);
    } catch (e$) {
      err = e$.err;
      process.stderr.write("narancia " + err.message + "\n");
      return process.exitCode = 1;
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
}).call(this);
