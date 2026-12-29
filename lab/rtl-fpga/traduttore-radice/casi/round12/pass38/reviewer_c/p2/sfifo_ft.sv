module sfifo_ft #(parameter type T = struct packed {logic [7:0] id; logic [22:0] d; logic l;}, parameter int DEPTH=6, localparam int A=$clog2(DEPTH))(input logic clk, rst_n, flush, push, pop, input T di, output T dout, output logic full, empty, output logic [A:0] usage);
  T [DEPTH-1:0] mem_q, mem_n; logic [A-1:0] rp_q, rp_n, wp_q, wp_n; logic [A:0] c_q, c_n; logic gate;
  assign usage = c_q; assign full = c_q == DEPTH[A:0]; assign empty = (c_q == 0) & ~push;
  always_comb begin : rw rp_n = rp_q; wp_n = wp_q; c_n = c_q; dout = mem_q[rp_q]; mem_n = mem_q; gate = 1'b1;
    if (push && ~full) begin mem_n[wp_q] = di; gate = 0; if (wp_q == DEPTH[A-1:0]-1) wp_n = '0; else wp_n = wp_q + 1; c_n = c_q + 1; end
    if (pop && ~empty) begin if (rp_q == DEPTH[A-1:0]-1) rp_n = '0; else rp_n = rp_q + 1; c_n = c_q - 1; end
    if (push && pop && ~full && ~empty) c_n = c_q;
    if (c_q == 0 && push) begin dout = di; if (pop) begin c_n = c_q; rp_n = rp_q; wp_n = wp_q; end end end
  always_ff @(posedge clk or negedge rst_n) if (~rst_n) begin rp_q<='0; wp_q<='0; c_q<='0; end else if (flush) begin rp_q<='0; wp_q<='0; c_q<='0; end else begin rp_q<=rp_n; wp_q<=wp_n; c_q<=c_n; end
  always_ff @(posedge clk or negedge rst_n) if (~rst_n) mem_q <= '0; else if (!gate) mem_q <= mem_n;
endmodule
