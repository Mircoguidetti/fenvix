//C clk=2
module sub #(parameter logic [3:0] P = 1)(input [15:0] a, output logic [15:0] y); localparam logic [3:0] K [2] = '{P, 4'd2}; localparam int Q = $size(K) + (P + 4'd9 > 4'd3 ? 1 : 0); assign y = Q; wire [P:0] t = '1; endmodule
module v4(input clk, input [15:0] a, output [15:0] y, z); sub #(9) s0(a, y); sub #(10) s1(a, z); endmodule
