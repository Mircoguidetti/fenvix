// posedge+negedge ddr, clock mux glitch-free, icg array per bank, reg files by latch
module cg(input logic c,e,output logic g); logic l; always_latch if(!c) l<=e; assign g=c&l; endmodule
module o2(input logic clk, input logic [3:0] we, input logic [7:0] d, input logic [1:0] ra, output logic [7:0] q, ql, output logic [15:0] ddr);
 logic [3:0] g; logic [7:0] r[4]; logic [7:0] lt[4]; for (genvar i=0;i<4;i++) begin:b cg u(clk,we[i],g[i]); always_ff @(posedge g[i]) r[i]<=d; always_latch if (g[i]) lt[i]=d; end
 assign q=r[ra]; assign ql=lt[ra]; logic [7:0] n; always_ff @(negedge clk) n<=d; always_ff @(posedge clk) ddr<={n,d}; endmodule
