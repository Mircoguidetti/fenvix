module s04(input clk, input rst, input [15:0] req, input [15:0][31:0] din, output reg [15:0] gnt, output reg [31:0] dout, output reg [3:0] ptr);
 reg [15:0] g; reg [31:0] dd; integer i, k; reg f;
 always @* begin g = 0; dd = 0; f = 0; for (i=0;i<16;i=i+1) begin k = (ptr + i) % 16; if (!f && req[k]) begin g[k] = 1; dd = din[k]; f = 1; end end end
 always @(posedge clk) if (rst) begin ptr <= 0; gnt <= 0; end else begin gnt <= g; dout <= dd; if (f) ptr <= ptr + 1; end endmodule