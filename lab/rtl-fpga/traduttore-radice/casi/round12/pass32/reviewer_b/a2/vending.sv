module vending(input clk,rst, input [1:0] coin, input sel, output reg [7:0] seg [0:1], output reg disp); parameter C5=1,C10=2,C25=3; reg [6:0] t; wire [3:0] tens=t/10, ones=t%10;
 function [7:0] s7; input [3:0] x; begin case(x) 0:s7=8'h3f;1:s7=8'h06;2:s7=8'h5b;3:s7=8'h4f;4:s7=8'h66;5:s7=8'h6d;6:s7=8'h7d;7:s7=8'h07;8:s7=8'h7f;9:s7=8'h6f; default:s7=8'h40; endcase end endfunction
 always @(posedge clk) if(rst) begin t<=0; disp<=0; end else begin disp<=0; case(coin) C5:t<=t+5; C10:t<=t+10; C25:t<=t+25; default: if(sel&&t>=65) begin t<=t-65; disp<=1; end endcase end
 always @* begin seg[0]=s7(ones); seg[1]=s7(tens); end
endmodule
