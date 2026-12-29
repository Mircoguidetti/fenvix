// lane permute with 2D variable part selects, slide up and down, compress in place
module q02 #(parameter int L=8) (input logic clk, input logic [L-1:0][3:0][7:0] a, input logic [L-1:0][4:0] ix, input logic [4:0] off, input logic [1:0] op, input logic [L*4-1:0] m, output logic [L-1:0][3:0][7:0] y); logic [L*4-1:0][7:0] f, r; assign f=a;
 always_comb begin r='0; unique case (op) 2'd0: for (int i=0;i<L;i++) for (int b=0;b<4;b++) r[4*i+b]=f[{ix[i][4:2], ix[i][1:0]^2'(b)}]; 2'd1: for (int i=0;i<4*L;i++) if (i>=off) r[i]=f[i-off]; 2'd2: for (int i=0;i<4*L;i++) if (i+off<4*L) r[i]=f[i+off]; 2'd3: begin int n; n=0; for (int i=0;i<4*L;i++) if (m[i]) begin r[n]=f[i]; n++; end end endcase end
 always_ff @(posedge clk) for (int i=0;i<L;i++) y[i][off[1:0] +: 1] <= r[4*i +: 4][off[3:2]]; endmodule
