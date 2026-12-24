module n9(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y);
  logic [7:0] m[2]; 
  function automatic [7:0] f(input [7:0] x); if (x[0]) return x + 1; return x; endfunction
  assign m = '{f(a), f(b)};
  assign y = m[0] ^ m[1];
endmodule
