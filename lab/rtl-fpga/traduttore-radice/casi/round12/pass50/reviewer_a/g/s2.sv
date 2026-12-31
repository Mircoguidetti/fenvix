module t(input clk, input [3:0] i, input [1:0] j, input we, input [19:0] d, output logic [15:0][3:0][4:0] q, output logic [19:0] r);
 always_ff @(posedge clk) if (we) q[i+j] <= d;
 assign r = q[i+j];
endmodule
