//# f7
module t(input clk, input [7:0] d, output logic [31:0] o); 
function automatic [31:0] f(input [7:0] n); case (n[1:0]) 2'b00: f = 1; 2'b01, 2'b11: begin f = 2; f = f + n; end default: f = 9; endcase f = f | (&n[7:6] ? 32'hf000 : {n, {3{n[1:0]}}, 4'(n)}) ; endfunction
localparam P = f(8'hc1), Q = f(8'h36); assign o = {P[15:0],Q[15:0]} ^ d; endmodule
