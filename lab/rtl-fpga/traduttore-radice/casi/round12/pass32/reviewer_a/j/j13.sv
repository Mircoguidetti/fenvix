// j13 tag memory
module t(input clk, input [31:0] adr, input we, output reg hit); reg [20:0] tag [0:63]; reg [63:0] v; always_ff @(posedge clk) begin if (we) begin tag[adr[10:5]] <= adr[31:11]; v[adr[10:5]] <= 1; end hit <= v[adr[10:5]] && tag[adr[10:5]] == adr[31:11]; end endmodule
