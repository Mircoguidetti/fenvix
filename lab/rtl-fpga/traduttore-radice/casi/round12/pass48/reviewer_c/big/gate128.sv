module icg (input logic clk, en, te, output logic gclk); logic l; always_latch if (!clk) l = en | te; assign gclk = clk & l; endmodule
module sync2 #(parameter W = 1, parameter logic [W-1:0] RV = '0) (input logic clk, rst_n, input logic [W-1:0] d, output logic [W-1:0] q); logic [W-1:0] m; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {q, m} <= {2{RV}}; else {q, m} <= {m, d}; endmodule
module afifo #(parameter W = 32, D = 8, A = $clog2(D)) (input logic wclk, rclk, rst_n, wen, ren, input logic [W-1:0] wd, output logic [W-1:0] rd, output logic full, empty, output logic [A:0] lvl);
  logic [W-1:0] mem [D]; logic [A:0] wb, wg, rb, rg, wgs, rgs, wbn, wgn, rbn, rgn;
  function automatic logic [A:0] g2b(input logic [A:0] g); for (int i = 0; i <= A; i++) g2b[i] = ^(g >> i); endfunction
  assign wbn = wb + (A+1)'(wen & ~full), wgn = (wbn >> 1) ^ wbn, rbn = rb + (A+1)'(ren & ~empty), rgn = (rbn >> 1) ^ rbn;
  always_ff @(posedge wclk) if (wen & ~full) mem[wb[A-1:0]] <= wd;
  always_ff @(posedge wclk or negedge rst_n) if (!rst_n) begin wb <= '0; wg <= '0; full <= 1'b0; end else begin wb <= wbn; wg <= wgn; full <= wgn == {~rgs[A:A-1], rgs[A-2:0]}; end
  always_ff @(posedge rclk or negedge rst_n) if (!rst_n) begin rb <= '0; rg <= '0; empty <= 1'b1; rd <= '0; end else begin rb <= rbn; rg <= rgn; empty <= rgn == wgs; if (ren & ~empty) rd <= mem[rb[A-1:0]]; end
  sync2 #(A+1) s1 (.clk(rclk), .rst_n, .d(wg), .q(wgs)); sync2 #(A+1) s2 (.clk(wclk), .rst_n, .d(rg), .q(rgs)); assign lvl = g2b(wgs) - rb;
endmodule
module lane #(parameter W = 16) (input logic gclk, rst_n, input logic signed [W-1:0] a, b, output logic signed [2*W+3:0] acc, input logic clr); always_ff @(posedge gclk or negedge rst_n) if (!rst_n) acc <= '0; else acc <= (clr ? '0 : acc) + a * b; endmodule
module t #(parameter N = 128) (input logic clk, clk2, rst_n, te, wen, ren, clr, input logic [N-1:0] en, input logic [31:0] wd, output logic [31:0] rd, output logic full, empty, output logic [3:0] lvl, output logic signed [N-1:0][35:0] acc, output logic rs);
  logic [N-1:0] g; logic rsn; sync2 #(1) r (.clk, .rst_n, .d(1'b1), .q(rsn)); assign rs = rsn;
  for (genvar i = 0; i < N; i++) begin : l icg u (.clk, .en(en[i]), .te, .gclk(g[i])); lane v (.gclk(g[i]), .rst_n(rsn), .a(rd[15:0]), .b(rd[31:16]), .clr, .acc(acc[i])); end
  afifo f (.wclk(clk2), .rclk(clk), .rst_n, .wen, .ren, .wd, .rd, .full, .empty, .lvl);
endmodule
