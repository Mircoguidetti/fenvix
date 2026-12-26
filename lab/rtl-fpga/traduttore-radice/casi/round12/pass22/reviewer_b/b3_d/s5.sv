package p; int cnt=4; function void inc(int d); cnt+=d; endfunction endpackage
module t(input clk, input [7:0] a, output logic [7:0] y,y1);
always_ff @(posedge clk) begin p::inc(a); y<=p::cnt; end assign y1=p::cnt;
endmodule
