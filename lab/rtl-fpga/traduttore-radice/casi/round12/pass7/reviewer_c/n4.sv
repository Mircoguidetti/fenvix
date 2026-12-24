module n4(input clk, input [2:0] i, k, input [3:0] a, b, input en, output logic [39:0] q, output logic [3:0] o);
  always_ff @(posedge clk) if (en) q[i*4'd8 +: 4] <= a;
  always_ff @(posedge clk) q[k*4'd8+4 +: 4] <= b;
  always_ff @(posedge clk) o <= q[i*4+:4];
endmodule
