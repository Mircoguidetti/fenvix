module n2(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] m[2]; 
  function automatic [7:0] h(input [7:0] x); if (x[0]) h = 1; else h = x; endfunction
  always_comb begin m = '{h(a), h(b)}; y = m[a[0]]; z = m[0]; end
endmodule
