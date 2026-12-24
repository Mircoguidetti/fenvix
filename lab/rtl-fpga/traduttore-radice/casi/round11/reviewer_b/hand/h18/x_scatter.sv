//C clk=2
module x_scatter(input clk, input [31:0] v, input [159:0] s, input [255:0] d, output reg [255:0] q); integer i; always @(posedge clk) for (i = 0; i < 32; i = i + 1) if (v[i]) q[8*s[5*i +: 5] +: 8] <= d[8*i +: 8]; endmodule
