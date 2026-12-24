module n7(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y);
  logic [7:0] m[2]; 
  function automatic [7:0] rev(input [7:0] x); for (int i=0;i<8;i++) rev[i] = x[7-i]; endfunction
  assign m = '{rev(a), rev(b)};
  assign y = m[0] ^ m[1];
endmodule
