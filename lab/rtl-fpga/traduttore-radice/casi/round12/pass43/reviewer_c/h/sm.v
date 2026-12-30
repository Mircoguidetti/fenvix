// signed old verilog-2001 with integer mixes, taps from a function, FIR + CORDIC
module cordic #(parameter W = 16, N = 12) (input clk, input rst, input signed [W-1:0] xi, yi, zi, input vi, output signed [W-1:0] xo, yo, zo, output vo);
 function signed [W-1:0] atan; input integer i; case (i) 0: atan = 8192; 1: atan = 4836; 2: atan = 2555; 3: atan = 1297; 4: atan = 651; 5: atan = 326; 6: atan = 163; 7: atan = 81; 8: atan = 41; 9: atan = 20; 10: atan = 10; 11: atan = 5; default: atan = 0; endcase endfunction
 reg signed [W+1:0] x [0:N], y [0:N]; reg signed [W-1:0] z [0:N]; reg [N:0] v;
 integer j;
 always @* begin x[0] = xi; y[0] = yi; z[0] = zi; v[0] = vi; end
 genvar i; generate for (i = 0; i < N; i = i + 1) begin : st
  wire d = z[i][W-1]; wire signed [W+1:0] xs = x[i] >>> i, ys = y[i] >>> i;
  always @(posedge clk) begin x[i+1] <= d ? x[i] + ys : x[i] - ys; y[i+1] <= d ? y[i] - xs : y[i] + xs; z[i+1] <= d ? z[i] + atan(i) : z[i] - atan(i); end
  always @(posedge clk) if (rst) v[i+1] <= 1'b0; else v[i+1] <= v[i];
 end endgenerate
 assign xo = x[N] >>> 2, yo = y[N] / 4, zo = z[N], vo = v[N];
endmodule
module fir #(parameter T = 8, parameter signed [8*T-1:0] CO = {8'sd3, -8'sd9, 8'sd27, 8'sd90, 8'sd90, 8'sd27, -8'sd9, 8'sd3}) (input clk, en, input signed [11:0] s, output reg signed [23:0] o, output reg [7:0] mod, output reg signed [11:0] dv);
 reg signed [11:0] dl [0:T-1]; integer i; reg signed [23:0] ac;
 always @(posedge clk) if (en) begin ac = 0; dl[0] <= s; for (i = 1; i < T; i = i + 1) dl[i] <= dl[i-1]; for (i = 0; i < T; i = i + 1) ac = ac + $signed(CO[8*i +: 8]) * dl[i]; o <= ac; mod <= s % 12; dv <= s / -7; end
endmodule
module sm (input clk, rst, en, input signed [15:0] a, b, c, output signed [15:0] x, y, z, output v, output signed [23:0] o, output [7:0] md, output signed [11:0] dv);
 cordic u (clk, rst, a, b, c, en, x, y, z, v); fir #(.T(8)) f (.clk(clk), .en(en), .s(a[11:0]), .o(o), .mod(md), .dv(dv));
endmodule
