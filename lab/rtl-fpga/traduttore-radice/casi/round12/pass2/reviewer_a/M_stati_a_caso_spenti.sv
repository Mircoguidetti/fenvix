module M_stati_a_caso_spenti(input clk, input [3:0] a, input s, output reg [19:0] n, output reg f, output [3:0] q);
  always @(posedge clk) begin n <= n + 1; f <= n == 20'hABCDE; end
`ifdef CON
  function [3:0] dec(input [1:0] p); case (p) 0: dec = 1; 1: dec = 2; 2: dec = 4; endcase endfunction   // non da' un valore per p = 3
  reg [3:0] o; always @* o = dec(a[1:0]); assign q = o;
`else
  assign q = a;
`endif
endmodule
