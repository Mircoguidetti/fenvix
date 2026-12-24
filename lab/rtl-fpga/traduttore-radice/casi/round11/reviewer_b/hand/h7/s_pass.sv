//C clk=2
module s_pass(input clk, input [3:0] s, output reg [3:0] ok); initial ok = 0; always @(posedge clk) assert (s < 9) ok <= ok + 1; else ok <= 0; endmodule
