//C h04 clk=2
// mix of parameters, generate case, functions with static tables, hierarchical references, defparam-free overrides, type params, wide logic 1024 bits with shifts
module fifo #(parameter type T = logic [7:0], parameter int D = 5, parameter bit FT = 1)(input clk, rst_n, input push, pop, input T i, output T o, output logic e, f, output logic [$clog2(D+1)-1:0] n);
  T m [D]; logic [$clog2(D)-1:0] w, r; assign e = n == 0, f = n == D;
  function automatic logic [$clog2(D)-1:0] nx(input logic [$clog2(D)-1:0] x); return x == D-1 ? '0 : x + 1'b1; endfunction
  if (FT) assign o = m[r]; else always_ff @(posedge clk) if (pop & ~e) o <= m[r];
  always_ff @(posedge clk) if (push & ~f) m[w] <= i;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin w <= 0; r <= 0; n <= 0; end else begin if (push & ~f) w <= nx(w); if (pop & ~e) r <= nx(r); n <= n + $bits(n)'(push & ~f) - $bits(n)'(pop & ~e); end
endmodule
module h04(input clk, rst_n, input p, q, input [255:0] d, input [7:0] sh, output logic [255:0] o, r, x, output logic e, f, output logic [2:0] n, output logic [7:0] k, output logic e2, f2, output logic [1:0] n2);
  typedef struct packed { logic [3:0][63:0] a; } w_t; w_t y; logic [255:0] st; fifo #(w_t, 5, 1) a(clk, rst_n, p, q, d, y, e, f, n); fifo #(.T(logic signed [7:0]), .D(3), .FT(0)) b(.clk, .rst_n, .push(p), .pop(q), .i(d[7:0]), .o(k), .e(e2), .f(f2), .n(n2));
  assign o = y; always_ff @(posedge clk) begin st <= (st << sh) | (y >> (256 - sh)); r <= $signed(st) >>> sh; x <= {st, st} >> sh; if (a.w == 3) x[a.r*8 +: 16] <= d[31:16]; end
endmodule
