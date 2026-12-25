module cs5(input clk, input [3:0] a, output logic [3:0] y, output logic [3:0] z);
 wire k = a[0] & ~a[0]; wire on = ~k; always @(posedge clk or posedge on) if (on) y <= 4'd9; else y <= a; always_ff @(posedge clk) z <= z + y;
endmodule
