module q04(input clk, input [3:0] a, input [15:0] addr, input [31:0] wd, input wr, output reg [31:0] rd, output irq);
 localparam CTRL=8'h00, STAT=8'h04, CMP=8'h08; reg [31:0] ctrl, cmp, cnt; reg pend;
 always @(posedge clk) begin cnt <= ctrl[0] ? cnt + 1 : cnt; if (cnt == cmp && ctrl[0]) begin pend <= 1; if (ctrl[1]) cnt <= 0; end
  if (wr) case (addr[7:0]) CTRL: ctrl <= wd; STAT: pend <= pend & ~wd[0]; CMP: cmp <= wd; 8'h0c: cnt <= wd; default: ; endcase end
 always @* begin rd = 32'hx; casez (addr[7:0]) CTRL: rd = ctrl; STAT: rd = {31'b0, pend}; CMP: rd = cmp; 8'b0000_11??: rd = cnt; endcase end assign irq = pend & ctrl[2]; endmodule