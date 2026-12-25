module oa9(input clk, rst, input [31:0] addr, wdata, input [3:0] wstrb, input valid, output reg ready, output reg [31:0] rdata, output [7:0] leds, output irq);
 reg [31:0] ctrl, cmp, count; reg [31:0] ram [0:63]; wire sel_ram = addr[31:28] == 0; integer b;
 always @(posedge clk) begin ready <= valid & ~ready; count <= count + ctrl[0]; if (rst) begin ctrl <= 0; cmp <= 32'hffffffff; count <= 0; end else if (valid && !ready) begin if (sel_ram) begin for (b = 0; b < 4; b = b + 1) if (wstrb[b]) ram[addr[7:2]][8*b +: 8] <= wdata[8*b +: 8]; rdata <= ram[addr[7:2]]; end else case (addr[3:2]) 0: begin rdata <= ctrl; if (&wstrb) ctrl <= wdata; end 1: begin rdata <= cmp; if (&wstrb) cmp <= wdata; end 2: begin rdata <= count; if (|wstrb) count <= wdata; end default: rdata <= 32'hdeadbeef; endcase end end
 assign leds = ctrl[15:8]; assign irq = ctrl[1] && count >= cmp;
endmodule
