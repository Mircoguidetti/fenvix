module clock_gate_cell(output out, input en, input test_en, input in);
  reg en_latched;
  always @(*) if (!in) en_latched = en || test_en;
  assign out = en_latched && in;
endmodule
module gate_input(input clk, input clk2, input en, input t, input [7:0] d, output reg [7:0] q, output reg [7:0] p);
  wire gclk; clock_gate_cell c(gclk, en, t, clk);
  always @(posedge gclk) q <= d;
  always @(posedge clk2) p <= p + d;
endmodule
module gate_register(input clk, input clk2, input en, input t, input [7:0] d, output reg [7:0] q, output reg [7:0] p);
  wire gclk; reg e; clock_gate_cell c(gclk, e, t, clk);
  always @(posedge clk) e <= en;
  always @(posedge gclk) q <= d;
  always @(posedge clk2) p <= p + d;
endmodule
module gate_one_clock(input clk, input en, input t, input [7:0] d, output reg [7:0] q, output reg [7:0] p);
  wire gclk; reg e; clock_gate_cell c(gclk, e, t, clk);
  always @(posedge clk) e <= en;
  always @(posedge gclk) q <= d;
  always @(posedge clk) p <= p + q;
endmodule
