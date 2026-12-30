//@@
module y1(input signed [15:0] x, output [15:0] a, output [7:0] b, output [3:0] c, output [31:0] e); logic signed [3:0][3:0] v; assign v=x; assign a = 16'(v); assign c = v[1]; assign b = 8'(v); assign e = 32'(16'(v)); endmodule
//@@
module y2(input clk, input [3:0] s, input [7:0] x, output logic [15:0] y); for (genvar k=0;k<4;k++) always_ff @(posedge clk) if (x[k]) y[(s & 4'd12) | (k ^ 1)] <= x[k+4]; endmodule
//@@
module y3(input clk, input [3:0] s, input [7:0] x, output logic [15:0] y); for (genvar k=0;k<4;k++) always_ff @(posedge clk) if (x[k]) y[(s & 4'd13) | k] <= x[k+4]; endmodule
//@@
module y4(input clk, input [1:0] s, input [7:0] x, output logic [15:0] y); for (genvar k=0;k<4;k++) always_ff @(posedge clk) if (x[k]) y[{s,2'b0} | 4'(k)] <= x[k+4]; endmodule
//@@
module y5(input clk, input [3:0] s, input [7:0] x, output logic [31:0] y); for (genvar k=0;k<4;k++) always_ff @(posedge clk) if (x[k]) y[(((s & 4'd3) << 3) | (k<<1)) +: 2] <= x[k+:2]; endmodule
//@@
module y6(input clk, input a, output logic [3:0] y, output logic [3:0] z); wire w = a & !a; always @(w) y <= 4'd5; always @(w) z = a ? 4'd3 : 4'd9; endmodule
//@@
module y7(input clk, input a, output logic [3:0] y); localparam logic [1:0] W = 2'd2; wire [1:0] w = W; logic [3:0] t; always @(w) t <= 4'd5 + w; assign y = t; endmodule
//@@
module y8(input clk, rst, ld, input [7:0] d, input [3:0] b, output logic [7:0] q, output logic [7:0] z); function [7:0] f(input [7:0] x); f = x ^ {4'd0,b}; endfunction wire [7:0] w = d + 1; logic [7:0] tmp; always @(posedge clk or posedge ld) if (ld) begin tmp = f(w); q <= tmp; end else q <= q + 1; assign z = q; endmodule
//@@
module y9(input clk, rst_n, input [7:0] d, output logic [7:0] q); function automatic [7:0] f(input [7:0] x, input k); if (k) return x + 3; f = ~x; endfunction wire [7:0] w = d + 1; always @(posedge clk or negedge rst_n) if (!rst_n) q <= 0; else q <= f(w, d[0]); endmodule
