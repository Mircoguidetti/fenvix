module tb;
  logic clk = 0; enp_pkg::b_t d = enp_pkg::C, q, cb; logic signed [7:0] s; enp_pkg::l_t cl;
  enp #(.INIT(enp_pkg::B)) dut(.clk(clk), .d(d), .q(q), .s(s), .cb(cb), .cl(cl));
  initial begin
    repeat (2) begin #5 clk = 1; #5 clk = 0; end
    $display("tb_enp: q %s s %0d INIT %p OFF %0d neg %b", q.name(), s, dut.INIT, dut.OFF, dut.OFF < 0); $finish;
  end
endmodule
