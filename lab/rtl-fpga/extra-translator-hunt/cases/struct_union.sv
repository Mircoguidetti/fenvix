//@ st_nested - clk=2
package pk; typedef struct packed { logic [2:0] a; struct packed { logic v; logic [4:0] d; } in; } t_t; typedef union packed { t_t s; logic [8:0] raw; logic [2:0][2:0] tri3; } u_t; endpackage
module st_nested(input clk, input [8:0] r, input [1:0] k, output pk::u_t q, output [2:0] o);
  pk::u_t u;
  always_ff @(posedge clk) begin u.raw <= r; u.s.in.d[k] <= r[0]; q <= u; q.tri3[k == 3 ? 0 : k] <= u.s.a; end
  assign o = u.tri3[1] ^ u.s.in.d[2:0];
endmodule
//@ st_array - clk=2
module st_array(input clk, input [1:0] w, r, input v, input [11:0] d, output logic [12:0] o, output any);
  typedef struct packed { logic valid; logic [7:0] data; logic [3:0] tag; } e_t;
  e_t q [0:3];
  always_ff @(posedge clk) begin q[w].valid <= v; if (v) {q[w].data, q[w].tag} <= d; if (r != w) q[r].valid <= 1'b0; end
  assign o = q[r]; assign any = q[0].valid | q[1].valid | q[2].valid | q[3].valid;
endmodule
//@ st_packed_array - clk=2
module st_packed_array(input clk, input [1:0] w, r, input [7:0] d, output logic [7:0] o, output logic [35:0] all);
  typedef struct packed { logic f; logic [1:0][3:0] n; } e_t;
  e_t [0:3] q;
  always_ff @(posedge clk) begin q[w].n[d[0]] <= d[7:4]; q[r].f <= ^d; end
  assign o = {q[r].n[0], q[w].n[1]}; assign all = q;
endmodule
//@ st_pattern - clk=2
module st_pattern(input clk, input [3:0] a, input c, output logic [10:0] o, p, output logic [10:0] r);
  typedef struct packed { logic [3:0] fx; logic signed [3:0] fy; logic [2:0] fz; } t;
  t s; localparam t K = '{fx: 4'd9, default: '1};
  always_comb begin if (c) s = '{fx: a, fy: -a, fz: 3'(a)}; else s = '{default: '0}; o = s; p = K; p[1:0] = a[1:0]; end
  always_ff @(posedge clk) r <= '{fy: s.fy >>> 1, fx: s.fx, fz: s.fy < 0 ? 3'd1 : 3'd2};
endmodule
//@ st_unpacked - clk=2
module st_unpacked(input clk, input [7:0] d, input c, output [7:0] o);
  typedef struct { logic [7:0] a; logic [3:0] b; } t; t s, n;
  always_comb begin n = s; if (c) n.a = d; n.b = s.a[3:0]; end
  always_ff @(posedge clk) s <= n;
  assign o = s.a ^ {4'b0, s.b};
endmodule
//@ st_signed_member - clk=2
module st_signed_member(input clk, input [15:0] d, output logic [15:0] o, output lt, output logic signed [15:0] m);
  typedef struct packed signed { logic signed [7:0] a; logic [7:0] b; } t; t s;
  always_ff @(posedge clk) s <= d;
  assign o = s >>> 3; assign lt = s < 0; assign m = s.a * $signed(s.b);
endmodule
//@ st_func - clk=2
package pf; typedef struct packed { logic [7:0] lo, hi; } r_t; function automatic r_t swp(r_t x, input logic c); r_t y; y = x; if (c) begin y.lo = x.hi; y.hi = x.lo; end return y; endfunction endpackage
module st_func(input clk, input [15:0] d, input c, output logic [15:0] o, output [7:0] h);
  import pf::*; r_t s; always_ff @(posedge clk) s <= swp(d, c); assign o = swp(s, ~c); assign h = swp(s, c).hi;
endmodule
//@ un_tagged_views - clk=2
module un_tagged_views(input clk, input [31:0] d, input [1:0] k, input m, output logic [31:0] o, output [7:0] b);
  typedef union packed { logic [31:0] w; logic [1:0][15:0] h; logic [3:0][7:0] b; } u; u r;
  always_ff @(posedge clk) if (m) r.b[k] <= d[7:0]; else begin r.w <= d; r.h[k[0]] <= r.h[~k[0]]; end
  assign o = r; assign b = r.b[k];
endmodule
//@ st_enum - clk=2
module st_enum(input clk, rst, input go, output logic [2:0] o, output logic [2:0] n, p, output isl);
  typedef enum logic [2:0] {A = 3'd1, B = 3'd4, C = 3'd2, D = 3'd7} e; e s;
  always_ff @(posedge clk) if (rst) s <= A; else if (go) s <= s.next(); else if (s == D) s <= s.prev(2);
  assign o = s; assign n = s.next(3); assign p = s.last(); assign isl = s == s.first();
endmodule
//@ st_enum_bad - clk=2
module st_enum_bad(input clk, input [2:0] d, output logic [2:0] n, p);
  typedef enum logic [2:0] {A = 3'd1, B = 3'd4, C = 3'd2} e;
  assign n = e'(d).next(); assign p = e'(d).prev();
endmodule
//@ st_enum_wide - clk=2
module st_enum_wide(input clk, input go, input [1:0] d, output logic [31:0] o);
  typedef enum logic [31:0] {A = 32'h10, B = 32'hdead_beef, C = 32'h7} e; e s = A;
  always_ff @(posedge clk) if (go) s <= s.next(); else case (d) 0: s <= A; 1: s <= B; default: s <= C; endcase
  assign o = s;
endmodule
