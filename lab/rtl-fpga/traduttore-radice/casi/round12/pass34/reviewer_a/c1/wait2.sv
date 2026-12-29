module t(input clk, input [3:0] a, output logic [3:0] y, z);
 wire w = 0; always @(w) y = 4'd5; always @(posedge clk) z <= y + a;
endmodule
