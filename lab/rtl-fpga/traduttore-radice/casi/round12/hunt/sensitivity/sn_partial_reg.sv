module sn_partial_reg(input clk, input [7:0] a, b, output logic [7:0] y);
  logic [7:0] x [0:3]; logic [7:0] r; always_ff @(posedge clk) r <= b; always @* begin x[0] = a; x[2] = x[1] + 1; y = x[0] ^ x[2] ^ x[3]; end always @* begin x[1] = r + a; x[3] = r - 1; end
endmodule
