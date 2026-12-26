//# r5
module t(input clk, input [7:0] d, output logic [31:0] o); 
function automatic integer f(input real x); f = 0; for (real y = x; y > 1.0; y = y / 2.0) f = f + 1; endfunction localparam P = f(1000.0); assign o = P ^ d; endmodule
