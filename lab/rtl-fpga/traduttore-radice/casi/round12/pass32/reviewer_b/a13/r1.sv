module s(input clk, input logic [7:0] c=8'h9, output logic [7:0] q); initial q=c; always_ff @(posedge clk) q<=q+c; endmodule
module r1(input clk, output [7:0] a,b,d); localparam K=8'h33; s u(clk,K,a); s v(.clk,.q(b)); logic [7:0] m[2]='{8'h1,8'h2}; s w(clk,m[1],d); endmodule
