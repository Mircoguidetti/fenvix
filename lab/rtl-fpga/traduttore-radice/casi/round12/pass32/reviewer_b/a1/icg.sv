module icg_cell(input clk, en, te, output gclk); reg l; always_latch if(!clk) l<=en|te; assign gclk=clk&l; endmodule
module icg(input clk, rst_n, input [3:0] en, input te, input [7:0] d, output logic [3:0][7:0] q, output [7:0] x);
  wire [3:0] g; genvar i; generate for(i=0;i<4;i++) begin: b icg_cell u(.clk, .en(en[i]), .te, .gclk(g[i])); always_ff @(posedge g[i] or negedge rst_n) if(!rst_n) q[i]<=8'(i); else q[i]<= i==0 ? d : q[i-1]+d; end endgenerate
  assign x=^q ? q[0]^q[3] : q[1]&q[2];
endmodule
