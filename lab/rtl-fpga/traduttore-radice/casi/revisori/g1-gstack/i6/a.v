`celldefine
module s(input clk, input [3:0] x, output [3:0] y); (* keep *) reg [3:0] k; always @(posedge clk) k <= x; assign y = k; endmodule
`endcelldefine
module q(input clk, input [3:0] x, output [3:0] o0);
  /* verilator lint_off WIDTH */
  // verilator public_module
  reg [3:0] t /* verilator public_flat_rw */;
  // synopsys translate_off
  initial $display("ciao");
  // synopsys translate_on
  always @(posedge clk) t <= x;
  s u(.clk(clk), .x(t), .y(o0));
endmodule
