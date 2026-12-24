//C clk=2
module s_final(input clk, input [1:0] s, output reg q); always @(posedge clk) begin q <= s[0]; assert final (s != 3); assume (s != 2); assert #0 (s != 1); end endmodule
