// t - clk=2
module t(input clk, input [1:0] st, input a,b, output reg [1:0] nx, output reg o, output reg [3:0] l); always @* begin case(st) 0: nx=a?1:0; 1: nx=b?2:1; 2: nx=3; 3: nx=0; endcase o=nx!=st; l=4'b1<<nx; if(nx==2) l=4'hf; end endmodule
