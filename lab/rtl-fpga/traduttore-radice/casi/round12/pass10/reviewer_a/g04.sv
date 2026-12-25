// replicate / streaming / concat of negative conditions into 40..64 bits
module g04(input clk, input [7:0] a, b, input [3:0] n, input [15:0] m [0:3], output [39:0] o1, output [63:0] o2, output [31:0] o3, output reg [47:0] o4, output [32:0] o5);
  assign o1 = {40{a < b}} >> n; assign o2 = {{32{m[a[1:0]] < m[b[1:0]]}}, 32'(m[a[3:2]] - m[b[3:2]])};
  assign o3 = 32'(-(a == b)) >> n; always @(posedge clk) o4 <= 48'(signed'(m[a[1:0]] - m[b[1:0]])) + {48{a[7] ^ b[7]}};
  assign o5 = 33'(~(32'(m[n[1:0]]))) + 33'd1;
endmodule
