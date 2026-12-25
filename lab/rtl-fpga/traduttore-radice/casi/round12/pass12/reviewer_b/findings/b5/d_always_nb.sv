//T d_always_nb
module d_always_nb(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
reg [7:0] r; always @(posedge clk) begin r = a; r = r + b; if (s) r[3:0] = r[7:4]; end assign y=r, z=0;
endmodule
