// t - clk=2
module t(input clk, input [1:0] sz, input [31:0] d, input [1:0] a, input u, output reg [31:0] q); reg [31:0] s; always @(*) begin s=d>>{a,3'b0}; case(sz) 0: q={{24{s[7]&~u}},s[7:0]}; 1: q={{16{s[15]&~u}},s[15:0]}; 2,3: q=s; endcase end endmodule
