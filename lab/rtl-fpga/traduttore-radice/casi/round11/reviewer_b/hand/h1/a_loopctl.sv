//C clk=2
module a_loopctl(input clk, input [15:0] d, output reg [4:0] first, output reg [4:0] cnt, output reg [15:0] w);
 integer i; always @(posedge clk) begin : blk first <= 16; for (i = 0; i < 16; i = i + 1) if (d[i]) begin first <= i; disable blk; end end
 always_comb begin cnt = 0; for (int j = 0; j < 16; j++) begin if (d[j]) continue; if (cnt == 7) break; cnt++; end end
 always_comb begin automatic int j = 0; w = d; while (w[0] == 0 && j < 16) begin w = w >> 1; j++; end end
endmodule
