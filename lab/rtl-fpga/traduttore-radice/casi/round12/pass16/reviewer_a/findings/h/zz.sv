module t_zb(input clk, input a, output o); function isz(input x); isz = x === 1'bz; endfunction assign o = isz(a); endmodule
module t_zc(input clk, input a, output logic o); always_ff @(posedge clk) if (a !== 1'bz && a !== 1'bx) o <= a; endmodule
module t_zd(input clk, input a, output logic o); always_ff @(posedge clk) o <= {a, 1'b1} === {1'bz, 1'b1}; endmodule
module t_ze(input clk, input [3:0] a, output logic o); always_ff @(posedge clk) o <= a[2] === 1'bz; endmodule
module t_zf(input clk, input a, b, output logic o); wire w = a; always_ff @(posedge clk) o <= (w === 1'bz) ? b : w; endmodule
module t_x1(input clk, input [3:0] a, output logic o); localparam X = 4'b1x0x; always_ff @(posedge clk) o <= a == X; endmodule
module t_x2(input clk, input [3:0] a, output logic o); always_ff @(posedge clk) o <= a < 4'b1xxx; endmodule
module t_x3(input clk, input [3:0] a, output logic o); always_ff @(posedge clk) if (a & 4'bx000) o <= 1; else o <= 0; endmodule
module t_x4(input clk, input [3:0] a, output logic o); always_ff @(posedge clk) o <= (a == 4'b1x00) | a[0]; endmodule
module t_x5(input clk, input a, output logic o); always_ff @(posedge clk) o <= a === 1'bx ? 1'b1 : a; endmodule
module t_za(input clk, input [3:0] a, output o); assign o = a === {4{1'bz}}; endmodule
module t_u1(input clk, input a, b, output logic o); logic t; always @* begin t <= a; end always @* o = t ^ b; endmodule
module t_u2(input clk, input a, b, output logic o); logic t; always_latch if (clk) t <= a; always_ff @(negedge clk) o <= t; endmodule
module t_u3(input clk, input a, b, output logic o); logic t; always_latch if (!clk) t <= a; always_ff @(posedge clk) o <= t; endmodule
module t_u4(input clk, input a, b, output logic o); logic t; assign #2 t = a; always_ff @(posedge clk) o <= t; endmodule
module t_u5(input clk, input a, b, output logic o); initial begin o = 0; #5; o = 1; end endmodule
