//@ se_and_short - clk=2
module se_and_short(input clk, input [3:0] a, input c, output logic [7:0] n, output logic q);
  logic [7:0] k;
  function automatic logic f(input logic x); k = k + 1; return x; endfunction
  always_ff @(posedge clk) begin q <= c && f(a[0]) && f(a[1]); n <= k; end
endmodule
//@ se_or_short - clk=2
module se_or_short(input clk, input [3:0] a, input c, output logic [7:0] n, output logic q);
  logic [7:0] k;
  function automatic logic f(input logic x); k = k + 1; return x; endfunction
  always_ff @(posedge clk) begin q = c || f(a[0]) || f(a[1]); n = k; end
endmodule
//@ se_mux - clk=2
module se_mux(input clk, input [3:0] a, input c, output logic [7:0] n, q);
  logic [7:0] k;
  function automatic [7:0] f(input [7:0] x); k = k + x; return k; endfunction
  always_ff @(posedge clk) begin q <= c ? f(1) : f(3); n <= k; end
endmodule
//@ se_implies - clk=2
module se_implies(input clk, input a, c, output logic [7:0] n, output logic q, r);
  logic [7:0] k;
  function automatic logic f(input logic x); k = k + 1; return x; endfunction
  always_ff @(posedge clk) begin q <= c -> f(a); r <= c <-> f(a); n <= k; end
endmodule
//@ se_order_args - clk=2
module se_order_args(input clk, input [7:0] a, output logic [7:0] q, r);
  logic [7:0] k;
  function automatic [7:0] f(input [7:0] x); k = k ^ x; return k; endfunction
  always_ff @(posedge clk) begin q <= f(a) - f(a + 1); r <= k - f(3); end
endmodule
//@ se_var_then_call - clk=2
module se_var_then_call(input clk, input [7:0] a, output logic [15:0] q);
  logic [7:0] k;
  function automatic [7:0] f(input [7:0] x); k = k + x; return x; endfunction
  always_ff @(posedge clk) q <= {k, f(a)} + {8'b0, k};
endmodule
//@ se_postinc - clk=2
module se_postinc(input clk, input [1:0] a, input [7:0] d, output logic [7:0] q, output logic [3:0] n);
  logic [7:0] m [0:15]; logic [3:0] p;
  always_ff @(posedge clk) begin m[p++] = d; q = m[p - a]; n = p; end
endmodule
//@ se_postinc_twice - clk=2
module se_postinc_twice(input clk, input [7:0] d, output logic [7:0] q, r);
  int i;
  always_ff @(posedge clk) begin i = d; q <= i++ + i++; r <= i; end
endmodule
//@ se_preinc_index - clk=2
module se_preinc_index(input clk, input [7:0] d, output logic [15:0] q);
  logic [3:0] p;
  always_ff @(posedge clk) begin p = d[3:0]; q[++p] = d[7]; q[p++] = d[6]; q[p--] ^= 1; end
endmodule
//@ se_assign_expr - clk=2
module se_assign_expr(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
  always_ff @(posedge clk) begin automatic logic [7:0] t, u; q = (t = a + b) ^ (u = t - a); r = t; s = u; if ((t = b) == 3) s = t; end
endmodule
//@ se_op_assign - clk=2
module se_op_assign(input clk, input signed [7:0] a, input [2:0] s, output logic signed [7:0] q, output logic [15:0] r);
  always_ff @(posedge clk) begin q = a; q >>>= s; q -= 3; q *= a; q |= 1; q ^= {4{s[1:0]}}; r[7:0] <<= 1; r[7:0] += a; r[11:4] &= 8'h5a; end
endmodule
//@ se_op_assign_index - clk=2
module se_op_assign_index(input clk, input [7:0] d, output logic [7:0] q, r);
  logic [7:0] m [0:3]; logic [1:0] p;
  function automatic [1:0] nxt(); p = p + 1; return p; endfunction
  always_ff @(posedge clk) begin m[nxt()] += d; q <= m[p]; r <= {6'b0, p}; end
endmodule
//@ se_case_calls - clk=2
module se_case_calls(input clk, input [2:0] a, output logic [7:0] n, q);
  logic [7:0] k;
  function automatic [2:0] f(input [2:0] x); k = k + 1; return x; endfunction
  always_ff @(posedge clk) begin case (a) f(1): q <= 1; f(2), f(3): q <= 2; f(a): q <= 3; default: q <= 4; endcase n <= k; end
endmodule
//@ se_case_sel - clk=2
module se_case_sel(input clk, input [2:0] a, output logic [7:0] n, q);
  logic [7:0] k;
  function automatic [2:0] f(input [2:0] x); k = k + 1; return x ^ k[2:0]; endfunction
  always_ff @(posedge clk) begin case (f(a)) 0: q <= 1; 1, 2: q <= 2; 3'd5: q <= k; default: q <= 4; endcase n <= k; end
endmodule
//@ se_loop_bound - clk=2
module se_loop_bound(input clk, input [2:0] a, output logic [7:0] n);
  always_comb begin automatic int e = a; n = 0; for (int i = 0; i < 8; i++) begin if (i >= e) break; if (i == 2) continue; e = e - (i & 1); n = n + 8'(i) + 1; end end
endmodule
//@ se_static_fn - clk=2
module se_static_fn(input clk, input [7:0] a, output logic [7:0] q, r);
  function static [7:0] acc(input [7:0] x); logic [7:0] s; s = s + x; return s; endfunction
  always_ff @(posedge clk) begin q <= acc(a); r <= acc(1); end
endmodule
//@ se_static_init - clk=2
module se_static_init(input clk, input [7:0] a, output logic [7:0] q);
  function automatic [7:0] acc(input [7:0] x); static logic [7:0] s = 7; s = s + x; return s; endfunction
  always_ff @(posedge clk) q <= acc(a) ^ acc(a);
endmodule
//@ se_out_args - clk=2
module se_out_args(input clk, input [7:0] a, b, output logic [15:0] q, output logic [3:0] r);
  task automatic t(input [3:0] x, output [3:0] y, inout [7:0] z); y = x + z[3:0]; z = {z[3:0], y}; endtask
  always_ff @(posedge clk) begin t(a[3:0], q[15:12], q[7:0]); t(b[7:4], q[11:8], q[8:1]); t(q[3:0], r, q[15:8]); end
endmodule
//@ se_out_same - clk=2
module se_out_same(input clk, input [7:0] a, output logic [7:0] q, r);
  task automatic t(input [7:0] x, output [7:0] y, z); y = x + 1; z = y + 1; endtask
  always_ff @(posedge clk) begin t(a, q, q); r = q; t(r, r, q); end
endmodule
//@ se_out_index - clk=2
module se_out_index(input clk, input [1:0] a, input [7:0] d, output logic [7:0] q);
  logic [7:0] m [0:3]; logic [1:0] p;
  task automatic t(output [1:0] i, output [7:0] y); i = i + 1; y = d; endtask
  always_ff @(posedge clk) begin p = a; t(p, m[p]); q <= m[a + 2'd1] ^ m[a]; end
endmodule
//@ se_width_args - clk=2
module se_width_args(input clk, input signed [3:0] a, input [15:0] w, output logic [15:0] q, output logic signed [7:0] r);
  task automatic t(input signed [7:0] x, output [3:0] y, output signed [15:0] z); y = x; z = x >>> 1; endtask
  always_ff @(posedge clk) begin t(a, q[3:0], q); t(w, r, r); end
endmodule
//@ se_ref - clk=2
module se_ref(input clk, input [7:0] a, output logic [7:0] q, r);
  function automatic void f(ref logic [7:0] x, input [7:0] y); x = x + y; endfunction
  logic [7:0] m [0:1];
  always_ff @(posedge clk) begin f(m[0], a); f(m[1], m[0]); f(m[0], m[1]); q <= m[0]; r <= m[1]; end
endmodule
//@ se_fn_reads_later - clk=2
module se_fn_reads_later(input clk, input [7:0] a, b, output logic [7:0] q, r);
  function automatic [7:0] f(); return a ^ r; endfunction
  always_comb q = f();
  always_comb r = b + 1;
endmodule
//@ se_task_comb - clk=2
module se_task_comb(input clk, input [7:0] a, b, output logic [7:0] q, r);
  logic [7:0] t;
  task u; t = a & b; r = t | q; endtask
  always_comb begin q = b - a; u; q = q ^ t; end
endmodule
//@ se_disable - clk=2
module se_disable(input clk, input [7:0] a, output logic [7:0] q);
  always_ff @(posedge clk) begin : outer automatic logic [7:0] n = 0;
    for (int i = 0; i < 4; i++) begin : inner if (a[i]) disable inner; n = n + 1; if (a[i + 4]) disable outer; n = n + 16; end q <= n; end
endmodule
//@ se_return_mid - clk=2
module se_return_mid(input clk, input [7:0] a, output logic [7:0] q, r);
  function automatic [7:0] f(input [7:0] x); f = 1; for (int i = 0; i < 8; i++) begin if (x[i]) return f + 8'(i); f = f << 1; end f = 8'haa; endfunction
  assign q = f(a), r = f(a & 8'hf0);
endmodule
//@ se_task_return - clk=2
module se_task_return(input clk, input [7:0] a, output logic [7:0] q, r);
  task automatic t; q <= a; if (a[0]) return; r <= q; if (a[1]) return; q <= r; endtask
  always_ff @(posedge clk) begin t; if (a[2]) r <= 5; end
endmodule
//@ se_recursive_const - clk=2
module se_recursive_const(input clk, input [7:0] a, output [31:0] q);
  function automatic integer fact(input integer n); return n <= 1 ? 1 : n * fact(n - 1); endfunction
  localparam F = fact(6); assign q = F + a;
endmodule
//@ se_foreach_rev - clk=2
module se_foreach_rev(input clk, input [7:0] a, output logic [7:0] q, output logic [2:0] z);
  logic [7:0] m [3:0];
  always_ff @(posedge clk) begin foreach (m[i]) m[i] = i == 0 ? a : m[i - 1]; q <= m[3]; z <= 0; foreach (a[i]) if (a[i]) z <= 3'(i); end
endmodule
//@ se_do_while - clk=2
module se_do_while(input clk, input [3:0] a, output logic [7:0] q);
  always_comb begin automatic int i = 0; q = 0; do begin q = q + a; i++; end while (i < 3); end
endmodule
