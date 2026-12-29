`define FF(q,d,r) always_ff @(posedge clk_i or negedge rst_ni) if (!rst_ni) q<=r; else q<=d;
module s1 #(parameter int unsigned DEPTH=5, parameter bit FALL=1'b1, parameter type T=logic [7:0], parameter NAME="fifo", localparam int unsigned AW=(DEPTH>1)?$clog2(DEPTH):1)(input logic clk_i,rst_ni,flush_i,testmode_i, output logic full_o,empty_o, output logic [AW:0] usage_o, input T data_i, input logic push_i, output T data_o, input logic pop_i);
 logic [AW-1:0] rp_n,rp_q,wp_n,wp_q; logic [AW:0] c_n,c_q; T [DEPTH-1:0] mem_n,mem_q; logic gate; assign usage_o=c_q; assign full_o=c_q==DEPTH[AW:0]; assign empty_o=(c_q==0)&~(FALL&push_i);
 always_comb begin : rw rp_n=rp_q; wp_n=wp_q; c_n=c_q; data_o=mem_q[rp_q]; mem_n=mem_q; gate=1'b1;
  if (push_i&&~full_o) begin mem_n[wp_q]=data_i; gate=0; if (wp_q==DEPTH[AW-1:0]-1) wp_n='0; else wp_n=wp_q+1; c_n=c_q+1; end
  if (pop_i&&~empty_o) begin if (rp_n==DEPTH[AW-1:0]-1) rp_n='0; else rp_n=rp_q+1; c_n=c_q-1; end
  if (push_i&&pop_i&&~full_o&&~empty_o) c_n=c_q;
  if (FALL&&(c_q==0)&&push_i) begin data_o=data_i; if (pop_i) begin c_n=c_q; rp_n=rp_q; wp_n=wp_q; end end end
 always_ff @(posedge clk_i or negedge rst_ni) if(~rst_ni) begin rp_q<='0; wp_q<='0; c_q<='0; end else if (flush_i) begin rp_q<='0; wp_q<='0; c_q<='0; end else begin rp_q<=rp_n; wp_q<=wp_n; c_q<=c_n; end
 always_ff @(posedge clk_i or negedge rst_ni) if(~rst_ni) mem_q<='0; else if (!gate) mem_q<=mem_n;
`ifndef SYNTHESIS
 initial begin assert (DEPTH>0) else $error("DEPTH %s",NAME); end
 full_write: assert property(@(posedge clk_i) disable iff(~rst_ni) (full_o|->~push_i)) else $display("push on full"); a2: assert property(@(posedge clk_i) disable iff(!rst_ni) push_i&&!full_o |=> c_q!=0 || $past(pop_i)) else $warning("x");
 cover property(@(posedge clk_i) full_o ##1 empty_o);
`endif
endmodule
