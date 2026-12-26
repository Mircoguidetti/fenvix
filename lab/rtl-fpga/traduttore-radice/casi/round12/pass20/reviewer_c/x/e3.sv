module st #(parameter EN = 1)(input clk, input [3:0] d, output logic [7:0] q); always_ff @(posedge clk) q <= {2'b10, EN, 1'b0, d}; endmodule
module t_e3(input clk, input [3:0] a, output [7:0] o); localparam int DEPTH = 16; st #(.EN(DEPTH > 8)) u(clk, a, o); endmodule
