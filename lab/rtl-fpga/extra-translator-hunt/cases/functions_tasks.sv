//@ f_static_keep - clk=2
module f_static_keep(input clk, input [3:0] d, input c, output logic [3:0] o);
  function [3:0] acc(input [3:0] x); reg [3:0] t; begin if (x[0]) t = x; acc = t; end endfunction
  always_ff @(posedge clk) o <= acc(d);
endmodule
//@ f_static_init - clk=2
module f_static_init(input clk, input d, output logic [7:0] o);
  function automatic [7:0] cnt(input x); static int n = 5; if (x) n = n + 1; return 8'(n); endfunction
  always_ff @(posedge clk) o <= cnt(d);
endmodule
//@ f_recursive - clk=2
module f_recursive(input clk, input [15:0] d, output [4:0] o, output [15:0] f);
  function automatic [4:0] pc(input [15:0] x, input int n); if (n == 1) return {4'b0, x[0]}; return pc(x, n / 2) + pc(x >> (n / 2), n / 2); endfunction
  function automatic [15:0] fact(input int n); return n <= 1 ? 16'd1 : 16'(n) * fact(n - 1); endfunction
  assign o = pc(d, 16); assign f = fact(5) ^ d;
endmodule
//@ f_noinline - clk=2
module f_noinline(input clk, input [7:0] a, b, output logic [7:0] o, output [8:0] s);
  function automatic [8:0] add(input [7:0] x, y); /*verilator no_inline_task*/ add = x + y; if (x == y) add = 9'h1ff; endfunction
  always_ff @(posedge clk) o <= 8'(add(a, b)) ^ 8'(add(b, 8'd3)); assign s = add(add(a, b)[7:0], a);
endmodule
//@ f_noinline_side - clk=2
module f_noinline_side(input clk, input [7:0] a, output logic [7:0] o, output logic [7:0] g);
  task automatic upd(input [7:0] x, inout [7:0] s, output [7:0] y); /*verilator no_inline_task*/ s = s + x; y = s ^ x; endtask
  always_ff @(posedge clk) begin automatic logic [7:0] u, v; upd(a, g, o); if (o[0]) begin upd(o, g, u); upd(8'd1, g, v); o = u + v; end end
endmodule
//@ f_noinline_static - clk=2
module f_noinline_static(input clk, input [7:0] a, output logic [7:0] o);
  function automatic [7:0] upd(input [7:0] x); /*verilator no_inline_task*/ reg [7:0] t; begin t = 3; if (x[0]) t = x; for (int i = 0; i < 3; i++) if (x[i]) t = t - {5'b0, x[2:0]}; upd = t + 1; end endfunction
  always_ff @(posedge clk) o <= upd(a) ^ upd(o);
endmodule
//@ f_output_alias - clk=2
module f_output_alias(input clk, input [7:0] a, output logic [7:0] x, y);
  task automatic t(input [7:0] i, output [7:0] o1, inout [7:0] o2); o1 = i + 1; o2 = o2 ^ o1; o1 = o2; endtask
  always_ff @(posedge clk) begin t(a, x, y); t(x, x, x); t(y, y, x); end
endmodule
//@ f_task_nba - clk=2
module f_task_nba(input clk, input [7:0] a, input c, output logic [7:0] q, r);
  task w(input [7:0] v); q <= v; if (c) r <= q; endtask
  always_ff @(posedge clk) begin w(a); if (a[0]) w(~a); end
endmodule
//@ f_out_partsel - clk=2
module f_out_partsel(input clk, input [2:0] i, input [7:0] a, output logic [15:0] q, output logic [7:0] m0);
  logic [7:0] m [0:3];
  task automatic g(input [3:0] v, output [3:0] o, output logic p); o = v + 1; p = ^v; endtask
  always_ff @(posedge clk) begin g(a[3:0], q[i +: 4], q[15]); g(a[7:4], m[i[1:0]][5:2], q[14]); end
  assign m0 = m[0];
endmodule
//@ f_side_shortcircuit - clk=2
module f_side_shortcircuit(input clk, input a, b, input [3:0] d, output logic [3:0] n, output logic o);
  function automatic logic bump(input logic v); n = n + 4'd1; return v; endfunction
  always_ff @(posedge clk) begin if (a && bump(b)) o = 1; else o = 0; if (b || bump(a)) n = n ^ d; o = a ? bump(b) : 1'b0; end
endmodule
//@ f_side_cond - clk=2
module f_side_cond(input clk, input a, b, input [3:0] d, output logic [3:0] n, output logic [3:0] o);
  function automatic logic [3:0] bump(input logic [3:0] v); n = n + v; return n; endfunction
  always_ff @(posedge clk) o <= a ? bump(d) : b ? bump(4'd1) + bump(4'd2) : 4'd0;
endmodule
//@ f_void_loop - clk=2
module f_void_loop(input clk, input [7:0] d, output logic [2:0] p, output logic f);
  always_comb begin p = 0; f = 0; for (int i = 0; i < 8; i++) begin if (!d[i]) continue; p = 3'(i); f = 1; break; end end
endmodule
//@ f_return_loop - clk=2
module f_return_loop(input clk, input [7:0] d, input [2:0] s, output [3:0] o);
  function automatic [3:0] first(input [7:0] x, input [2:0] st); for (int i = 0; i < 8; i++) if (i >= int'(st) && x[i]) return 4'(i); return 4'd15; endfunction
  assign o = first(d, s);
endmodule
//@ f_disable - clk=2
module f_disable(input clk, input [7:0] d, output logic [3:0] n);
  always_ff @(posedge clk) begin : blk n = 0; for (int i = 0; i < 8; i++) begin : it if (d[i]) disable it; n = n + 1; if (n == 5) disable blk; end n = n | 4'd8; end
endmodule
//@ f_arr_arg - clk=2
module f_arr_arg(input clk, input [1:0] i, input [7:0] d, output logic [7:0] o);
  logic [7:0] m [0:3]; typedef logic [7:0] a4 [0:3];
  function automatic [7:0] sm(input a4 x); sm = 0; for (int k = 0; k < 4; k++) sm += x[k]; endfunction
  always_ff @(posedge clk) begin m[i] <= d; o <= sm(m); end
endmodule
//@ f_arr_ret - clk=2
module f_arr_ret(input clk, input [7:0] d, input [1:0] i, output logic [7:0] o);
  typedef logic [7:0] a4 [0:3]; function automatic a4 mk(input [7:0] x); for (int k = 0; k < 4; k++) mk[k] = x << k; endfunction
  a4 r; always_ff @(posedge clk) r <= mk(d); assign o = r[i];
endmodule
//@ f_default_args - clk=2
module f_default_args(input clk, input [7:0] a, output [7:0] o, p);
  function automatic [7:0] f(input [7:0] x, input [7:0] y = 8'd3, input logic s = 1); return s ? x + y : x - y; endfunction
  assign o = f(a) ^ f(a, , 0); assign p = f(.y(a), .x(8'd9));
endmodule
//@ f_signed_ret - clk=2
module f_signed_ret(input clk, input [7:0] a, output [15:0] o, output lt);
  function automatic signed [7:0] s(input [7:0] x); return x; endfunction
  assign o = s(a) + 16'sd0; assign lt = s(a) < 0;
endmodule
//@ f_class_static - clk=2
module f_class_static(input clk, input [7:0] a, output [7:0] o);
  class C #(int W = 4); static function automatic [7:0] rot(input [7:0] x); return (x << W) | (x >> (8 - W)); endfunction endclass
  assign o = C#(3)::rot(a) ^ C#()::rot(a);
endmodule
//@ f_ref - clk=2
module f_ref(input clk, input [7:0] a, output logic [7:0] q);
  task automatic inc(ref logic [7:0] x, input [7:0] y); x = x + y; x = x ^ (y << 1); endtask
  always @(posedge clk) begin inc(q, a); inc(q, q); end
endmodule
//@ f_while - clk=2
module f_while(input clk, input [7:0] a, output logic [3:0] n, output logic [3:0] m);
  always_comb begin automatic logic [7:0] t = a; n = 0; while (t != 0) begin t = t & (t - 1); n++; end m = 0; t = a; do begin m++; t >>= 1; end while (t != 0); end
endmodule
//@ f_repeat - clk=2
module f_repeat(input clk, input [2:0] k, input [7:0] a, output logic [7:0] o);
  always_comb begin o = a; repeat (k) o = {o[6:0], o[7] ^ o[3]}; end
endmodule
//@ f_forever_break - clk=2
module f_forever_break(input clk, input [3:0] k, output logic [7:0] o);
  always_comb begin automatic int i = 0; o = 0; forever begin o += 8'(i); i++; if (i > int'(k)) break; end end
endmodule
