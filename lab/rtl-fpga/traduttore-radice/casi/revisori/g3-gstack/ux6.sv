module t(input clk, input [2:0] s, input [3:0] x, output reg [3:0] a, output reg [7:0] b, output reg c);
 wire [3:0] nc; reg [5:0] v; 
 always_ff @(posedge clk) begin v <= {v[1:0],x}; a <= s[0] ? 4'bx : x; b <= {4'bx, x} + 8'd3; c <= v[s] ^ (nc[1] === 1'bx); end
endmodule
