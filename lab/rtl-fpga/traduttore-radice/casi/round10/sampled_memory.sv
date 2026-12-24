module pb(input clk, input en, input [1:0] i, input [7:0] d, output reg [7:0] z);
 reg [7:0] m [0:3]; 
 always @(posedge clk) begin if (en) m[i] = d; end
 always @(posedge clk) begin z <= $sampled(m[i ^ 1]); end
endmodule
