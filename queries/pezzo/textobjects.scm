(statement value: (_) @function.inner) @function.outer

(exec_rule
  body: (exec_body
          brace_open: (_) @class.inner
          brace_close: (_) @class.inner)) @class.outer
