//C clk=2
module r_arr2(input clk, input [7:0] d, input [6:0] a, output [7:0] q); reg [7:0] r [0:127]; integer i; always @(posedge clk) begin r[0] <= d; for (i = 127; i > 0; i = i - 1) r[i] <= r[i-1] + r[(i * 3) % 128]; end assign q = r[a]; endmodule
