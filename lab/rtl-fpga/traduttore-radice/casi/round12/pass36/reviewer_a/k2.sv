module k2 #(parameter int unsigned DEPTH=6, WIDTH=20, parameter bit FWFT=1)(input logic clk_i, rst_ni, flush_i, push_i, pop_i, input logic [WIDTH-1:0] data_i, output logic [WIDTH-1:0] data_o, output logic full_o, empty_o, output logic [$clog2(DEPTH):0] usage_o);
 localparam int unsigned AW = (DEPTH > 1) ? $clog2(DEPTH) : 1; logic [AW-1:0] rp_n, rp_q, wp_n, wp_q; logic [AW:0] c_n, c_q; logic [DEPTH-1:0][WIDTH-1:0] mem_n, mem_q; logic gate;
 assign usage_o=c_q; assign full_o=(c_q==DEPTH[AW:0]); assign empty_o=(c_q==0)&~(FWFT&push_i);
 always_comb begin rp_n=rp_q; wp_n=wp_q; c_n=c_q; data_o=mem_q[rp_q]; mem_n=mem_q; gate=1; if (push_i&&~full_o) begin mem_n[wp_q]=data_i; gate=0; if (wp_q==DEPTH[AW-1:0]-1) wp_n='0; else wp_n=wp_q+1; c_n=c_q+1; end
  if (pop_i&&~empty_o) begin if (rp_n==DEPTH[AW-1:0]-1) rp_n='0; else rp_n=rp_q+1; c_n=c_q-1; end if (push_i&&pop_i&&~full_o&&~empty_o) c_n=c_q;
  if (FWFT&&c_q==0&&push_i) begin data_o=data_i; if (pop_i) begin c_n=c_q; rp_n=rp_q; wp_n=wp_q; end end end
 always_ff @(posedge clk_i or negedge rst_ni) if (~rst_ni) begin rp_q<='0; wp_q<='0; c_q<='0; end else if (flush_i) begin rp_q<='0; wp_q<='0; c_q<='0; end else begin rp_q<=rp_n; wp_q<=wp_n; c_q<=c_n; end
 always_ff @(posedge clk_i or negedge rst_ni) if (~rst_ni) mem_q<='0; else if (!gate) mem_q<=mem_n; endmodule
