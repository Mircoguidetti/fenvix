module t(input clk, input [3:0] a, output logic [7:0] g, h);
  function automatic [7:0] f(input [3:0] x);
    f = x == 0 ? 71 : x + 3;
  endfunction
  always_ff @(posedge clk) g <= $past(f(a));
  logic [7:0] r; always_ff @(posedge clk) begin r <= f(a); h <= r; end
endmodule
