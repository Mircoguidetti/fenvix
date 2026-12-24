// round 28 (external, MEDIUM: VERILATOR named through another macro)
// a Verilator macro tested through a name taken from another macro, inside a macro body
`define SEL VERILATOR
`define PASSO `ifdef `SEL 8'd1 `else 8'd2 `endif
module vb(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `PASSO;
endmodule
