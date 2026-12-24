//C clk=2
module q_lhsstream(input clk, input [15:0] d, output reg [7:0] a, output reg [7:0] b, output reg [15:0] c); always @(posedge clk) begin {<<4{a, b}} <= d; {>>{c}} <= {d[7:0], d[15:8]}; end endmodule
