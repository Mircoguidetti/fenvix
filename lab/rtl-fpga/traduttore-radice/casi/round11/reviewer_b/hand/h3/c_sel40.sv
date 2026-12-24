//C clk=2
module c_sel40(input clk, input [39:0] a, input [5:0] s, output reg [7:0] y, output reg [31:0] z); always @(posedge clk) begin y <= a[s +: 8]; z <= a[s +: 32]; end endmodule
