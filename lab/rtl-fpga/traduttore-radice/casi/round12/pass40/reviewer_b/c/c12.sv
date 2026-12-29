// IBM bit order
module c12(input clk, input [0:63] a, input [0:2] s, input [0:4] n, input we, input [0:7] w, output reg [0:63] q, output reg [0:7] b, output [0:3] p, output reg [0:15] h);
 always @(posedge clk) begin q <= a; if (we) q[s*8 +: 8] <= w; b <= q[{s,3'b0} +: 8]; h <= q[63-n -: 16]; end
 assign p = {^q[0:15],^q[16:31],^q[32:47],^q[48:63]};
endmodule
