// round 29 (gstack, MEDIUM: a comment line with a backslash, then a body line that starts with define)
// a multi-line macro with a comment line, then a body line that starts with `define
`define AAA 1
`define CFG \
  // note \
`define BUS_W 8
`define ZZZ 2
module cb(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + 8'd1;
endmodule
