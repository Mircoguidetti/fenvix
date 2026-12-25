module t(input clk, input rst_n, input [7:0] d, input we, input [1:0] ad, output reg [31:0] q, output reg irq);
 reg [31:0] r; reg [31:0] rd; always @(posedge clk or negedge rst_n) if (!rst_n) r <= 32'hdead_beef; else if (we) r[ad*8 +: 8] <= d;
 always @* begin rd = 0; rd[7:0] = r[ad*8 +: 8]; if (ad == 2) rd[31:16] = r[31:16]; end
 always @(posedge clk or negedge rst_n) if (!rst_n) {q,irq} <= 0; else begin q <= rd; irq <= &r[7:0] | ^rd; end endmodule
