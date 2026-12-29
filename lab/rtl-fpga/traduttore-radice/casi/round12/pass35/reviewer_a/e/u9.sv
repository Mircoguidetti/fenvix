module t(input clk, input [3:0] a, output reg [3:0] y); logic [3:0] q[$]; always @(posedge clk) begin q.push_back(a); if(q.size()>2) y<=q.pop_front(); end endmodule
