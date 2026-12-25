module sn_partial_cond(input clk, input c, input [7:0] a, b, output logic [7:0] y);
  logic [7:0] x [0:1]; logic [7:0] r; always_ff @(posedge clk) r <= r + b; always @* begin if (c) x[0] = a; else x[0] = 3; y = x[1] - x[0]; end always @* begin x[1] = c ? r : b; end
endmodule
