// round 29 (gstack, MEDIUM: endmodule : name)
// endmodule with an end label (valid SystemVerilog)
module inc8(input [7:0] a, output [7:0] y);
  assign y = a + 8'd1;
endmodule : inc8
module md(input clk, input [7:0] d, output reg [7:0] q);
  wire [7:0] y;
  inc8 c(.a(d), .y(y));
  initial q = 8'h00;
  always @(posedge clk) q <= y;
endmodule : md
