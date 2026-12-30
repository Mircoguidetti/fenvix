module banks(input clk, rst_n, input [3-1:0] rq, input [3-1:0] we, input [3-1:0][5:0] a, input [3-1:0][63:0] d, input [3-1:0][7:0] be, output logic [3-1:0] ak, output logic [3-1:0][63:0] q);
for (genvar b=0;b<3;b++) begin : g logic [63:0] m [64]; logic l, g; logic [1:0] s, sn; always_latch if (!clk) l = rq[b] | s!=0; assign g = clk & l;
 always_comb begin sn=s; ak[b]=0; case (s) 0: if (rq[b]) sn = we[b] ? 2 : 1; 1: sn=2; 2: begin ak[b]=1; sn=0; end default: sn=0; endcase end
 always_ff @(posedge g or negedge rst_n) if (!rst_n) s<=0; else s<=sn;
 always_ff @(posedge g) begin if (rq[b] && we[b]) for (int i=0;i<8;i++) if (be[b][i]) m[a[b]][8*i+:8] <= d[b][8*i+:8]; q[b] <= m[a[b]]; end end
endmodule
