module lp(input clk, input [2:0] p, input [3:0] q, input [7:0] d, output logic [7:0] o);
 logic [7:0] m[4]; always_ff @(posedge clk) for (int i=0;i<4;i++) if (i>0) m[i] <= d;
 logic [7:0] k[2]; always_ff @(posedge clk) k[4'(7)] <= d;
 int j; logic [7:0] n[2]; always_ff @(posedge clk) begin j = 0; while (j < 2) begin n[j] <= d; j = j + 1; end end
 assign o = m[p[1:0]]^k[p[0]]^n[p[0]]; endmodule
