module icg(input logic clk, en, output logic g); logic l; always_latch if (!clk) l = en; assign g = clk & l; endmodule
module t(input logic clk, rst_n, input logic v, input logic [15:0] d, output logic [15:0] q, output logic vo);
 logic [3:1] r; wire [3:0] vld = {r, v}; logic g;
 for (genvar i=0;i<3;i++) always_ff @(posedge clk or negedge rst_n) if (!rst_n) r[i+1] <= 0; else r[i+1] <= vld[i];
 icg u(clk, vld[2], g);
 always_ff @(posedge g) q <= d;
 assign vo = vld[3];
endmodule
