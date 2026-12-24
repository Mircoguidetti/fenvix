module r6_const(input clk, input [7:0] d, output [7:0] q);
 let mx(a,b) = a > b ? a : b; const logic [7:0] k = 8'h17; logic [7:0] r; always_ff @(posedge clk) r <= mx(d, k) ^ r; assign q = r;
endmodule
