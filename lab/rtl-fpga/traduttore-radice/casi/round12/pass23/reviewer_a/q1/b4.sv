//# b4
module t(input clk, input [7:0] d, output logic [63:0] o); function automatic [63:0] f(input [7:0] a); longint l; l = $signed(a); return l >>> 9; endfunction localparam [63:0] P = f(8'hb5); assign o = P ^ d; endmodule
