module q13(input clk, input [4:0] b, output reg [7:0] y);
 typedef struct packed {logic [2:0] a;
 logic [1:0] c;} S;
 function S g(input [4:0] b);
 begin g.a=b[2:0];
 g.c=b[4:3];
 end endfunction S s;
 always @(posedge clk) begin s = g(b);
 y <= s;
 end endmodule
