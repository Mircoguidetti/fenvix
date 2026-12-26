//# b4
module t(input clk, input [7:0] a, output logic [31:0] o, p); function automatic logic signed [31:0] f(input signed [7:0] a);  return 32'(a >>> 1); endfunction localparam [31:0] P = f(8'hb5); assign o = f(a); assign p = P; endmodule
