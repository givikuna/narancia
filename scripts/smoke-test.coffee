#!/usr/bin/env coffee

assert = require 'assert'
fs = require 'fs'
os = require 'os'
path = require 'path'
{ execFileSync } = require 'child_process'

resolveRunner = ->
  if process.env.NARANCIA_BIN
    cmd: process.env.NARANCIA_BIN
    baseArgs: []
  else
    distEntry = path.resolve 'dist/main.js'
    unless fs.existsSync distEntry
      console.error 'smoke-test: dist/main.js not found; run narancia-build first or set NARANCIA_BIN.'
      process.exit 1
    cmd: process.execPath
    baseArgs: [distEntry]

runner = resolveRunner()

runNarancia = (args, cwd) ->
  execFileSync runner.cmd, runner.baseArgs.concat(args),
    cwd: cwd
    encoding: 'utf8'

runGit = (args, cwd) ->
  execFileSync 'git', args,
    cwd: cwd
    encoding: 'utf8'
    stdio: ['ignore', 'pipe', 'pipe']

hasEntry = (output, name) ->
  escaped = name.replace /[.*+?^${}()|[\]\\]/g, '\\$&'
  new RegExp("[├└]── #{escaped}$", 'm').test output

tmpDir = fs.mkdtempSync path.join(os.tmpdir(), 'narancia-smoke-')

try
  treeData =
    '.acrithis':
      'acrithis.db': null
      store:
        '<aa>':
          '<hash>':
            'source.lean': null
            'doc.md': null
            'meta.json': null
        '...': null
      cache:
        olean:
          '<hash>.olean': null

  treeJsonPath = path.join tmpDir, 'tree.json'
  fs.writeFileSync treeJsonPath, JSON.stringify(treeData, null, 2), 'utf8'

  jsonOut = runNarancia ['--from-json', treeJsonPath], tmpDir
  assert.ok jsonOut.includes('├── acrithis.db'), 'Expected "├── acrithis.db" in JSON tree output'
  assert.ok jsonOut.includes('└── <hash>.olean'), 'Expected "└── <hash>.olean" in JSON tree output'
  console.log 'PASS: JSON tree rendering'

  repoDir = path.join tmpDir, 'repo'
  fs.mkdirSync path.join(repoDir, 'sub'), recursive: true
  fs.writeFileSync path.join(repoDir, 'tracked.txt'), '', 'utf8'
  fs.writeFileSync path.join(repoDir, 'untracked.txt'), '', 'utf8'
  fs.writeFileSync path.join(repoDir, 'sub', 'nested.txt'), '', 'utf8'

  runGit ['init', '-q'], repoDir
  runGit ['config', 'user.email', 'test@example.com'], repoDir
  runGit ['config', 'user.name', 'Test'], repoDir
  runGit ['add', 'tracked.txt', 'sub/nested.txt'], repoDir
  runGit ['commit', '-qm', 'init'], repoDir

  gitOut = runNarancia ['--git'], repoDir
  assert.ok hasEntry(gitOut, 'tracked.txt'), 'Expected "tracked.txt" in --git output'
  assert.ok not hasEntry(gitOut, 'untracked.txt'), 'Did not expect "untracked.txt" in --git output'
  assert.ok not /[├└]── \.git\/?$/m.test(gitOut), 'Did not expect ".git" in --git output'
  console.log 'PASS: --git filtering'

  runNarancia ['--git', '--file'], repoDir
  outFilePath = path.join repoDir, 'narancia.txt'
  assert.ok fs.existsSync(outFilePath), 'Expected narancia.txt to be created'
  outFileContent = fs.readFileSync outFilePath, 'utf8'
  assert.ok hasEntry(outFileContent, 'tracked.txt'), 'Expected "tracked.txt" in narancia.txt'
  console.log 'PASS: --git --file output'

  configPath = path.join repoDir, '.narancia.json'
  fs.writeFileSync configPath, '{"ignoreFiles":["tracked.txt"]}\n', 'utf8'

  cfgOut = runNarancia [], repoDir
  assert.ok not hasEntry(cfgOut, 'tracked.txt'), 'Expected .narancia.json to ignore tracked.txt'

  overrideOut = runNarancia ['--override'], repoDir
  assert.ok hasEntry(overrideOut, 'tracked.txt'), 'Expected --override to ignore .narancia.json'
  console.log 'PASS: .narancia.json and --override'

  console.log 'All smoke tests passed.'
finally
  fs.rmSync tmpDir, recursive: true, force: true
