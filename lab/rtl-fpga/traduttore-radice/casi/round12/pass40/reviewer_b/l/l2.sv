// ready chain through an array of structs with a combinational path both ways, 6 stages, half buffers
module l2 #(parameter N=6)(input clk, rst_n, input v, input [7:0] d, output r, output vo, output [7:0] q, input ro, output [3:0] occ);
 typedef struct packed {logic v; logic r; logic [7:0] d;} h_t; h_t [N:0] h; logic [N-1:0] f; logic [N-1:0][7:0] b;
 assign h[0].v=v; assign h[0].d=d; assign r=h[0].r; assign vo=h[N].v; assign q=h[N].d; assign h[N].r=ro;
 for (genvar i=0;i<N;i++) begin if (i%2) begin assign h[i].r=~f[i]|h[i+1].r; assign h[i+1].v=f[i]; assign h[i+1].d=b[i]; always_ff @(posedge clk or negedge rst_n) if(!rst_n) f[i]<=0; else if (h[i].r) begin f[i]<=h[i].v; if (h[i].v) b[i]<=h[i].d; end end
  else begin assign h[i].r=~f[i]; assign h[i+1].v=f[i]|h[i].v; assign h[i+1].d=f[i]?b[i]:h[i].d; always_ff @(posedge clk or negedge rst_n) if(!rst_n) f[i]<=0; else if (f[i]) f[i]<=~h[i+1].r; else if (h[i].v&~h[i+1].r) begin f[i]<=1; b[i]<=h[i].d; end end end
 assign occ=$countones(f);
endmodule
