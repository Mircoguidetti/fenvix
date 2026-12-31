module t(input logic clk, rst_n, start, input logic [7:0] nx, ny, input logic signed [15:0] sx, sy, input logic [31:0] base, input logic rdy, output logic vld, last, output logic [31:0] addr, output logic busy, output logic [15:0] beats);
 typedef enum {IDLE, RUN, DRAIN, DONE} s_e; s_e s, n; logic [7:0] x, y; logic [31:0] row; logic adv; 
 always_comb begin n = s; unique case (s) IDLE: if (start) n = nx == 0 || ny == 0 ? DONE : RUN; RUN: if (adv && x == nx - 1 && y == ny - 1) n = DRAIN; DRAIN: if (!vld || rdy) n = DONE; DONE: n = IDLE; endcase end
 assign adv = s == RUN && (!vld || rdy), busy = s != IDLE;
 always_ff @(posedge clk, negedge rst_n) if (!rst_n) begin s <= IDLE; {x, y, row, vld, last, addr, beats} <= '0; end else begin s <= n; if (vld & rdy) begin vld <= 0; beats <= beats + 1; end if (s == IDLE && start) begin x <= 0; y <= 0; row <= base; end if (adv) begin vld <= 1; addr <= row + 32'($signed({1'b0, x}) * sx); last <= x == nx - 1 && y == ny - 1; if (x == nx - 1) begin x <= 0; y <= y + 1; row <= $signed(row) + sy; end else x <= x + 1; end end
endmodule
