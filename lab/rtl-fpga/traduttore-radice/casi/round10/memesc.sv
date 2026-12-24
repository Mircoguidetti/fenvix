module memesc(input clk, input [7:0] d, input [2:0] a, output reg [7:0] y);
 reg [7:0] \m//x [0:7]; reg [7:0] \m//y [0:7]; always @(posedge clk) begin \m//x [a] <= d; \m//y [a] <= d+1; y <= \m//x [a+1] ^ \m//y [a]; end
endmodule
