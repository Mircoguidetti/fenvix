module cg(input logic ck, en, te, output logic q); logic l; always_latch if (!ck) l = en|te; assign q = ck & l; endmodule
module t(input logic clk, rst_n, te, input logic [3:0] en, input logic [15:0] d, output logic [3:0][15:0] q, output logic [17:0] s);
 for (genvar i=0;i<4;i++) begin logic g; cg u(clk,en[i],te,g); always_ff @(posedge g or negedge rst_n) if (!rst_n) q[i]<=0; else q[i] <= d + 16'(i); end
 always_ff @(posedge clk) s <= q[0]+q[1]+q[2]+q[3];
endmodule
