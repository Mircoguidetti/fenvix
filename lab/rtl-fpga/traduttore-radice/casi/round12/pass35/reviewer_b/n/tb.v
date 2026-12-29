module tb; reg clk = 0, we = 0; reg [1:0] i = 2; wire [3:0] n2_, n4_, n5_, n1_; n1 a(clk, we, 1'b0, n1_); n2 b(clk, we, i, n2_); n4 c(clk, we, i, n4_); n5 d(clk, we, i, n5_);
initial begin b.n = 0; a.n = 0; c.n = 0; d.n = 0; #1 we = 1; repeat (5) begin #1 clk = 1; #1 clk = 0; end $display("after 5 clocks with we=1: n1=%0d n2=%0d n4=%0d n5=%0d", n1_, n2_, n4_, n5_); end endmodule
