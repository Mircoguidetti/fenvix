//# b6
module t(input clk, input [7:0] a, output logic [15:0] o, p); function signed [15:0] f(input signed [7:0] a);  f = a >>> 1; endfunction localparam [15:0] P = f(8'hb5); assign o = f(a); assign p = P; endmodule
