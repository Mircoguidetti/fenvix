module t #(parameter D=8, W=16)(input logic clk, rst_n, push, pop, flush, input logic [W-1:0] di, output logic [W-1:0] dq, output logic full, empty, almost, output logic [3:0] lvl);
 localparam A=$clog2(D);
 logic [A:0] wp, rp; logic [W-1:0] mem [D]; logic [W-1:0] oreg; logic ov;
 assign lvl = 4'(wp-rp); assign full = lvl==D; assign almost = lvl>=D-2; wire raw_e = wp==rp; assign empty = !ov; assign dq = oreg;
 wire do_push = push && !full; wire do_pop = !raw_e && (!ov || pop);
 always_ff @(posedge clk) if (do_push) mem[wp[A-1:0]] <= di;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp<=0; rp<=0; ov<=0; oreg<=0; end else if (flush) begin wp<=0; rp<=0; ov<=0; end else begin
  if (do_push) wp <= wp+1; if (do_pop) begin rp <= rp+1; oreg <= mem[rp[A-1:0]]; ov <= 1; end else if (pop) ov <= 0; end
endmodule
