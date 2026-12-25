module e1(input clk, input [7:0] a, b, output logic [7:0] y, z);
  logic [7:0] t; 
  always_comb begin for (int i=0;i<8;i++) t[i] = a[7-i]; end
  function automatic [7:0] rev(input [7:0] x); for (int i=0;i<8;i++) rev[i] = x[7-i]; endfunction
  always_ff @(posedge clk) begin y <= rev(b) ^ t; z <= z + (rev(a) >> b[2:0]); end
endmodule
