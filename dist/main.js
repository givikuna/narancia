(function(){
  var app;
  app = require('./src/main');
  app.run(process.argv.slice(2));
}).call(this);
