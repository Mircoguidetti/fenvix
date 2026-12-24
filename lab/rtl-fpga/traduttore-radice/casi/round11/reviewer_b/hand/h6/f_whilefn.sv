//C clk=2
module f_whilefn(input clk, input [15:0] x, output reg [7:0] r); function automatic [7:0] isqrt(input [15:0] v); logic [15:0] op, res, one; op = v; res = 0; one = 16'h4000; for (int k = 0; k < 8; k++) begin if (op >= res + one) begin op -= res + one; res = (res >> 1) + one; end else res >>= 1; one >>= 2; end return res[7:0]; endfunction always @(posedge clk) r <= isqrt(x); endmodule
