module h8(input logic clk,rst_n,en, input logic [3:0] d, output logic [3:0] q, output logic cko, output logic [7:0] c2);
 logic [1:0] dv; logic ck2, l; always_ff @(posedge clk or negedge rst_n) if(!rst_n) dv<=0; else dv<=dv+1; assign ck2=dv[1];
 always_latch if(!ck2) l<=en; wire gc=ck2&l; assign cko=gc;
 always_ff @(posedge gc or negedge rst_n) if(!rst_n) q<=0; else q<=d^{q[2:0],q[3]};
 always_ff @(negedge ck2 or negedge rst_n) if(!rst_n) c2<=8'hff; else if (q[0]) c2<=c2-1;
endmodule
