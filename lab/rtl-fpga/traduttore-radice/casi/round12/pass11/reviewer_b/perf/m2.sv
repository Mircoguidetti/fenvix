// top=t
module t(input clk, input we, input [15:0] wa, ra, input [63:0] d, input [7:0] be, output logic [63:0] q); (* ram_style="block" *) logic [63:0] m[65536]; always_ff @(posedge clk) begin for (int i=0;i<8;i++) if (we&be[i]) m[wa][8*i+:8]<=d[8*i+:8]; q<=m[ra]; end endmodule
