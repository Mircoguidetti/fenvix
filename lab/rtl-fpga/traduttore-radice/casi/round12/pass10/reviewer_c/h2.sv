module h2(input clk, rst_n, input [7:0] a, b, input [63:0] c, input [95:0] wd, output logic [7:0] y, output logic [95:0] q);
 int cnt; logic [7:0] m [4]; time tt;
 initial begin cnt = 0; $display("start %f", 2.0); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin y <= 0; q <= 0; end else begin y <= a + b; q <= wd + {32'd0, c}; end
 always @(posedge clk) begin m[a[1:0]] <= b; cnt = cnt + 1; if (y == 8'hff) $display("%0t %m %d %p", $time, y, m[0]); if (cnt > 5) $write("%0d %b", $signed(y), q); if (wd > {32'd0, c}) $display("%h", wd - q); end
 always @(posedge clk) begin tt = $time; if (tt > 10 && $realtime > 5.0) $display("%g", $itor(a) * 0.5); $display("%s", a[0] ? "yes" : "no"); end
 assert property (@(posedge clk) disable iff (!rst_n) a == 0 |-> ##0 (b >= 0)) else $error("x %0d", a);
 cover property (@(posedge clk) a == b);
endmodule
