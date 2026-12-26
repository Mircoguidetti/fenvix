
module km(input clk, input [7:0] a, output logic [7:0] y); /* verilator public_module */ always_ff @(posedge clk) y <= a + 1; endmodule
module t_meta5(input clk, input [7:0] a, output [7:0] y); logic [7:0] m; km k1(clk, a, m); km k2(clk, m, y); endmodule
module t_meta6(input clk, input [3:0] a, output logic [3:0] y); always_comb (* full_case, parallel_case *) case (a) 1: y = 2; 2: y = 4; 4: y = 8; default: y = 0; endcase endmodule
module t_meta7(input clk, input [1:0] a, output logic [3:0] y); always_comb case (a) // synopsys full_case parallel_case
 0: y = 1; 1: y = 2; 2: y = 4; endcase endmodule
module t_fork(input clk, input [3:0] a, output logic [3:0] y, z); always_ff @(posedge clk) fork y <= a; z <= ~a; join endmodule
module t_final(input clk, input [3:0] a, output logic [3:0] y); always @(posedge clk) begin y <= a; if (a == 15) $finish; end endmodule
