//C clk=2
module c_sel200(input clk, input [199:0] a, input [7:0] s, output reg [7:0] y, output reg [31:0] z, output reg [3:0] n); always @(posedge clk) begin y <= a[s +: 8]; z <= a[s -: 32]; n <= a[{s[7:2], 2'b0} +: 4]; end endmodule
