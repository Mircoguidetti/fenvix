//C clk=2
module b_fifo #(parameter W = 8, D = 5)(input clk, input rst_n, input push, input pop, input [W-1:0] din, output [W-1:0] dout, output full, output empty, output reg [$clog2(D+1)-1:0] cnt);
 reg [W-1:0] mem [D-1:0]; reg [$clog2(D)-1:0] wp, rp; assign full = cnt == D; assign empty = cnt == 0; assign dout = mem[rp]; wire do_w = push & ~full, do_r = pop & ~empty;
 always @(posedge clk or negedge rst_n) if (!rst_n) begin wp <= 0; rp <= 0; cnt <= 0; end else begin if (do_w) begin mem[wp] <= din; wp <= (wp == D-1) ? 0 : wp + 1; end if (do_r) rp <= rp == D-1 ? 0 : rp + 1'b1; cnt <= cnt + do_w - do_r; end endmodule
