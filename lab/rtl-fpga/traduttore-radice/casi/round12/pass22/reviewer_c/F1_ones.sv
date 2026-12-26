module lane #(parameter logic [3:0] LANES = '1)(input clk, input [3:0] a, output logic [3:0] q); always_ff @(posedge clk) q <= a & LANES; endmodule
module t1(input clk, input [3:0] a, output [3:0] y, output logic [3:0] e); lane #(.LANES(1)) u(clk, a, y); always_ff @(posedge clk) e <= a & 4'h1; endmodule
module t2(input clk, input [3:0] a, output [3:0] y, output logic [3:0] e); lane #(.LANES(1'b1)) u(clk, a, y); always_ff @(posedge clk) e <= a & 4'h1; endmodule
module t3(input clk, input [3:0] a, output [3:0] y, output logic [3:0] e); lane #(.LANES(4'd1)) u(clk, a, y); always_ff @(posedge clk) e <= a & 4'h1; endmodule
module t4(input clk, input [3:0] a, output [3:0] y, output logic [3:0] e); lane #(.LANES(4'b0001)) u(clk, a, y); always_ff @(posedge clk) e <= a & 4'h1; endmodule
module t5(input clk, input [3:0] a, output [3:0] y, output logic [3:0] e); localparam N = 1; lane #(.LANES(N)) u(clk, a, y); always_ff @(posedge clk) e <= a & 4'h1; endmodule
module t6(input clk, input [3:0] a, output [3:0] y, output logic [3:0] e); lane u(clk, a, y); defparam u.LANES = 1; always_ff @(posedge clk) e <= a & 4'h1; endmodule
module t7(input clk, input [3:0] a, output [3:0] y, output logic [3:0] e); lane #(.LANES(3)) u(clk, a, y); always_ff @(posedge clk) e <= a & 4'h3; endmodule
module lane2 #(parameter [3:0] LANES = ~4'd0)(input clk, input [3:0] a, output logic [3:0] q); always_ff @(posedge clk) q <= a & LANES; endmodule
module t8(input clk, input [3:0] a, output [3:0] y, output logic [3:0] e); lane2 #(.LANES(1)) u(clk, a, y); always_ff @(posedge clk) e <= a & 4'h1; endmodule
module tdir(input clk, input [3:0] a, output [3:0] y, output logic [3:0] e); lane #(1) u(clk, a, y); always_ff @(posedge clk) e <= a & 4'h1; endmodule
