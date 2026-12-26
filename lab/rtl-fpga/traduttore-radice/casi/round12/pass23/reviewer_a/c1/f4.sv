//# f4
module t(input clk, input [7:0] d, output logic [63:0] o); 
function automatic [63:0] f(input [63:0] n); f = n; for (int i = 0; i < 20; i++) begin f = f ^ (f << 13); f = f ^ (f >> 7); f = f * 64'd6364136223846793005 + 1; f = f / 3; f = f % 64'h7fffffffffff; end endfunction
localparam [63:0] P = f(64'hdeadbeef12345678); assign o = P ^ d; endmodule
