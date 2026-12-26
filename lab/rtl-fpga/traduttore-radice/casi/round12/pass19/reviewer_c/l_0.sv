// ==xx_if
module t(input clk, input [2:0] a, input [7:0] d, output reg [7:0] q);
always @(posedge clk) if (a / a == 1) q <= d; else q <= ~d;
endmodule
// ==xx_pin
module s(input [2:0] x, input [7:0] d, output [7:0] y); assign y = x ^ d; endmodule
module t(input [2:0] a, input [7:0] d, output [7:0] q);
s u(a / a, d, q);
endmodule
// ==xx_case
module t(input clk, input [2:0] a, input [7:0] d, output reg [7:0] q);
always_comb case (a % a + 3'd1) 3'd1: q = d; default: q = 7; endcase
endmodule
// ==xx_sel
module t(input clk, input [2:0] a, input [7:0] d, output reg q);
always_comb q = d[a / a];
endmodule
// ==xx_wr
module t(input clk, input [2:0] a, input [7:0] d, output reg [7:0] q);
always @(posedge clk) q[a / a] <= d[0];
endmodule
// ==xx_rep
module t(input clk, input [2:0] a, input [7:0] d, output reg [7:0] q);
always_comb begin q = d; for (int i = 0; i < 3; i++) if (i < a / a) q = q + 1; end
endmodule
// ==zz_if
module t(input clk, input [7:0] d, output reg [7:0] q);
wire [2:0] z; assign z = 0;
always @(posedge clk) if (z / z) q <= d; else q <= ~d;
endmodule
// ==zz_wr
module t(input clk, input [7:0] d, output reg [7:0] q);
wire [2:0] z; assign z = 0;
always @(posedge clk) q[z / z] <= d[0];
endmodule
// ==zz_tern
module t(input clk, input [7:0] d, output [7:0] q);
wire [2:0] z; assign z = 0;
assign q = (z / z) ? d : ~d;
endmodule
// ==zz_wh
module t(input clk, input [7:0] d, output reg [7:0] q);
wire [2:0] z; assign z = 0;
always_comb begin q = d; for (int i = 0; i < z / z; i++) q = q + 1; end
endmodule
// ==pe_lhs
module t(input clk, input [7:0] d, output reg [7:0] q);
wire [5:0] w = 6'h15;
always @(posedge clk) q[w[7:5]] <= d[0];
endmodule
// ==pe_sens
module t(input clk, input [7:0] d, output reg [7:0] q);
wire [7:0] w = 8'ha5;
wire c = clk;
always @(posedge clk iff w[11:4] == 8'h0a) q <= d;
endmodule
// ==pe_assert
module t(input clk, input [7:0] d, output reg [7:0] q);
wire [7:0] w = 8'ha5;
always @(posedge clk) begin q <= d; assert (w[11:4] == 8'h0a) else q <= 0; end
endmodule
// ==pe_for
module t(input clk, input [7:0] d, output reg [7:0] q);
wire [7:0] w = 8'ha5;
always_comb begin q = d; for (int i = 0; i < w[11:4]; i++) q = q + d; end
endmodule
// ==pe_task
module t(input clk, input [7:0] d, output reg [7:0] q);
wire [7:0] w = 8'ha5;
task tt(input [7:0] x); if (x == 8'h0a) q <= d; else q <= ~d; endtask
always @(posedge clk) tt(w[11:4]);
endmodule
