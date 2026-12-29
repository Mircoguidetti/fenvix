// memory protection unit: a region [base, base + size) with a permission bit
module t(input clk, input [31:0] adr, base, input [15:0] size, input [1:0] len, input wr, ro, output reg bad); wire [32:0] last = adr + len; wire in = adr >= base && last < {1'b0, base} + size; always @(posedge clk) bad <= !in || wr && ro; endmodule
