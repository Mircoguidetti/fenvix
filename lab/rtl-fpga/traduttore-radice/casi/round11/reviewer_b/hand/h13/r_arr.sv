//C clk=2
module r_arr(input clk, input [7:0] d, input [6:0] a, output [7:0] q); reg [7:0] r [0:127]; integer i; always @(posedge clk) begin for (i = 0; i < 127; i = i + 1) r[i] <= r[i+1]; r[127] <= d; end assign q = r[a]; endmodule
