module n5(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] m[2]; logic s;
  function automatic [7:0] h(input [7:0] x); h = x * 3; endfunction
  assign s = a[0];
  assign m = s ? '{h(a), b} : '{b, h(b)};
  assign y = m[a[1]]; 
  always_comb begin int c; c = 0; foreach (m[i]) if (h(m[i]) > 8'h80) c++; z = c; end
endmodule
