//--- d1
module t(input clk, input [7:0] a, output logic [31:0] o); wire [31:0] off = {8'd0, 8'd5, 8'd3, 8'd0}; always_comb for (int i=0;i<4;i++) o[8*i +: 8] = 8'd100 / off[8*i +: 8] + 8'd3; endmodule
//--- d2
module t(input clk, input [7:0] a, output logic [15:0] o, output logic [15:0] p); wire [15:0] off = 16'd0; wire [15:0] n = 1000; function automatic [15:0] q(input [15:0] x, y); return x / y + 3; endfunction assign o = q(n, off); assign p = q(n, a | 1); endmodule
//--- d3
module t(input clk, input [7:0] a, output logic [31:0] o); wire [31:0] off = {8'd0, 8'd5, 8'd3, 8'd0}; always_ff @(posedge clk) for (int i=0;i<4;i++) o[8*i +: 8] <= (i == 2 ? a : 8'd100) / (i == 1 ? a : off[8*i +: 8]) + 8'd3; endmodule
//--- d4
module t(input clk, input [7:0] a, output logic [31:0] o); wire [95:0] m = '1; wire [27:0] off = {7'd10, 7'd90, 7'd3, 7'd92}; always_comb for (int i=0;i<4;i++) o[8*i +: 8] = m[off[7*i +: 7] +: 8] ^ (i == 3 ? m[a[6:0] % 80 +: 8] : 8'd0); endmodule
//--- d5
module t(input clk, input signed [31:0] a, output logic signed [31:0] o [3]); wire signed [31:0] n = -1; wire signed [31:0] k = 32'h80000000; always_comb for (int i=0;i<3;i++) o[i] = (i == 1 ? k : a) / (i == 1 ? n : 32'sd3); endmodule
//--- d6
module t(input clk, input signed [31:0] a, output logic signed [31:0] o, p, q); wire signed [31:0] n = -1; wire signed [31:0] k = 32'h80000000; function automatic signed [31:0] f(input signed [31:0] x, y); return x / y; endfunction always_comb begin o = f(k, n); p = f(a, 3); q = f(a, 5); end endmodule
//--- d7
module t(input clk, input [7:0] a, output logic [31:0] o); wire [7:0] z = 0, h = 100, f = 5; always_comb for (int i=0;i<4;i++) o[8*i +: 8] = h / (i == 0 ? z : i == 1 ? f : a) + 8'd3; endmodule
//--- d8
module t(input clk, input [7:0] a, output logic [31:0] o); wire [7:0] z = 0, h = 100; always_ff @(posedge clk) for (int i=0;i<4;i++) if (i == 0) o[7:0] <= h / z + 8'd3; else o[8*i +: 8] <= a / i + 3; endmodule
