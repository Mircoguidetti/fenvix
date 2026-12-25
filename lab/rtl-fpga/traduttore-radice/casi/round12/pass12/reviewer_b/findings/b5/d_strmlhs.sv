//T d_strmlhs
module d_strmlhs(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
always_comb begin {<<4{y}}=a; {<<8{z}}={a,b}; end
endmodule
