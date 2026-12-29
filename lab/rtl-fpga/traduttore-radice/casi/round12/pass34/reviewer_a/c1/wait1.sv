module t(input clk, input [3:0] a, output logic [3:0] y, z);
 wire w = a[0] & !a[0]; wire o = 1'b1;
 always @(w or posedge o) y = a; always @(posedge clk) z <= y;
endmodule
