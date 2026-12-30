// rob rst_n clk=2
module rob #(parameter int D=16, parameter int W=32, IW=$clog2(D)) (input logic clk, rst_n, flush, input logic al_v, output logic al_r, output logic [IW-1:0] al_id, input logic [1:0] wb_v, input logic [1:0][IW-1:0] wb_id, input logic [1:0][W-1:0] wb_d, input logic [1:0] wb_e, output logic rt_v, input logic rt_r, output logic [W-1:0] rt_d, output logic rt_e, output logic [IW:0] occ);
 typedef struct packed {logic valid, done, err; logic [W-1:0] data;} ent_t;
 ent_t [D-1:0] e; logic [IW:0] h, t;
 assign occ = t - h; assign al_r = occ != D; assign al_id = t[IW-1:0]; assign rt_v = e[h[IW-1:0]].valid & e[h[IW-1:0]].done; assign {rt_e, rt_d} = {e[h[IW-1:0]].err, e[h[IW-1:0]].data};
 always_ff @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin h <= '0; t <= '0; for (int i=0;i<D;i++) begin e[i].valid <= 1'b0; e[i].done <= 1'b0; e[i].err <= 1'b0; end end
  else if (flush) begin h <= '0; t <= '0; for (int i=0;i<D;i++) e[i].valid <= 1'b0; end
  else begin
   if (al_v && al_r) begin e[t[IW-1:0]].valid <= 1'b1; e[t[IW-1:0]].done <= 1'b0; t <= t + 1'b1; end
   for (int p=0;p<2;p++) if (wb_v[p] && e[wb_id[p]].valid) begin e[wb_id[p]].done <= 1'b1; e[wb_id[p]].data <= wb_d[p]; e[wb_id[p]].err <= wb_e[p]; end
   if (rt_v && rt_r) begin e[h[IW-1:0]].valid <= 1'b0; h <= h + 1'b1; end
  end
 end
endmodule
