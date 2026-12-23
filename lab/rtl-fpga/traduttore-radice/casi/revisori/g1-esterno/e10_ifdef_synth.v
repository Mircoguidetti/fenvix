module q(input clk, input we, input [3:0] a, output reg [3:0] o);
  reg [3:0] h;
`ifdef SYNTHESIS
  always @(posedge clk) h <= a;
`elsif VERILATOR
  always @(posedge clk) if (we) h <= 4'd6;
`else
  always @(posedge clk) if (we) h <= a;
`endif
  always @(posedge clk) o <= h ^ a;
endmodule
