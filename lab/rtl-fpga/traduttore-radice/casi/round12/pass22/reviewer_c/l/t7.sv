module t7(input clk, input [7:0] a, output logic [7:0] y); logic d; always_ff @(posedge clk) d<=~d; always_ff @(posedge d) y<=a; endmodule
