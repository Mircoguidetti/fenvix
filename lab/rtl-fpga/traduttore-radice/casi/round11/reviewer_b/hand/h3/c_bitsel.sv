//C clk=2
module c_bitsel(input clk, input [99:0] a, input [6:0] i, input [71:0] b, input [19:0] c, output reg x, output reg y, output reg z); always @(posedge clk) begin x <= a[i]; y <= b[i]; z <= c[i[4:0]]; end endmodule
