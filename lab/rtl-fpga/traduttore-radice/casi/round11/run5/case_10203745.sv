module case_10203745_u0(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [3:0] p);
  wire r1 = rst_n & sel;
  reg [5:0] q2;
  always @(posedge clk or negedge r1) if (!r1) q2 <= 6'd0; else if (!r1) q2 <= 6'd0; else q2 <= (q2 + 6'd63);
  reg f3 = 0; always @(posedge clk or negedge r1) if (!r1) f3 <= 0; else f3 <= en;
  wire b4 = en;
  reg [5:0] l5; always @* if (clk) l5 = (e | 6'd0);
  reg [5:0] l6; always @* if (!r1) l6 = 6'd63; else if (clk2 & l5[4]) l6 = d;
  reg [5:0] q7 = 6'd5;
  always @(posedge clk or negedge r1) if (!r1) q7 <= 6'd63; else if (sel) q7 <= (q7 + l5); else q7 <= q7;
  wire mclk8 = f3 ? clk2 : ~clk2;
  reg [5:0] q9 = 6'd0;
  always_ff @(posedge clk2 iff (((((q2[5] | (f3 & q2[0])) ^ l5[1]) | e[4]) | (~sel)) & f3)) q9 <= q9;
  assign o = {q2, l5, l6, q7, q9}; assign p = {en, sel, f3, b4};
endmodule

module case_10203745_u2_c1 #(parameter signed [5:0] P = 3, parameter W = 3) (input clk, input signed [W-1:0] x, input [11:0] y, output reg signed [19:0] o);
  always @(negedge clk) o <= x + P;
endmodule
module case_10203745_u2_p3 #(parameter N = 4, parameter [3:0] K = 1) (input clk, input [7:0] x, output reg [N-1:0] o);
  reg signed [N-1:0] t = K;
  generate if (N > 6) begin : g always @(posedge clk) t <= t + x; end else begin : g always @(posedge clk) t <= t - x[3:0]; end endgenerate
  always @(posedge clk) o <= t ^ x;
endmodule
module case_10203745_u2(input clk, input rst, input rst_n, input [0:0] a, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [31:0] g, output reg signed [32:0] q0, output reg signed [7:0] q1, output reg [11:0] q2, output reg [7:0] q3);
  reg [8:0] t0; always @* begin t0 = b; unique case (b) 4'b0110: t0 = ((g[24:13] & f) == (a < c)); 4'd2: t0 = ((f - 4'd13) ? g : a); default: ; endcase end
  always @(posedge clk) q0 <= t0;
  wire [19:0] w1; case_10203745_u2_c1 #(.W(36), .P(48)) u1 (.clk(clk), .x(((b[3:3] != d) ? a : g)), .y(((d >> 3) == (f >> 2))), .o(w1));
  always @(posedge clk) q1 <= w1;
  function automatic [11:0] f2(input [7:0] x, input signed [3:0] y); reg [12:0] t; begin t = x; case (y[1:0]) 0: t = x * y; default: ; endcase if (t > y) f2 = t; else f2 = t >>> 1; end endfunction
  always @(posedge clk) q2 <= f2(((f + a) ? ~(5'sd3) : (f != c)), ((g[28:24] >>> 5) != (a ? c : g)));
  wire [1:0] y3; wire [10:0] z3; case_10203745_u2_p3 #(.N(2)) a3 (clk, d, y3); case_10203745_u2_p3 #(.N(11), .K(12)) b3 (.clk(clk), .x(e), .o(z3));
  always @(posedge clk) q3 <= y3 - z3;
endmodule

module case_10203745(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [152:0] o);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg open; always @* if (!clk) open = en; wire gate = clk & open;
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [29:0] w0_o;
  wire [3:0] w0_p;
  case_10203745_u0 u0(.clk(clk2), .clk2(gate), .rst_n(rst_n), .en(bus0[3:3] ^ {d, e}), .sel(bus0[14:14] ^ {d, e}), .d(bus0[14:9] ^ {d, e}), .e(bus0[8:3]), .o(w0_o), .p(w0_p));
  wire [57:0] bus1 = {w0_o, w0_p, bus0};
  wire [29:0] w1_o;
  wire [3:0] w1_p;
  case_10203745_u0 u1(.clk(clk), .clk2(half), .rst_n(late[1]), .en(bus1[43:43]), .sel(bus1[54:54]), .d(bus1[25:20]), .e(bus1[32:27]), .o(w1_o), .p(w1_p));
  wire some1 = w1_o[0];
  wire [91:0] bus2 = {w1_o, w1_p, bus1};
  wire [32:0] w2_q0;
  wire [7:0] w2_q1;
  wire [11:0] w2_q2;
  wire [7:0] w2_q3;
  case_10203745_u2 u2(.clk(clk), .rst(~bus2[55]), .rst_n(bus2[1]), .a(bus2[43:43]), .b(bus2[3:0] ^ {d, e}), .c(bus2[72:69]), .d(bus2[7:0]), .e(bus2[84:77] ^ {d, e}), .f(bus2[44:32] ^ {d, e}), .g(bus2[82:51]), .q0(w2_q0), .q1(w2_q1), .q2(w2_q2), .q3(w2_q3));
  wire some2 = w2_q0[0];
  assign o = {w2_q0, w2_q1, w2_q2, w2_q3, bus2};
endmodule
