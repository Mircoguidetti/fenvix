// ==fp1
module s(input [3:0] cfg, output [3:0] y); assign y = ~cfg; endmodule
module t(input [11:0] a, input [3:0] b, output [7:0] q, output [3:0] y);
wire [11:0] cfg = a; assign q = cfg[11:4] + cfg[15:8];
s u(4'd3, y);
endmodule
// ==fp2
module t(input clk, input [11:0] a, output reg [7:0] q);
always @(posedge clk) q <= a[15:8];
endmodule
// ==fp3
module t(input clk, input [11:0] a, output reg [7:0] q);
always @(posedge clk) if (a[15:8] == 3) q <= a[7:0];
endmodule
// ==ifz
module t(input clk, input [7:0] a, output reg [7:0] q);
wire [7:0] z = 0;
always @(posedge clk) if (a > (8'd5 / z)) q <= a; else q <= 1;
endmodule
// ==ifz2
module t(input clk, input [7:0] a, output reg [7:0] q);
wire [7:0] z = 0;
always @(posedge clk) if (a > (8'd5 % z + 8'd3)) q <= a; else q <= 1;
endmodule
// ==casez0
module t(input [7:0] a, output reg [7:0] q);
wire [7:0] z = 0;
always_comb case (8'd5 / z + 8'd3) a: q = 1; default: q = 2; endcase
endmodule
// ==smin
module t(input [7:0] a, output reg [7:0] q);
wire signed [7:0] z = -128; wire signed [7:0] m = -1;
always_comb if ((z / m) == 8'sh80) q = a; else q = ~a;
endmodule
// ==smin_pin
module s(input [7:0] x, a, output [7:0] y); assign y = x ^ a; endmodule
module t(input [7:0] a, output [7:0] q);
wire signed [7:0] z = -128; wire signed [7:0] m = -1;
s u(z / m, a, q);
endmodule
