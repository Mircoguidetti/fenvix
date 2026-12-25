module s2(input clk, rst, input [3:0] k, output logic [3:0] a, b, c, d, output logic e); // mix = and <= in one block, different regs; integer counters; tasks with <=
 integer cnt; task bump(input integer n); begin cnt = cnt + n; end endtask task setq(input [3:0] x); a <= x; endtask always @(posedge clk) begin if (rst) begin cnt = 0; setq(0); end else begin bump(k); if (cnt > 100) cnt = 0; setq(cnt[3:0]); end b <= a; end
 always @(posedge clk) begin c = k; c = c + 1; d <= c; e <= ^c; end endmodule
