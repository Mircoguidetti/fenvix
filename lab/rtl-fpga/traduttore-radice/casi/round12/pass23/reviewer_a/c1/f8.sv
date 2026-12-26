//# f8
module t(input clk, input [7:0] d, output logic [31:0] o); 
function [31:0] f(input [7:0] n); integer i; begin f = 0; for (i=0;i<n;i=i+1) begin: lp if (i==5) disable lp; f = f + i; end end endfunction
localparam P = f(9); wire [31:0] w; generate if (P == 31) begin assign w = 5; end else begin assign w = 9; end endgenerate assign o = P ^ d ^ (w<<8); endmodule
