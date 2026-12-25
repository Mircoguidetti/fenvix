// top=t
module t(input clk, rst_n, input [7:0] d, output logic [7:0] q[4]); logic [3:0] div; always_ff @(posedge clk or negedge rst_n) if (!rst_n) div<=0; else div<=div+1;
 for (genvar i=0;i<4;i++) begin : g always_ff @(posedge div[i] or negedge rst_n) if (!rst_n) q[i]<=0; else q[i]<=q[i]+d+i; end endmodule
