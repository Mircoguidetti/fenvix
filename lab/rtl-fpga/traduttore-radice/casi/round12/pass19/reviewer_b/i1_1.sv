
module km(input clk, input [7:0] a, output logic [7:0] y); /* verilator no_inline_module */ always_ff @(posedge clk) y <= a + 1; endmodule
module t_meta4(input clk, input [7:0] a, output [7:0] y); logic [7:0] m; km k1(clk, a, m); km k2(clk, m, y); endmodule
