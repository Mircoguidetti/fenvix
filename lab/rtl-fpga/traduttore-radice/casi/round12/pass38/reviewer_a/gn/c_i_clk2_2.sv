//C ca=4@0,cb=4@1,cc=4@1
module gtc_i_clk2_2(input c, input e, output logic g); logic q; always_latch if (!c) q = e; assign g = c & q; endmodule
module ltc_i_clk2_2(input c, input [1:0] e, output logic [1:0] g); always @(*) if (c) g = e; endmodule
module dvc_i_clk2_2(input c, input r, output logic g); always_ff @(posedge c or posedge r) if (r) g <= 0; else g <= ~g; endmodule
module c_i_clk2_2(input ca, cb, cc, f, input [7:0] a, output logic [7:0] o, p, output logic q);
wire w0 = a[0] ? cb : ca;
logic [1:0] z1; always_latch if (w0) z1[a[1]] = cb; wire w1 = ^z1;
always_ff @(negedge ca iff cb) o <= o + 1;
always_latch if (w1) p = o ^ a;
always_ff @(posedge w1) q <= w0;
endmodule
