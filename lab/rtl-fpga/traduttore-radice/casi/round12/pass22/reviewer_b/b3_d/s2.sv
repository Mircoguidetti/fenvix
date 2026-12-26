module t(input clk, input [7:0] a, output logic [7:0] y,y1);
function automatic logic [7:0] f(input [7:0] x); logic [7:0] n=8'd3; static logic [7:0] m=1; n=n+x; m=m^n; return n+m; endfunction always_ff @(posedge clk) y<=f(a); always_ff @(posedge clk) y1<=f(a+1);
endmodule
