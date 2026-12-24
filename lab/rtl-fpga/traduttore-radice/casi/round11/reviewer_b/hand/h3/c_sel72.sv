//C clk=2
module c_sel72(input clk, input [71:0] a, input [6:0] s, output reg [7:0] y, output reg [15:0] z); always @(posedge clk) begin y <= a[s +: 8]; z <= a[s +: 16]; end endmodule
