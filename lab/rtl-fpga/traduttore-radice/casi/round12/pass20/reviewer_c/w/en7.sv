// a data path that is inverted when a bit of the configuration asks for it
module stage #(parameter BYPASS = 0)(input clk, input [7:0] d, output logic [7:0] q);
  logic [7:0] r;
  always_ff @(posedge clk) r <= d ^ 8'h0f;
  assign q = ~BYPASS ? r : d;
endmodule
module t_en7 #(parameter logic [3:0] CFG = 4'b0100)(input clk, input [7:0] a, output [7:0] o);
  stage #(.BYPASS(CFG[2])) u(clk, a, o);
endmodule
