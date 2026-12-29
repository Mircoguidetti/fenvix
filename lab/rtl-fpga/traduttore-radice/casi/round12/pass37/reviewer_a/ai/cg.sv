module icg(input logic clk,en,te, output logic g); logic l; always_latch if (!clk) l = en|te; assign g = clk & l; endmodule
module cg(input logic clk,rst_n, input logic [3:0] en, input logic te, input logic signed [7:0] a,b, output logic signed [19:0] acc [4]);
 logic [3:0] gc; for (genvar i=0;i<4;i++) begin icg u(clk,en[i],te,gc[i]);
 always_ff @(posedge gc[i] or negedge rst_n) if (!rst_n) acc[i]<=0; else acc[i] <= acc[i] + (a*b >>> i); end
endmodule
