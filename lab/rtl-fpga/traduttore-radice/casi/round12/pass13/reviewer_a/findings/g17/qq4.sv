module qq4(input clk, input [7:0] a, output logic [7:0] y, z); logic d2 = 0; always @(posedge clk) d2 = ~d2; always @(posedge d2) y <= a; always @(posedge clk) if (d2) z <= y; endmodule
