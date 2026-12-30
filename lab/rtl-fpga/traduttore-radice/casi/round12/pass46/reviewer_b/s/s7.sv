// histogram with read-modify-write forwarding + two bank ping-pong + parity generate, arrays of arrays
module s7 #(B=16, W=12) (input logic clk, rst, input logic v, input logic [$clog2(B)-1:0] x, input logic flip, input logic [$clog2(B)-1:0] ra, output logic [W-1:0] rd, output logic par);
 logic [W-1:0] m [2][B]; logic bank; logic [$clog2(B)-1:0] x1; logic v1; logic [W-1:0] o, n; logic b1; logic [B-1:0] clr;
 always_ff @(posedge clk) if (rst) begin bank <= 0; clr <= '1; v1 <= 0; end else begin if (flip) begin bank <= ~bank; clr <= '1; end else if (v) clr[x] <= 0; v1 <= v & ~flip; end
 always_ff @(posedge clk) begin x1 <= x; b1 <= bank; if (v1 && x1 == x && b1 == bank) o <= n; else o <= clr[x] ? '0 : m[bank][x]; if (v1) m[b1][x1] <= n; rd <= m[~bank][ra]; end
 assign n = &o ? o : o + 1'b1; assign par = ^rd;
endmodule
