//C clk=2
module r_shl(input clk, input [3:0] d, output reg [127:0] r); integer i; always @(posedge clk) begin r[0] <= d[0]; for (i = 1; i < 128; i = i + 1) r[i] <= r[i-1]; end endmodule
