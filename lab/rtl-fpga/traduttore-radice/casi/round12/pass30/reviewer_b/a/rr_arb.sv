// t - clk=2
module t #(parameter N=6)(input clk, rst, input [N-1:0] req, output reg [N-1:0] gnt, output reg [$clog2(N)-1:0] idx, output busy);
 reg [N-1:0] mask; wire [N-1:0] mreq = req & mask; wire [N-1:0] mg = mreq & (~mreq + 1'b1), ug = req & (~req+1'b1); wire [N-1:0] g = |mreq ? mg : ug;
 integer k; always @(posedge clk) begin if (rst) begin mask <= {N{1'b1}}; gnt<=0; idx<=0; end else begin gnt <= g; if (|g) mask <= ~((g-1)|g); for (k=0;k<N;k=k+1) if (g[k]) idx <= k; end end
 assign busy = |gnt;
endmodule
