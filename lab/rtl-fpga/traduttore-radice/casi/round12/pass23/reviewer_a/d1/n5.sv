//# n5
module t(input clk, input [7:0] d, output logic [31:0] o); 
function automatic void g(input [7:0] n, output [7:0] r); casez (n) 8'b1???????: r = 8; 8'b01??????: r = 7; 8'b001?????: r = 6; default: r = 0; endcase endfunction
function automatic [7:0] f(input [7:0] n); g(n, f); f = f + 1; endfunction
localparam P = f(8'h45); assign o = P ^ d; endmodule
