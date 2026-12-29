module t(input clk, input [7:0] a, b, output logic [2:0] y); assign y = {a === b, a !== 8'hx1, a == 8'b1?}; endmodule
