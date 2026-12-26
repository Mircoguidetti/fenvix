//# b6
module t(input clk, input [7:0] d, output logic [31:0] o); function [31:0] f(input signed [31:0] a); begin f = (a * 64'sd3) >>> 4; end endfunction localparam [31:0] P = f(-75); assign o = P ^ d; endmodule
