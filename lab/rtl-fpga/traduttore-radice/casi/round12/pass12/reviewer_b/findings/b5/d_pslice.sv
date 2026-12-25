//T d_pslice
module d_pslice(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
logic [7:0][3:0] t; always_ff @(posedge clk) begin t[3:0]<=t[7:4]; t[7:6]<=a; t[i[1:0]+4 +: 2]<=b; end assign y=t[i]; assign z=t[5:2];
endmodule
