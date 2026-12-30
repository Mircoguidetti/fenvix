module b1(input ck [2], input clk, input rst_n [2], input [7:0] d, output logic [7:0] q [2], r);
 for (genvar i = 0; i < 2; i++) always_ff @(posedge ck[i] or negedge rst_n[i]) if (!rst_n[i]) q[i] <= 0; else q[i] <= d + i;
 always_ff @(posedge clk) r <= q[0] ^ q[1];
endmodule
