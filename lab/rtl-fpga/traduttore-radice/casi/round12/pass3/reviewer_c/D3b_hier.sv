interface bus; logic [3:0] a; endinterface
module D3b_hier(input clk, input [3:0] a, output logic [3:0] y);
  wire k = 1'b1; bus b(); assign b.a = a;
  always @(k) y = b.a;
endmodule
