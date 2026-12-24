//C clk=2
module c_sel100b(input clk, input [99:0] a, input [4:0] s, output reg [7:0] y, output reg [15:0] z); always @(posedge clk) begin y <= a[8*s +: 8]; z <= a[{s, 2'b0} +: 16]; end endmodule
