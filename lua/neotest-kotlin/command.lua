local M = {}

local lib = require("neotest.lib")

---Constructs the gradle command to execute
---@param tests string the name of the test block
---@param specs string the package name of the file you are interpreting
---@param outfile string where the test output will be written to.
---@return string command the gradle command to execute
function M.build(tests, specs, outfile)
  local INIT_SCRIPT_NAME = "test-logging.init.gradle.kts"

  local init_script_path =
    vim.api.nvim_get_runtime_file(INIT_SCRIPT_NAME, false)[1]
  if init_script_path == nil then
    error(
      string.format("failed to find '%s' in runtime path", INIT_SCRIPT_NAME)
    )
  end

  return string.format(
    "kotest_filter_specs='%s' kotest_filter_tests='%s' ./gradlew -I %s test --console=plain | tee -a %s",
    specs,
    tests,
    init_script_path,
    outfile
  )
end

---Constructs the maven command to execute
---@param tests string the name of the test block
---@param specs string the package name of the file you are interpreting
---@param outfile string where the test output will be written to (placeholder file, results from xml).
---@param root string? the root directory of the project
---@return string command the maven command to execute
function M.build_maven(tests, specs, outfile, root)
  local mvn_cmd = "mvn"

  -- Try to locate a maven wrapper in the root tree if possible
  if root and lib.files.exists(root .. "/mvnw") then
    mvn_cmd = root .. "/mvnw"
  elseif lib.files.exists("./mvnw") then
    mvn_cmd = "./mvnw"
  end

  return string.format(
    "kotest_filter_specs='%s' kotest_filter_tests='%s' %s test | tee -a %s",
    specs,
    tests,
    mvn_cmd,
    outfile
  )
end

return M
