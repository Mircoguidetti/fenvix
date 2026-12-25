package pa; localparam int W = 7; typedef enum logic [1:0] {IDLE = 2, GO = 3} st_t; function automatic logic [7:0] ff(input logic [7:0] x); return x + W; endfunction logic [7:0] unused; endpackage
package pc; localparam int W = 100; localparam int Z = 50; endpackage
module up1(input [7:0] a, output [7:0] y); assign y = a + t_l1.K; endmodule
module up2(input [7:0] a, output [7:0] y); assign y = t_l1.topv ^ a; endmodule
module t_l1(input clk, input [7:0] a, b, input [1:0] m, output logic [23:0] bad); import pa::*; import pc::Z; localparam K = 21; wire [7:0] topv = b + 1; wire [7:0] u1y, u2y; up1 u1(a, u1y); up2 u2(a, u2y);
 logic [7:0] x; assign x = a; function automatic logic [7:0] sh(input logic [7:0] x); logic [7:0] a; a = x + 1; return a ^ b; endfunction
 if (1) begin : g localparam int W = 3; wire [7:0] r = a + W; wire [7:0] q = ff(a); end localparam IDLE = 1; wire [1:0] idl = IDLE; wire [1:0] idl2 = pa::IDLE;
 for (genvar i = 0; i < 3; i++) begin : h localparam int M = i * i + 1; function automatic logic [7:0] fm(input logic [7:0] v); return v * M; endfunction wire [7:0] o = fm(a); if (i == 1) begin : in wire [7:0] o = h[0].o + h[2].o + i; end end
 always_comb begin bad = 0; bad[0] = sh(b) != (8'(b + 1) ^ b); bad[1] = g.r != 8'(a + 3) || g.q != 8'(a + 7); bad[2] = idl != 1 || idl2 != 2; bad[3] = h[0].o != a || h[1].o != 8'(2 * a) || h[2].o != 8'(5 * a); bad[4] = h[1].in.o != 8'(6 * a + 1); bad[5] = u1y != 8'(a + 21); bad[6] = u2y != (8'(b + 1) ^ a); bad[7] = Z != 50 || W != 7;
  begin int acc; acc = 0; for (int i = 0; i < 4; i++) begin automatic logic [7:0] t = 0; if (a[i]) t = b; acc += t; end bad[8] = acc != b * $countones(a[3:0]); end
  begin : outer logic [7:0] x; x = b; begin : inner logic [7:0] x; x = a; bad[9] = outer.x != b || x != a; end end
 end
endmodule
module t_l2(input clk, input rst, input en, input [7:0] a, output logic [7:0] y, z, w, output bad); logic [7:0] t0, g, c, h; 
 always_ff @(posedge clk) begin logic [7:0] t; if (en) t = a; y <= t; end always_ff @(posedge clk) begin if (en) t0 <= a; g <= en ? a : t0; end
 always_ff @(posedge clk) begin : cn static logic [7:0] cnt = 5; cnt = cnt + 1; z <= cnt; end initial c = 5; always_ff @(posedge clk) begin c <= c + 1; h <= c + 1; end assign w = 0; logic f; always_ff @(posedge clk) f <= 1; assign bad = f && (y != g || z != h); endmodule
module t_l3(input clk, input [3:0] a, output logic [3:0] y, output bad); logic [3:0] g, l; // a local kept from one round to the next
 always_ff @(posedge clk) begin for (int i = 0; i < 4; i++) begin logic t; if (a[i]) t = i[0]; y[i] <= t; end end
 always_ff @(posedge clk) begin automatic logic k = l[0]; for (int i = 0; i < 4; i++) begin if (a[i]) k = i[0]; g[i] <= k; end l[0] <= k; end assign bad = y != g; endmodule
module t_as(input [3:0] a, input [2:0] n, output [31:0] y, output bad); logic [0:3] k, r, r2; assign k = '{0: a[0], 2: a[2], default: 1'b0}; assign r = '{4{a[0]}}; assign r2 = '{2{a[0], a[1]}}; logic [0:3] d; assign d = '{default: a[3]}; assign y = {k, r, r2, d}; assign bad = {k, r, r2, d} != {a[0], 1'b0, a[2], 1'b0, {4{a[0]}}, a[0], a[1], a[0], a[1], {4{a[3]}}}; endmodule
module t_un(input clk, input [1:0] s, input [3:0] a, output logic [2:0] y, output bad); always_comb begin y = 0; (* full_case, parallel_case *) casez (a) 4'b1???: y = 1; 4'b?1??: y = 2; 4'b??1?: y = 3; endcase end logic [2:0] g; always_comb if (a[3]) g = 1; else if (a[2]) g = 2; else if (a[1]) g = 3; else g = 0; 
 logic [1:0] p, q; always_comb begin unique case (1'b1) a[0]: p = 1; a[1]: p = 2; a[2]: p = 3; default: p = 0; endcase q = a[0] ? 1 : a[1] ? 2 : a[2] ? 3 : 0; end logic [1:0] u; always_comb begin u = 0; unique if (a[0]) u = 1; else if (a[1]) u = 2; else if (a[2]) u = 3; end assign bad = y != g || p != q || u != q; endmodule
