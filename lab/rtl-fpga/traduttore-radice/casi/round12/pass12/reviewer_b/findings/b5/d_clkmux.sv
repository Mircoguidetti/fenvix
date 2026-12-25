//T d_clkmux
module d_clkmux(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
wire g=s?clk:rst_n; logic q; always_ff @(posedge g) q<=a[0]; assign y={7'b0,q}, z=0;
endmodule
