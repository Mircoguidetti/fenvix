module q(input clk, input we, input [19:0] a, input [19:0] b, input [31:0] d, output reg [31:0] y);
reg [31:0] m [0:1048575];
always @(posedge clk) begin if (we) m[a] <= d; y <= m[b]; end
endmodule
