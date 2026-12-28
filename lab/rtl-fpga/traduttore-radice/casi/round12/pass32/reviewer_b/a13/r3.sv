module s(input clk, input logic [3:0] c[2]='{3,4}, output logic [7:0] q); initial q=c[0]; always_ff @(posedge clk) q<=q+c[1]; endmodule
module r3(input clk, output [7:0] a,b); wire [3:0] m[2]; assign m[0]=7, m[1]=9; s u(clk,m,a); s v(.clk,.q(b)); endmodule
