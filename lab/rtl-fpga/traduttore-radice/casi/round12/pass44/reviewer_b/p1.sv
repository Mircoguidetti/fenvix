module p1(input clk, input rst_n [2], input en [2], input [7:0] d [2], output logic [7:0] q [2], output logic [7:0] l);
 for (genvar i=0;i<2;i++) begin : g always_ff @(posedge clk or negedge rst_n[i]) if (!rst_n[i]) q[i] <= 8'h5a; else if (en[i]) q[i] <= d[i]; end
 always_latch if (en[0] & ~clk) l = d[1];
endmodule
