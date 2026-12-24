module sg59 #(parameter PA = 4'd9, parameter signed PB = 4'd9, parameter signed [3:0] PC = 9, parameter [3:0] PD = -4'sd3, parameter PE = -4'sd3, parameter integer PF = -5, parameter int unsigned PG = 7, parameter PS = -8'sd9)
 (input clk, input signed [7:0] e, f, input [7:0] d, input a, output reg [7:0] q, r, s);
  typedef enum logic signed [3:0] {E0 = -4'sd2, E1 = 4'sd3} en_t; typedef enum {F0 = -2, F1 = 3} fn_t; typedef enum logic [3:0] {G0 = 4'd14, G1 = 4'd3} gn_t;
  typedef logic signed [7:0] t8; typedef logic signed [4:0] ts5; typedef logic [4:0] tu5; typedef ts5 tt5;
  function signed [7:0] fs(input [7:0] z); fs = z; endfunction
  function [7:0] fu(input signed [7:0] z); fu = z; endfunction
  function integer fi(input [7:0] z); fi = z - 9; endfunction
  wire signed sb = a; en_t en; always_comb en = a ? E0 : E1; tu5 u5; ts5 s5t; tt5 st2; always_comb begin u5 = d; s5t = d; st2 = d[6:2]; end
  always @(posedge clk) begin q <= $countones(d) - 5 > f; r <= ($countones(d) - 5 > f) ? e : d; s <= 0; end
endmodule
