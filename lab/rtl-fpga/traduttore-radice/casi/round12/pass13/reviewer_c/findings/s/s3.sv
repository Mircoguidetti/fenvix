module s3(input clk, input [3:0] a, b, output logic [3:0] y, z);
  function automatic [3:0] g(input [3:0] x); return x + b; endfunction
  function automatic [3:0] f(input [3:0] x); return g(x) + 1; endfunction
  always @(*) y = f(a);
  always @(*) begin : blk z = a; if (g(a) > 3) z = 0; end
endmodule
