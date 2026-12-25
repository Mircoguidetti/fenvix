module u02c(input clk, input [7:0] v); int bad = 0; always_ff @(posedge clk) if (v == 8'hff) begin bad <= bad + 1; $display("bad %0d", bad); end final $display("end %0d", bad); endmodule
module u02(input clk, rst_n, input [7:0] a, output logic [7:0] q, output logic par);
 always_ff @(posedge clk, negedge rst_n) if (!rst_n) q <= 8'h01; else q <= {q[6:0], q[7] ^ q[5] ^ a[0]}; assign par = ^q;
 a1: assert property (@(posedge clk) disable iff (!rst_n) q != 0) else $error("zero"); initial $display("start");
endmodule
bind u02 u02c chk(.clk(clk), .v(q));
