module t(input logic clk, rst_n, input logic [7:0] d, input logic v, r, output logic [7:0] q, output logic vo, ro);
 typedef struct packed {logic [7:0] d; logic l;} b_t; b_t st [0:4]; logic [4:0] vld; logic [4:0] rdy;
 assign st[0].d = d; assign st[0].l = ^d; assign vld[0]=v; assign rdy[4]=r; assign ro=rdy[0]; assign vo=vld[4]; assign q=st[4].d ^ {8{st[4].l}};
 for (genvar i=0;i<4;i++) begin assign rdy[i] = rdy[i+1] | ~vld[i+1];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) vld[i+1] <= 0; else if (rdy[i]) vld[i+1] <= vld[i];
  always_ff @(posedge clk) if (rdy[i] & vld[i]) st[i+1] <= st[i]; end endmodule