module n6(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y);
  logic [7:0] m[2]; 
  function automatic [7:0] sat(input [7:0] x); if (x > 8'd200) sat = 8'd200; else if (x < 8'd10) sat = 8'd10; else sat = x; endfunction
  always_ff @(posedge clk) m <= '{sat(a), sat(b)};
  assign y = m[0] ^ m[1];
endmodule
