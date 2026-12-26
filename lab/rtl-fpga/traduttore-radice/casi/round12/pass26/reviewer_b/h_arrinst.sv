//C clk=2
module fa(input a, b, ci, output s, co); assign {co, s} = a + b + ci; endmodule
module ff #(parameter W=1, parameter [W-1:0] R = 0)(input clk, input r, input [W-1:0] d, output reg [W-1:0] q); always @(posedge clk) if (r) q <= R; else q <= d; endmodule
module arrinst(input clk, input r, input [7:0] a, b, input cin, output [7:0] s, output co, output [7:0] q, output [0:7] up, output [15:0] pk);
  wire [8:0] c; assign c[0] = cin; fa u[7:0](.a(a), .b(b), .ci(c[7:0]), .s(s), .co(c[8:1])); assign co = c[8];
  ff #(.R(1'b1)) f[7:0](.clk, .r, .d(s), .q(q));
  wire [0:7] x = a; assign up = {x[0:3], x[4 +: 4]} ^ x[7 -: 8];
  wire [3:0] nib [0:3]; genvar i; generate for (i = 0; i < 4; i = i + 1) begin : g if (i % 2) assign nib[i] = a[i +: 4]; else assign nib[i] = b[7-i -: 4]; end endgenerate
  assign pk = {nib[3], nib[2], nib[1], nib[0]};
endmodule
