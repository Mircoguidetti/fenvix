module m(input clk, input [3:0] start = 9, output logic [3:0] q);
  function automatic [3:0] f(input [3:0] x); return x ^ start; endfunction
  logic [3:0] r = f(4'd1);
  always_ff @(posedge clk) r <= r + 1;
  assign q = r;
endmodule
module t(input clk, output [3:0] q);
  m u(.clk(clk), .start(4'd2), .q(q));
endmodule
