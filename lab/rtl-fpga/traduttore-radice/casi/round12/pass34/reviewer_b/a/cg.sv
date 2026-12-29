module icg(input logic clk,en,te, output logic g); logic l; always_latch if(!clk) l = en|te; assign g = clk & l; endmodule
module t(input logic clk, rst_n, en, te, load, input logic [7:0] d, output logic [7:0] q, r, output logic par);
 logic g; icg c(.clk,.en,.te,.g);
 always_ff @(posedge g or negedge rst_n) if(!rst_n) q<=8'h5a; else q <= load ? d : {q[6:0], q[7]^q[5]^q[4]^q[3]};
 always_ff @(negedge clk or negedge rst_n) if(!rst_n) r<='1; else r <= q ^ r;
 always_ff @(posedge clk) par <= ^{q,r};
endmodule
