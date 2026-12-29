
module x23(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
logic [31:0] l; always_ff @(posedge clk) l <= rst ? 32'h1 : {l[30:0], l[31] ^ l[21] ^ l[1] ^ l[0]}; assign r = l; assign q = l[a[4:0] -: 1] ? a : b;
endmodule
