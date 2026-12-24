// round 28 (gstack, LOW: a macro left by the chip and never used, with an ifdef on a macro name in its body)
// the chip leaves a macro with an `ifdef (name from another macro) in its body and does not use it
`define SEL TB_FAST
`define PICK `ifdef `SEL 8'd2 `else 8'd1 `endif
module ca(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + 8'd1;
endmodule
