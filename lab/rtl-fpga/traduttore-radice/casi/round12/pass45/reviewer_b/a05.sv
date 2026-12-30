// matrix-vector, packages, tree adder recursive
package pk; localparam int N = 8; typedef logic signed [7:0] i8; typedef logic signed [31:0] i32; typedef struct packed {logic v; logic [2:0] op; i8 [N-1:0] a;} req_t;
 function automatic i32 rnd(i32 x, logic [4:0] s); i32 h; h = s == 0 ? 0 : i32'(1) << (s - 1); return (x + h) >>> s; endfunction
 function automatic i8 sat(i32 x); if (x > 127) return 8'sd127; else if (x < -128) return -8'sd128; return x[7:0]; endfunction endpackage
module tree #(parameter int N = 8, W = 32)(input logic signed [N-1:0][W-1:0] d, output logic signed [W-1:0] s);
 if (N == 1) assign s = d[0]; else begin logic signed [W-1:0] l, r; tree #(N/2, W) a(d[N/2-1:0], l); tree #(N - N/2, W) b(d[N-1:N/2], r); assign s = l + r; end endmodule
module a05 import pk::*; (input clk, rst_n, input req_t q, input logic lw, input [2:0] ad, input i8 w, input [4:0] sh, output i8 y, output logic v);
 i8 wt [N]; i32 [N-1:0] p; i32 s, sq; logic v1; logic [2:0] op;
 always_ff @(posedge clk) if (lw) wt[ad] <= w;
 always_comb foreach (wt[i]) unique case (q.op) 0: p[i] = i8'(q.a[i]) * wt[i]; 1: p[i] = i32'(i8'(q.a[i])) + wt[i]; 2: p[i] = i8'(q.a[i]) > wt[i] ? i8'(q.a[i]) : wt[i]; default: p[i] = 0; endcase
 tree #(N, 32) t(p, s);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin v1 <= 0; v <= 0; end else begin v1 <= q.v; v <= v1; end
 always_ff @(posedge clk) begin sq <= s; op <= q.op; y <= sat(rnd(sq, op[0] ? 5'd0 : sh)); end
endmodule
