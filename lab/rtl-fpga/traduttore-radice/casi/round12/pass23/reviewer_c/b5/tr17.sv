
module tr17(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic logic [15:0] f(input logic [7:0] q); return {<<{q}}; endfunction assign y=f(a); assign e={a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7],8'h0}; endmodule 
