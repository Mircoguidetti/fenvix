//T d_bindm
module d_bindm(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
sub u(clk,a,y); assign z=0; endmodule module sub(input clk,input [7:0] a,output logic [7:0] y); always_ff @(posedge clk) y<=a; endmodule module chk(input clk,input [7:0] a); logic [7:0] n; always_ff @(posedge clk) n<=n+a; endmodule bind sub chk c(.clk,.a); module dd;
endmodule
