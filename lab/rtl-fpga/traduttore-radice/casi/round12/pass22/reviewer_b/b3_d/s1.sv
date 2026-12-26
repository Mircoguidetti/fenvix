module t(input clk, input [7:0] a, output logic [7:0] y,y1,y2,y3);
function logic [7:0] f(input [7:0] x); static logic [7:0] n=8'd3; n=n+x; return n; endfunction always_ff @(posedge clk) y<=f(a);
always_ff @(posedge clk) begin static int k=5; k=k+1; y1<=k; end
task tk(input [7:0] x, output [7:0] r); int n=2; n+=x; r=n; endtask always_ff @(posedge clk) tk(a,y2);
always_ff @(posedge clk) begin int k=5; k=k+a; y3<=k; end
endmodule
