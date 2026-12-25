module ia(input clk, input [3:0] a, input b, output logic [3:0] y); always_ff @(posedge clk) y <= a + b; endmodule
module g_inst_array(input clk, input [15:0] a, input [3:0] b, input [0:3] c, output [15:0] y, z); ia u [3:0](clk, a, b, y); ia v [0:3](clk, a, c, z); endmodule
