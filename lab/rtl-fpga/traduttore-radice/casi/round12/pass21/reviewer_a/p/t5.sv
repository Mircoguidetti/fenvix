
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 function [7:0] f(input [1:0] x, input [7:0] v); case (x) 0:f=v; 1:f=~v; endcase endfunction reg [7:0] q=0,p=0; always @(posedge clk) q<=f(a[1:0],b); always @(posedge clk) case(a[1:0]) 0:p<=b; 1:p<=~b; default: p<=p; endcase assign g=q; assign h=p;
endmodule
