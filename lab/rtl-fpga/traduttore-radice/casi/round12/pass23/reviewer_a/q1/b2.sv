//# b2
module t(input clk, input [7:0] d, output logic [31:0] o); function automatic [31:0] f(input [7:0] a); logic signed [7:0] b; b = a; return 32'(b >>> 1); endfunction localparam [31:0] P = f(8'hb5); assign o = P ^ d; endmodule
