module q(input clk, input we, input [15:0] a, input [15:0] b, input [31:0] d, output reg [31:0] y);
reg [31:0] m [0:65535];
always @(posedge clk) begin if (we) m[a] <= d; y <= m[b]; end
endmodule
