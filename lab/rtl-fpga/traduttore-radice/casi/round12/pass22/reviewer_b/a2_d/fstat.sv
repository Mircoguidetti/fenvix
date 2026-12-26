module t(input clk, input [7:0] a, input s, output logic [7:0] y,y1,e,e1);
function [7:0] f(input s, input [7:0] x); if (s) f = x; endfunction
function [7:0] g(input s, input [7:0] x); reg [7:0] t; begin if (s) t = x; g = t; end endfunction
reg [7:0] hf=0, hg=0;
always @(posedge clk) begin y <= f(s,a); y1 <= g(s,a); end
always @(posedge clk) begin if (s) begin hf<=a; hg<=a; e<=a; e1<=a; end else begin e<=hf; e1<=hg; end end
endmodule
