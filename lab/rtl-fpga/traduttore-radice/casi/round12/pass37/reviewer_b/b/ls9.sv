// clock divider, gated clock mux, neg-edge capture, scan
module ls9(input clk,rst,input [1:0] sel,input en,input [7:0] d,output logic [7:0] q,q2,q3,output logic [3:0] c);
 logic d2; logic l; wire g; always_ff @(posedge clk or posedge rst) if(rst) c<=0; else c<=c+1;
 always_ff @(posedge clk or posedge rst) if(rst) d2<=0; else d2<=~d2;
 always_latch if(!clk) l<=en; assign g=clk&l;
 always_ff @(posedge g) q<=d; always_ff @(posedge d2) q2<=q^d; always_ff @(negedge clk) q3<=q+q2;
endmodule
