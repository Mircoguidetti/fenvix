//T d_esc
module d_esc(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
logic [7:0] \a+b , \t.u[0] ; assign \a+b =a+b; always_ff @(posedge clk) \t.u[0] <=\a+b ; assign y=\t.u[0] ; assign z=\a+b ;
endmodule
