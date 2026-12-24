module sh3(input clk, input [2:0] a, input [2:0] s, output reg [1:0] q, output [31:0] u, output [31:0] w, output [31:0] v);
  wire [32:0] j = 33'(a[1:0]) | (33'(a[2]) << (s * 5));
  always @(posedge clk) q <= ((30 >> j[29:21]) >>> j);
  assign u = ((30 >> j[29:21]) >> j); assign w = (30 >>> j); assign v = (32'(a) << j);
endmodule
