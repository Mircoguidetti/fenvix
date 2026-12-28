typedef struct packed {logic [3:0] a,b;} t; module s(input clk, input t c='{1,2}, output logic [7:0] q); logic [3:0] z=c.b; initial q=c.a; always_ff @(posedge clk) q<=q+z; endmodule
module r2(input clk, output [7:0] a,b); s u(clk,t'(8'h55),a); s v(.clk,.q(b)); endmodule
