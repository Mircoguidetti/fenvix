module t(input [7:0] a, output [15:0] y);
  function automatic logic [15:0] f(input logic [7:0] u, input logic signed [7:0] s); return u + s ** 2; endfunction
  localparam logic [15:0] K = f(1, -3);     // u has no sign: 1 + 253 * 253 = 64010
  assign y = a ^ K;
endmodule
