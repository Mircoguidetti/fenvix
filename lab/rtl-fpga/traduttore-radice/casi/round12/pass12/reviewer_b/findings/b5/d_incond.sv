//T d_incond
module d_incond(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
always_comb begin y=0; if (a inside {[8'h10:8'h20],8'h7f,[8'hf0:$]}) y=1; if (b ==? 8'b1??0_01??) y|=2; if (b !=? 8'b1??0_01??) y|=4; end assign z=0;
endmodule
