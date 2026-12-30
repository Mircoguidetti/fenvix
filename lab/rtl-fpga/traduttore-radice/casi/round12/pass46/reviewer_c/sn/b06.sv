module b06(input clk, input [7:0] a, output logic [7:0] y); // shift by a negative number, power of 2 by a shift of a wider number
always_ff @(posedge clk) y <= a >> (a[3:0] - 4'd8) | 8'(16'd1 << a[7:4]); endmodule
