module u1(input logic clk, input logic [7:0] a[4], output logic [7:0] q[4]); // slice given whole-range
 logic [7:0] m[8]; always_ff @(posedge clk) begin m[0:3]<=a; m[4:7]<=m[0:3]; end assign q=m[4:7]; endmodule
