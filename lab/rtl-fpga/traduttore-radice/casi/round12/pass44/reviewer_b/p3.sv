module p3(input clk, input en [2], input [7:0] d, output logic [7:0] q [2]);
 logic l [2];
 for (genvar i=0;i<2;i++) begin : g always_latch if (!clk) l[i] = en[i]; wire c = clk & l[i]; always_ff @(posedge c) q[i] <= d; end
endmodule
