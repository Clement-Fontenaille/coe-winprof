-- Minimal busted shim to run one spec file inside the headless harness
local t_insert = table.insert
local specPath = os.getenv("SPEC_PATH")
local suites = { }
local current
function describe(name, fn)
	current = { name = name, tests = { } }
	t_insert(suites, current)
	fn()
end
function before_each(fn) current.before = fn end
function it(name, fn) t_insert(current.tests, { name = name, fn = fn }) end
assert = setmetatable({
	is_true = function(v) if v ~= true then error("expected true, got " .. tostring(v), 2) end end,
	is_nil = function(v) if v ~= nil then error("expected nil, got " .. tostring(v), 2) end end,
	is_falsy = function(v) if v then error("expected falsy, got " .. tostring(v), 2) end end,
	are = { equals = function(a, b) if a ~= b then error("expected " .. tostring(a) .. ", got " .. tostring(b), 2) end end },
}, { __call = function(_, v, m) if not v then error(m or "assertion failed", 2) end return v end })
dofile(specPath)
local pass, fail = 0, 0
for _, suite in ipairs(suites) do
	for _, test in ipairs(suite.tests) do
		if suite.before then suite.before() end
		local ok, err = pcall(test.fn)
		if ok then pass = pass + 1 else fail = fail + 1 end
		print(string.format("@@ %s  %s / %s%s", ok and "OK  " or "FAIL", suite.name:sub(1, 30), test.name, ok and "" or ("  -> " .. tostring(err))))
	end
end
print(string.format("@@ %d ok, %d échec(s)", pass, fail))
