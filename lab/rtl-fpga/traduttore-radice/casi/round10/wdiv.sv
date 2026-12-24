module wdiv(input clk, input [7:0] a, output reg [3:0] h, output reg [3:0] t, output reg [3:0] o, output reg [6:0] seg);
 function [6:0] s7(input [3:0] x); case(x) 0: s7=7'h3f; 1: s7=6; 2: s7=7'h5b; 3: s7=7'h4f; 4: s7=7'h66; 5: s7=7'h6d; 6: s7=7'h7d; 7: s7=7; 8: s7=7'h7f; 9: s7=7'h6f; default: s7=0; endcase endfunction always @(posedge clk) begin h <= a/100; t <= (a/10)%10; o <= a%10; seg <= s7(a/10); end
endmodule
