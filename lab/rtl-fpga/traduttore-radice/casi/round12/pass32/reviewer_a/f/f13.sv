// f13 array element
module t(input clk, input [1:0] op, input [7:0] a, output logic [7:0] y); logic [7:0] m [0:1]; always_comb begin case (op) 0: m[0] = a; 1: m[0] = 2; 2: m[0] = 3; 3: m[0] = 4; endcase m[1] = m[0] + 1; y = m[1]; end endmodule
