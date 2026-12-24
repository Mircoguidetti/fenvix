module h2(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] m[2]; logic [7:0] g;
  function automatic [7:0] f(input [7:0] x); g = g + x; f = g ^ 8'h55; endfunction
  always_ff @(posedge clk) begin m <= '{g + f(a), g - f(g)}; end
  assign y = m[0], z = m[1];
endmodule
