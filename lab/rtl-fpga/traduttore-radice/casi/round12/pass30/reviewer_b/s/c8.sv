// t - clk=2
module t(input clk, input [2:0] s, input [7:0] d, output reg [7:0] o, output reg v); always @* begin v=1; case(s) 0:o=d; 1:o=~d; 2:o=d<<1; 3:o=d>>1; 4:o={d[6:0],d[7]}; default: begin o=0; v=0; end endcase o=v?o:8'hee; end endmodule
