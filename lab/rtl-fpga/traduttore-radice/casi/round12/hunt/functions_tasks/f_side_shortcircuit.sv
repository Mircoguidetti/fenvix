module f_side_shortcircuit(input clk, input a, b, input [3:0] d, output logic [3:0] n, output logic o);
  function automatic logic bump(input logic v); n = n + 4'd1; return v; endfunction
  always_ff @(posedge clk) begin if (a && bump(b)) o = 1; else o = 0; if (b || bump(a)) n = n ^ d; o = a ? bump(b) : 1'b0; end
endmodule
